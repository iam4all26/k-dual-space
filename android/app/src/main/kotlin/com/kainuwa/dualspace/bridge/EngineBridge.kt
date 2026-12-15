package com.kainuwa.dualspace.bridge

import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import java.io.ByteArrayOutputStream
import android.content.pm.ApplicationInfo
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.kainuwa.dualspace.MainActivity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors
import top.niunaijun.blackbox.BlackBoxCore
import top.niunaijun.blackbox.entity.pm.InstallResult

/** Flutter <-> engine bridge. Channel name must match lib/services/engine_service.dart. */
class EngineBridge(private val activity: MainActivity) : MethodChannel.MethodCallHandler {

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var pendingImport: Pair<MethodChannel.Result, Int>? = null

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    private fun background(result: MethodChannel.Result, block: () -> Any?) {
        executor.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (t: Throwable) {
                Log.e(TAG, "Bridge call failed", t)
                mainHandler.post { result.error("ENGINE_ERROR", t.message ?: t.javaClass.simpleName, null) }
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val userId = call.argument<Int>("userId") ?: 0
        val packageName = call.argument<String>("packageName")
        when (call.method) {
            "getStatus" -> background(result) { status() }
            "listHostApps" -> background(result) { listHostApps() }
            "getAppIcon" -> background(result) { appIcon(requireNotNull(packageName)) }
            "createUser" -> background(result) {
                BlackBoxCore.get().createUser(userId)
                true
            }
            "deleteUser" -> background(result) {
                BlackBoxCore.get().deleteUser(userId)
                true
            }
            "installHostApp" -> background(result) { installHostApp(requireNotNull(packageName), userId) }
            "importApk" -> startApkPicker(result, userId)
            "launchApp" -> background(result) { BlackBoxCore.get().launchApk(requireNotNull(packageName), userId) }
            "stopApp" -> background(result) {
                BlackBoxCore.get().stopPackage(requireNotNull(packageName), userId)
                true
            }
            "clearAppData" -> background(result) {
                BlackBoxCore.get().clearPackage(requireNotNull(packageName), userId)
                true
            }
            "uninstallApp" -> background(result) {
                BlackBoxCore.get().uninstallPackageAsUser(requireNotNull(packageName), userId)
                true
            }
            "gmsInfo" -> background(result) {
                mapOf(
                    "supported" to BlackBoxCore.get().isSupportGms(),
                    "installed" to BlackBoxCore.get().isInstallGms(userId),
                )
            }
            "installGms" -> background(result) { resultMap(BlackBoxCore.get().installGms(userId), "Google services", null) }
            "captureLog" -> background(result) {
                val proc = Runtime.getRuntime().exec(arrayOf("logcat", "-d", "-t", "8000", "-v", "threadtime"))
                val level = Regex("""^\S+\s+\S+\s+\d+\s+\d+\s+[EF]\s""")
                val topic = Regex("anr|fatal|gms|vending|account|blackbox|niunaijun|dualspace|kdual|google|AndroidRuntime|Caused by|Unable to bind|\\.\\.\\. \\d+ more", RegexOption.IGNORE_CASE)
                val lines = proc.inputStream.bufferedReader().readLines()
                    .filter { (level.containsMatchIn(it) && topic.containsMatchIn(it)) || it.contains("ANR in") || it.contains("K-Dual") }
                    .takeLast(250)
                    .map { if (it.length > 230) it.substring(0, 230) else it }
                // Header: what the virtual package manager reports for the Google packages in this environment.
                val header = listOf(
                    "com.google.android.gms",
                    "com.google.android.gsf",
                    "com.android.vending",
                ).map { pkg ->
                    try {
                        val flags = 64 or 0x08000000
                        val pi = BlackBoxCore.getBPackageManager().getPackageInfo(pkg, flags, userId)
                        if (pi == null) {
                            "ENV $pkg: not found"
                        } else {
                            val ai = pi.applicationInfo
                            "ENV $pkg: splits=${ai?.splitSourceDirs?.size ?: 0} sigs=${pi.signatures?.size ?: -1} " +
                                "signers=${pi.signingInfo?.apkContentsSigners?.size ?: -1} src=${ai?.sourceDir}"
                        }
                    } catch (e: Throwable) {
                        "ENV $pkg: error ${e.javaClass.simpleName}"
                    }
                }
                (listOf("KDUAL build 3f") + header + lines).joinToString("\n")
            }
            "uninstallGms" -> background(result) { BlackBoxCore.get().uninstallGms(userId) }
            "googleCheck" -> background(result) {
                val pm = BlackBoxCore.getContext().packageManager
                val core = BlackBoxCore.get()
                listOf(
                    "com.google.android.gms",
                    "com.google.android.gsf",
                    "com.google.android.gsf.login",
                    "com.android.vending",
                ).map { pkg ->
                    var hostVersion: String? = null
                    var splits = 0
                    var hostEnabled = true
                    try {
                        val info = pm.getPackageInfo(pkg, 0)
                        hostVersion = info.versionName
                        splits = info.applicationInfo?.splitSourceDirs?.size ?: 0
                        hostEnabled = info.applicationInfo?.enabled ?: true
                    } catch (e: Exception) {
                    }
                    mapOf(
                        "package" to pkg,
                        "hostVersion" to hostVersion,
                        "splits" to splits,
                        "hostEnabled" to hostEnabled,
                        "inEnv" to core.isInstalled(pkg, userId),
                    )
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun status(): Map<String, Any?> {
        BlackBoxCore.get()
        val abi = Build.SUPPORTED_ABIS.firstOrNull() ?: "unknown"
        return mapOf(
            "ready" to true,
            "message" to "NewBlackbox engine loaded (Android ${Build.VERSION.RELEASE}, API ${Build.VERSION.SDK_INT}, $abi).",
        )
    }

    private fun listHostApps(): List<Map<String, Any?>> {
        val pm = activity.packageManager
        return pm.getInstalledApplications(0)
            .filter { it.packageName != activity.packageName }
            .filter { (it.flags and ApplicationInfo.FLAG_SYSTEM) == 0 || (it.flags and ApplicationInfo.FLAG_UPDATED_SYSTEM_APP) != 0 }
            .map {
                mapOf(
                    "name" to it.loadLabel(pm).toString(),
                    "packageName" to it.packageName,
                    "version" to hostVersion(it.packageName),
                )
            }
            .sortedBy { (it["name"] as String).lowercase() }
    }

    private fun hostVersion(packageName: String): String? = try {
        activity.packageManager.getPackageInfo(packageName, 0).versionName
    } catch (_: Throwable) {
        null
    }

    private fun installHostApp(packageName: String, userId: Int): Map<String, Any?> {
        val pm = activity.packageManager
        val label = try {
            pm.getApplicationInfo(packageName, 0).loadLabel(pm).toString()
        } catch (_: Throwable) {
            packageName
        }
        val outcome = BlackBoxCore.get().installPackageAsUser(packageName, userId)
        return resultMap(outcome, label, hostVersion(packageName))
    }

    private fun resultMap(outcome: InstallResult, name: String, version: String?): Map<String, Any?> = mapOf(
        "success" to outcome.success,
        "message" to (outcome.msg ?: ""),
        "packageName" to (outcome.packageName ?: ""),
        "name" to name,
        "version" to version,
    )

    private fun startApkPicker(result: MethodChannel.Result, userId: Int) {
        if (pendingImport != null) {
            result.error("BUSY", "An APK import is already in progress.", null)
            return
        }
        pendingImport = result to userId
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            putExtra(
                Intent.EXTRA_MIME_TYPES,
                arrayOf("application/vnd.android.package-archive", "application/octet-stream"),
            )
        }
        @Suppress("DEPRECATION")
        activity.startActivityForResult(intent, REQUEST_PICK_APK)
    }

    fun onApkPicked(uri: Uri?) {
        val pending = pendingImport ?: return
        pendingImport = null
        if (uri == null) {
            pending.first.success(mapOf("cancelled" to true))
            return
        }
        background(pending.first) { installPickedApk(uri, pending.second) }
    }

    private fun installPickedApk(uri: Uri, userId: Int): Map<String, Any?> {
        val dir = File(activity.cacheDir, "import").apply { mkdirs() }
        val file = File(dir, "import_${System.currentTimeMillis()}.apk")
        try {
            activity.contentResolver.openInputStream(uri)?.use { input ->
                file.outputStream().use { output -> input.copyTo(output) }
            } ?: return mapOf("success" to false, "message" to "Could not open the selected file.")

            val pm = activity.packageManager
            val info = pm.getPackageArchiveInfo(file.absolutePath, 0)
                ?: return mapOf("success" to false, "message" to "This file is not a valid APK.")
            val appInfo = info.applicationInfo
            appInfo?.sourceDir = file.absolutePath
            appInfo?.publicSourceDir = file.absolutePath
            val label = appInfo?.loadLabel(pm)?.toString() ?: info.packageName
            appInfo?.loadIcon(pm)?.let { saveIcon(info.packageName, it) }

            val outcome = BlackBoxCore.get().installPackageAsUser(file, userId)
            return resultMap(outcome, label, info.versionName).toMutableMap().apply {
                if (get("packageName") == "") put("packageName", info.packageName)
            }
        } finally {
            file.delete()
        }
    }

    private fun iconFile(pkg: String): File {
        val dir = File(activity.filesDir, "kdual_icons").apply { mkdirs() }
        return File(dir, "$pkg.png")
    }

    private fun saveIcon(pkg: String, drawable: Drawable): ByteArray? = try {
        val size = 96
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(Canvas(bitmap))
        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
        val bytes = out.toByteArray()
        iconFile(pkg).writeBytes(bytes)
        bytes
    } catch (_: Throwable) {
        null
    }

    private fun appIcon(pkg: String): ByteArray? {
        val cached = iconFile(pkg)
        if (cached.exists()) {
            return try {
                cached.readBytes()
            } catch (_: Throwable) {
                null
            }
        }
        val drawable = try {
            activity.packageManager.getApplicationIcon(pkg)
        } catch (_: Throwable) {
            return null
        }
        return saveIcon(pkg, drawable)
    }

    companion object {
        const val CHANNEL = "com.kainuwa.kdual/engine"
        const val REQUEST_PICK_APK = 4711
        private const val TAG = "EngineBridge"
    }
}
