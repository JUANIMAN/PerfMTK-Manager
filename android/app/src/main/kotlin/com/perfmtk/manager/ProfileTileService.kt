package com.perfmtk.manager

import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import com.perfmtk.manager.ipc.DaemonSocket
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.concurrent.Executors

class ProfileTileService : TileService() {

    private val executor = Executors.newSingleThreadExecutor { r ->
        Thread(r, "perfmtk-tile-profile")
    }

    override fun onStartListening() {
        super.onStartListening()
        updateTileState()
    }

    override fun onClick() {
        super.onClick()
        val action = Runnable {
            val current = getCurrentProfile()
            val next = when (current) {
                "balanced" -> "performance"
                "performance" -> "powersave"
                "powersave" -> "balanced"
                else -> "balanced"
            }

            applyProfile(next)
            updateTileState(next)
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

    private fun getCurrentProfile(): String {
        return try {
            val c = Class.forName("android.os.SystemProperties")
            val m = c.getMethod("get", String::class.java, String::class.java)
            val v = m.invoke(null, "sys.perfmtk.current_profile", "balanced") as String
            if (v.isNotEmpty()) v else "balanced"
        } catch (e: Exception) {
            try {
                val process = Runtime.getRuntime().exec(arrayOf("getprop", "sys.perfmtk.current_profile"))
                val reader = BufferedReader(InputStreamReader(process.inputStream))
                val line = reader.readLine()?.trim()
                reader.close()
                process.waitFor()
                if (!line.isNullOrEmpty()) line else "balanced"
            } catch (ex: Exception) {
                "balanced"
            }
        }
    }

    private fun applyProfile(profile: String) {
        executor.execute {
            val resp = DaemonSocket.sendCommand("APPLY", profile, 2000)
            val socketSuccess = (resp != null && resp.startsWith("OK"))

            if (!socketSuccess) {
                try {
                    val p = Runtime.getRuntime().exec(arrayOf("su", "-c", "/data/adb/modules/perfmtk/system/bin/perfmtk $profile"))
                    p.waitFor()
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }
        }
    }

    private fun updateTileState(overrideProfile: String? = null) {
        val tile = qsTile ?: return
        val profile = overrideProfile ?: getCurrentProfile()
        
        val displayName = profile.replaceFirstChar { if (it.isLowerCase()) it.titlecase() else it.toString() }
        tile.label = "Perf: $displayName"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.subtitle = displayName
        }

        when (profile.lowercase()) {
            "performance" -> {
                tile.state = Tile.STATE_ACTIVE
            }
            "balanced" -> {
                tile.state = Tile.STATE_ACTIVE
            }
            "powersave", "powersave+" -> {
                tile.state = Tile.STATE_INACTIVE
            }
            else -> {
                tile.state = Tile.STATE_INACTIVE
            }
        }
        tile.updateTile()
    }
}
