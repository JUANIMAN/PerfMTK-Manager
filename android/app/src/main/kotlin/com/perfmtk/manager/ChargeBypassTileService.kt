package com.perfmtk.manager

import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import com.perfmtk.manager.ipc.DaemonSocket
import java.io.BufferedReader
import java.io.InputStreamReader
import java.util.Locale
import java.util.concurrent.Executors

class ChargeBypassTileService : TileService() {

    private val executor = Executors.newSingleThreadExecutor { r ->
        Thread(r, "perfmtk-tile-bypass")
    }

    override fun onStartListening() {
        super.onStartListening()
        updateTileState()
    }

    override fun onClick() {
        super.onClick()
        val action = Runnable {
            val isBypassOn = isBypassActive()
            val newState = !isBypassOn
            toggleBypass(newState)
            updateTileState(newState)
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

    private fun isBypassActive(): Boolean {
        return try {
            val c = Class.forName("android.os.SystemProperties")
            val m = c.getMethod("get", String::class.java, String::class.java)
            val v = m.invoke(null, "sys.perfmtk.charge_bypass", "0") as String
            v == "1"
        } catch (e: Exception) {
            try {
                val process = Runtime.getRuntime().exec(arrayOf("getprop", "sys.perfmtk.charge_bypass"))
                val reader = BufferedReader(InputStreamReader(process.inputStream))
                val line = reader.readLine()?.trim()
                reader.close()
                process.waitFor()
                line == "1"
            } catch (ex: Exception) {
                false
            }
        }
    }

    private fun toggleBypass(enable: Boolean) {
        executor.execute {
            val arg = if (enable) "on" else "off"
            val resp = DaemonSocket.sendCommand("CHARGE_BYPASS", arg, 2000)
            val socketSuccess = (resp != null && resp.startsWith("OK"))

            if (!socketSuccess) {
                try {
                    val p = Runtime.getRuntime().exec(arrayOf("su", "-c", "/data/adb/modules/perfmtk/system/bin/perfmtk -c $arg"))
                    p.waitFor()
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }
        }
    }

    private fun updateTileState(overrideActive: Boolean? = null) {
        val tile = qsTile ?: return
        val active = overrideActive ?: isBypassActive()

        tile.label = "Charge Bypass"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val isSpanish = Locale.getDefault().language == "es"
            tile.subtitle = when {
                active && isSpanish -> "Bypass Activo"
                active -> "Bypass Active"
                isSpanish -> "Estándar"
                else -> "Standard"
            }
        }

        tile.state = if (active) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
        tile.updateTile()
    }
}
