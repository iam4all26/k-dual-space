package com.kainuwa.dualspace

import android.app.Application
import android.content.Context
import android.util.Log
import top.niunaijun.blackbox.BlackBoxCore
import top.niunaijun.blackbox.app.configuration.ClientConfiguration

/**
 * Initializes the virtualization engine. This class runs in the host process and in every
 * virtual-app process, which is how the engine hooks into them.
 */
class KDualApplication : Application() {

    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(base)
        try {
            BlackBoxCore.get().doAttachBaseContext(base, object : ClientConfiguration() {
                override fun getHostPackageName(): String = base.packageName

                // No persistent background service: it keeps the engine alive on shared phones for no benefit.
                override fun isEnableDaemonService(): Boolean = false

                // Log upload to third-party servers stays disabled.
                override fun getLogSenderChatId(): String = ""
            })
        } catch (t: Throwable) {
            Log.e(TAG, "Engine attach failed", t)
        }
    }

    override fun onCreate() {
        super.onCreate()
        try {
            BlackBoxCore.get().doCreate()
        } catch (t: Throwable) {
            Log.e(TAG, "Engine create failed", t)
        }
    }

    companion object {
        private const val TAG = "KDualApplication"
    }
}
