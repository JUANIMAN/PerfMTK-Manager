package com.perfmtk.manager

import android.os.Build
import android.os.Handler
import android.os.Looper
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import com.perfmtk.manager.ipc.DaemonSocket
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.Locale
import java.util.concurrent.Executors

class ProfileTileService : TileService() {

    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor { r ->
        Thread(r, "perfmtk-tile-profile")
    }

    override fun onStartListening() {
        super.onStartListening()
        executor.execute {
            val current = readCurrentProfile()
            mainHandler.post { updateTileState(current) }
        }
    }

    override fun onClick() {
        super.onClick()
        val action = Runnable {
            executor.execute {
                val prevProfile = readCurrentProfile()
                val nextProfile = when (prevProfile) {
                    "balanced" -> "performance"
                    "performance" -> "powersave"
                    "powersave" -> "balanced"
                    else -> "balanced"
                }

                mainHandler.post { updateTileState(nextProfile) }
                val success = applyProfile(nextProfile)
                if (!success) {
                    mainHandler.post { updateTileState(prevProfile) }
                }
            }
        }
        if (isLocked) {
            unlockAndRun(action)
        } else {
            action.run()
        }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }

    private fun readCurrentProfile(): String {
        val raw = try {
            val c = Class.forName("android.os.SystemProperties")
            val m = c.getMethod("get", String::class.java, String::class.java)
            (m.invoke(null, "sys.perfmtk.current_profile", "balanced") as? String)?.trim()
        } catch (_: Exception) {
            try {
                val process = Runtime.getRuntime().exec(arrayOf("getprop", "sys.perfmtk.current_profile"))
                val reader = BufferedReader(InputStreamReader(process.inputStream))
                val line = reader.readLine()?.trim()
                reader.close()
                process.waitFor()
                line
            } catch (_: Exception) {
                "balanced"
            }
        }
        return if (!raw.isNullOrEmpty()) raw.lowercase(Locale.ROOT) else "balanced"
    }

    private fun applyProfile(profile: String): Boolean {
        val resp = DaemonSocket.sendCommand("APPLY", profile, 2000)
        if (resp != null && resp.startsWith("OK")) return true

        return try {
            val p = Runtime.getRuntime().exec(
                arrayOf("su", "-c", "/data/adb/modules/perfmtk/system/bin/perfmtk $profile"),
            )
            p.waitFor() == 0
        } catch (_: Exception) {
            false
        }
    }

    private fun updateTileState(profile: String) {
        val tile = qsTile ?: return
        val displayName = profile.replaceFirstChar {
            if (it.isLowerCase()) it.titlecase(Locale.getDefault()) else it.toString()
        }
        tile.label = "Perf: $displayName"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.subtitle = displayName
        }

        tile.state = when (profile.lowercase(Locale.ROOT)) {
            "performance", "balanced" -> Tile.STATE_ACTIVE
            else -> Tile.STATE_INACTIVE
        }
        tile.updateTile()
    }
}
