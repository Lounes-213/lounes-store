package com.lounes.lounes_store

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private val methodChannelName = "com.lounes.store/installer"
    private val progressChannelName = "com.lounes.store/progress"
    private val mainHandler = Handler(Looper.getMainLooper())
    private var progressSink: EventChannel.EventSink? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, progressChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    progressSink = events
                }

                override fun onCancel(arguments: Any?) {
                    progressSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, methodChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInstalledVersion" -> {
                        val pkg = call.argument<String>("packageName") ?: ""
                        result.success(readInstalledVersion(pkg))
                    }
                    "getInstalledVersionsBatch" -> {
                        val pkgs = call.argument<List<String>>("packageNames") ?: emptyList()
                        val map = HashMap<String, String?>()
                        for (p in pkgs) {
                            map[p] = readInstalledVersion(p)
                        }
                        result.success(map)
                    }
                    "openApp" -> {
                        val pkg = call.argument<String>("packageName") ?: ""
                        val launch = packageManager.getLaunchIntentForPackage(pkg)
                        if (launch != null) {
                            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            startActivity(launch)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "openExternalUrl" -> {
                        val url = call.argument<String>("url") ?: ""
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                    "canInstallPackages" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            result.success(packageManager.canRequestPackageInstalls())
                        } else {
                            result.success(true)
                        }
                    }
                    "openInstallPermissionSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName")
                            ).apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) }
                            startActivity(intent)
                        }
                        result.success(true)
                    }
                    "isApkDownloaded" -> {
                        val fileName = call.argument<String>("fileName") ?: ""
                        val safeName = fileName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
                        val file = File(File(cacheDir, "apks"), safeName)
                        result.success(file.exists() && file.length() > 1024L)
                    }
                    "installCachedApk" -> {
                        val fileName = call.argument<String>("fileName") ?: ""
                        val safeName = fileName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
                        val file = File(File(cacheDir, "apks"), safeName)
                        if (file.exists() && file.length() > 1024L) {
                            result.success(launchApkInstaller(file))
                        } else {
                            result.success(false)
                        }
                    }
                    "downloadOnly" -> {
                        val urlStr = call.argument<String>("url") ?: ""
                        val fileName = call.argument<String>("fileName") ?: "app.apk"
                        val appId = call.argument<String>("appId") ?: fileName
                        if (urlStr.isBlank()) {
                            result.error("BAD_URL", "Download URL is empty", null)
                            return@setMethodCallHandler
                        }
                        thread {
                            try {
                                val file = downloadApkWithRedirects(urlStr, fileName, appId)
                                mainHandler.post {
                                    emitProgress(appId, 1.0, file.length(), file.length(), "downloaded")
                                    result.success(true)
                                }
                            } catch (e: Exception) {
                                mainHandler.post {
                                    emitProgress(appId, 0.0, 0L, 0L, "error")
                                    result.error("DOWNLOAD_ERR", e.message ?: "Download failed", null)
                                }
                            }
                        }
                    }
                    "downloadAndInstall" -> {
                        val urlStr = call.argument<String>("url") ?: ""
                        val fileName = call.argument<String>("fileName") ?: "app.apk"
                        val appId = call.argument<String>("appId") ?: fileName
                        if (urlStr.isBlank()) {
                            result.error("BAD_URL", "Download URL is empty", null)
                            return@setMethodCallHandler
                        }
                        thread {
                            try {
                                val file = downloadApkWithRedirects(urlStr, fileName, appId)
                                mainHandler.post {
                                    emitProgress(appId, 1.0, file.length(), file.length(), "ready")
                                    val launched = launchApkInstaller(file)
                                    result.success(launched)
                                }
                            } catch (e: Exception) {
                                mainHandler.post {
                                    emitProgress(appId, 0.0, 0L, 0L, "error")
                                    result.error("DOWNLOAD_ERR", e.message ?: "Download failed", null)
                                }
                            }
                        }
                    }
                    "clearApkCache" -> {
                        val dir = File(cacheDir, "apks")
                        val bytes = if (dir.exists()) {
                            var total = 0L
                            dir.listFiles()?.forEach {
                                total += it.length()
                                it.delete()
                            }
                            total
                        } else 0L
                        result.success(bytes)
                    }
                    "getApkCacheSize" -> {
                        val dir = File(cacheDir, "apks")
                        val bytes = if (dir.exists()) {
                            dir.listFiles()?.sumOf { it.length() } ?: 0L
                        } else 0L
                        result.success(bytes)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun readInstalledVersion(pkg: String): String? {
        if (pkg.isBlank()) return null
        return try {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(pkg, 0)
            }
            info.versionName
        } catch (_: Exception) {
            null
        }
    }

    private fun downloadApkWithRedirects(urlStr: String, fileName: String, appId: String): File {
        var currentUrl = urlStr
        var connection: HttpURLConnection? = null
        var redirects = 0
        while (redirects < 6) {
            val url = URL(currentUrl)
            connection = (url.openConnection() as HttpURLConnection).apply {
                instanceFollowRedirects = true
                connectTimeout = 15000
                readTimeout = 30000
                setRequestProperty("User-Agent", "LounesStore-Android/1.0")
                connect()
            }
            val code = connection.responseCode
            if (code in 300..399) {
                val next = connection.getHeaderField("Location") ?: break
                connection.disconnect()
                currentUrl = next
                redirects++
            } else {
                break
            }
        }
        val conn = connection ?: throw IllegalStateException("No HTTP connection")
        if (conn.responseCode !in 200..299) {
            val code = conn.responseCode
            conn.disconnect()
            throw IllegalStateException("HTTP $code")
        }

        val apkDir = File(cacheDir, "apks").apply { mkdirs() }
        val safeName = fileName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
        val outFile = File(apkDir, safeName)
        val total = conn.contentLengthLong
        var downloaded = 0L
        var lastEmit = 0L

        conn.inputStream.use { input ->
            FileOutputStream(outFile).use { output ->
                val buf = ByteArray(16 * 1024)
                while (true) {
                    val read = input.read(buf)
                    if (read <= 0) break
                    output.write(buf, 0, read)
                    downloaded += read
                    val now = System.currentTimeMillis()
                    if (now - lastEmit >= 120) {
                        lastEmit = now
                        val pct = if (total > 0) (downloaded.toDouble() / total.toDouble()).coerceIn(0.0, 0.99) else 0.0
                        mainHandler.post { emitProgress(appId, pct, downloaded, total, "downloading") }
                    }
                }
            }
        }
        conn.disconnect()
        return outFile
    }

    private fun launchApkInstaller(file: File): Boolean {
        return try {
            val uri = FileProvider.getUriForFile(this, "${packageName}.fileprovider", file)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun emitProgress(appId: String, progress: Double, downloaded: Long, total: Long, status: String) {
        progressSink?.success(
            hashMapOf(
                "appId" to appId,
                "progress" to progress,
                "downloaded" to downloaded,
                "total" to total,
                "status" to status
            )
        )
    }
}
