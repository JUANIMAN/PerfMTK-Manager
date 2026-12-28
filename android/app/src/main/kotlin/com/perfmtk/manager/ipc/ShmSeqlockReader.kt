package com.perfmtk.manager.ipc

/** Native ARM64-safe seqlock reader for `PerfMTKSharedTelemetry` mmap regions. */
internal object ShmSeqlockReader {
    private val loaded: Boolean = try {
        System.loadLibrary("perfmtk_shm_jni")
        true
    } catch (_: UnsatisfiedLinkError) {
        false
    }

    fun readSnapshot(mappedAddress: Long): ByteArray? {
        if (!loaded || mappedAddress == 0L) return null
        return nativeReadSnapshot(mappedAddress)
    }

    @JvmStatic
    private external fun nativeReadSnapshot(mappedAddr: Long): ByteArray?
}
