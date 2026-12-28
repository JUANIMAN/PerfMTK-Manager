package com.perfmtk.manager.ipc

import android.net.LocalSocket
import android.system.Os
import android.system.OsConstants
import android.util.Log
import java.io.OutputStreamWriter
import java.util.concurrent.locks.ReentrantReadWriteLock

/**
 * Zero-copy telemetry: maps the daemon's `memfd` (received via SCM_RIGHTS) read-only
 * and keeps the control socket open as a liveness lease so `perfmtkd` notices when
 * the app pauses or exits (EPOLLRDHUP). Reads are synchronized against `munmap`
 * via a `ReentrantReadWriteLock` and performed through JNI seqlock atomics.
 */
class ShmLease {
    private val rwLock = ReentrantReadWriteLock()
    private val pageSize: Long = maxOf(
        MIN_PAGE_SIZE,
        try {
            Os.sysconf(OsConstants._SC_PAGESIZE)
        } catch (_: Throwable) {
            MIN_PAGE_SIZE
        },
    )
    private var leaseSocket: LocalSocket? = null
    @Volatile
    private var mappedAddress: Long = 0L

    /** Returns the mapped address, or 0 when unavailable. Replaces any existing lease. */
    fun subscribe(intervalMs: Int): Long {
        rwLock.writeLock().lock()
        return try {
            subscribeLocked(intervalMs)
        } finally {
            rwLock.writeLock().unlock()
        }
    }

    private fun subscribeLocked(intervalMs: Int): Long {
        releaseLocked()
        var socket: LocalSocket? = null
        return try {
            socket = DaemonSocket.open()
            socket.soTimeout = ACK_TIMEOUT_MS

            val writer = OutputStreamWriter(socket.outputStream)
            writer.write("SUBSCRIBE_SHM $intervalMs\n")
            writer.flush()

            // Reading the 1-byte ACK triggers recvmsg() and populates ancillaryFileDescriptors.
            if (socket.inputStream.read() != '1'.code) {
                socket.close()
                return 0L
            }

            val fds = socket.ancillaryFileDescriptors
            if (fds == null || fds.isEmpty()) {
                socket.close()
                return 0L
            }

            val addr = try {
                Os.mmap(0L, pageSize, OsConstants.PROT_READ, OsConstants.MAP_SHARED, fds[0], 0L)
            } finally {
                // The mapping keeps the kernel reference; drop our duplicate FDs.
                for (fd in fds) {
                    try { Os.close(fd) } catch (_: Throwable) {}
                }
            }

            if (addr == 0L) {
                socket.close()
                return 0L
            }

            leaseSocket = socket
            mappedAddress = addr
            addr
        } catch (e: Throwable) {
            Log.w(TAG, "subscribe failed: ${e.message}")
            try { socket?.close() } catch (_: Throwable) {}
            0L
        }
    }

    /** Reads a consistent 2784-byte snapshot under the read lock, or null if unavailable/torn. */
    fun readSnapshot(): ByteArray? {
        rwLock.readLock().lock()
        return try {
            val addr = mappedAddress
            if (addr == 0L) null else ShmSeqlockReader.readSnapshot(addr)
        } finally {
            rwLock.readLock().unlock()
        }
    }

    fun release() {
        rwLock.writeLock().lock()
        try {
            releaseLocked()
        } finally {
            rwLock.writeLock().unlock()
        }
    }

    private fun releaseLocked() {
        val sock = leaseSocket
        leaseSocket = null
        if (sock != null) {
            try { sock.close() } catch (_: Throwable) {}
        }

        val addr = mappedAddress
        mappedAddress = 0L
        if (addr != 0L) {
            try { Os.munmap(addr, pageSize) } catch (_: Throwable) {}
        }
    }

    private companion object {
        const val TAG = "PerfMTK-SHM"
        const val MIN_PAGE_SIZE = 4096L
        const val ACK_TIMEOUT_MS = 2000
    }
}
