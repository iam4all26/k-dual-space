package com.kainuwa.dualspace

import android.os.Handler
import android.os.Looper
import android.util.Log
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Diagnostic only. Android's own "not responding" report cannot be read from inside the app, so
 * this records where the main thread is stuck. Every line carries the tag "K-Dual" so that
 * Google diagnostics > Copy log keeps it. It runs in every process of the app (host and virtual).
 */
object MainThreadWatchdog {
    private const val TAG = "K-Dual"
    private const val STEP_MS = 500L
    private const val MAX_DUMPS = 6
    private val THRESHOLDS = longArrayOf(4000L, 10000L, 20000L)

    @Volatile
    private var started = false

    fun start(processName: String) {
        if (started) return
        started = true
        val label = processName.substringAfter("com.kainuwa.dualspace", "").ifEmpty { "host" }
        val mainHandler = Handler(Looper.getMainLooper())
        val thread = Thread({
            val answered = AtomicBoolean(true)
            var stalledMs = 0L
            var next = 0
            var dumps = 0
            while (true) {
                try {
                    if (answered.get()) {
                        answered.set(false)
                        stalledMs = 0L
                        next = 0
                        mainHandler.post { answered.set(true) }
                    }
                    Thread.sleep(STEP_MS)
                    if (!answered.get()) {
                        stalledMs += STEP_MS
                        if (next < THRESHOLDS.size && stalledMs >= THRESHOLDS[next] && dumps < MAX_DUMPS) {
                            next++
                            dumps++
                            dump(label, stalledMs)
                        }
                    }
                } catch (_: InterruptedException) {
                    return@Thread
                } catch (t: Throwable) {
                    Log.w(TAG, "WD [$label] watchdog error ${t.javaClass.simpleName}")
                    return@Thread
                }
            }
        }, "kdual-watchdog")
        thread.isDaemon = true
        thread.start()
    }

    private fun dump(label: String, stalledMs: Long) {
        val main = Looper.getMainLooper().thread
        Log.w(TAG, "WD [$label] main thread stuck ${stalledMs}ms state=${main.state}")
        for (frame in main.stackTrace.take(40)) {
            Log.w(TAG, "WD [$label] main at $frame")
        }
        var shown = 0
        for ((th, stack) in Thread.getAllStackTraces()) {
            if (th === main || th.name == "kdual-watchdog" || shown >= 5) continue
            if (stack.none { it.className.contains("niunaijun") }) continue
            shown++
            Log.w(TAG, "WD [$label] thread ${th.name} state=${th.state}")
            for (frame in stack.take(10)) {
                Log.w(TAG, "WD [$label] ${th.name} at $frame")
            }
        }
    }
}
