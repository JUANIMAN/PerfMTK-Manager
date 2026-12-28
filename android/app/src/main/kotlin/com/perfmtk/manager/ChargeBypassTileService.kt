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

class ChargeBypassTileService : TileService() {

    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor { r ->
        Thread(r, "perfmtk-tile-bypass")
    }

    override fun onStartListening() {
        super.onStartListening()
        executor.execute {
            val state = readBypassState()
            mainHandler.post { updateTileState(state) }
        }
    }

    override fun onClick() {
        super.onClick()
        val action = Runnable {
            executor.execute {
                val prevState = readBypassState()
                val isCurrentlyEnabled = prevState == STATE_ACTIVE || prevState == STATE_ARMED
                val enable = !isCurrentlyEnabled
                val optimisticState = if (enable) STATE_ACTIVE else STATE_OFF
                mainHandler.post { updateTileState(optimisticState) }

                val success = sendBypassCommand(enable)
                val finalState = if (success) {
                    val live = readBypassState()
                    if (enable) {
                        if (live == STATE_ACTIVE || live == STATE_ARMED) live else STATE_ACTIVE
                    } else {
                        STATE_OFF
                    }
                } else {
                    prevState
                }
                mainHandler.post { updateTileState(finalState) }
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

    private fun readBypassState(): String {
        val raw = try {
            val c = Class.forName("android.os.SystemProperties")
            val m = c.getMethod("get", String::class.java, String::class.java)
            (m.invoke(null, "sys.perfmtk.charge_bypass", STATE_OFF) as? String)?.trim()
        } catch (_: Exception) {
            try {
                val process = Runtime.getRuntime().exec(arrayOf("getprop", "sys.perfmtk.charge_bypass"))
                val reader = BufferedReader(InputStreamReader(process.inputStream))
                val line = reader.readLine()?.trim()
                reader.close()
                process.waitFor()
                line
            } catch (_: Exception) {
                STATE_OFF
            }
        }
        return when (raw?.lowercase(Locale.ROOT)) {
            STATE_ACTIVE, "on", "true" -> STATE_ACTIVE
            STATE_ARMED -> STATE_ARMED
            else -> STATE_OFF
        }
    }

    private fun sendBypassCommand(enable: Boolean): Boolean {
        val arg = if (enable) "on" else "off"
        val resp = DaemonSocket.sendCommand("CHARGE_BYPASS", arg, 2000)
        if (resp != null && resp.startsWith("OK")) return true

        return try {
            val p = Runtime.getRuntime().exec(
                arrayOf("su", "-c", "/data/adb/modules/perfmtk/system/bin/perfmtk -c $arg"),
            )
            p.waitFor() == 0
        } catch (_: Exception) {
            false
        }
    }

    private fun updateTileState(bypassState: String) {
        val tile = qsTile ?: return
        val isSpanish = Locale.getDefault().language == "es"

        tile.label = "Charge Bypass"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.subtitle = when (bypassState) {
                STATE_ACTIVE -> if (isSpanish) "Bypass Activo" else "Bypass Active"
                STATE_ARMED -> if (isSpanish) "Bypass Armado" else "Bypass Armed"
                else -> if (isSpanish) "Estándar" else "Standard"
            }
        }

        tile.state = when (bypassState) {
            STATE_ACTIVE, STATE_ARMED -> Tile.STATE_ACTIVE
            else -> Tile.STATE_INACTIVE
        }
        tile.updateTile()
    }

    private companion object {
        const val STATE_OFF = "0"
        const val STATE_ACTIVE = "1"
        const val STATE_ARMED = "armed"
    }
}
