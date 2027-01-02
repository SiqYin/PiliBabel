package com.example.pilinara

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.content.ServiceConnection
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.os.StatFs
import android.provider.DocumentsContract
import androidx.documentfile.provider.DocumentFile
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import rikka.shizuku.Shizuku
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.util.concurrent.CountDownLatch
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicReference

class OfficialCacheBridge(private val activity: Activity) {
    companion object {
        private const val SHIZUKU_PACKAGE = "moe.shizuku.privileged.api"
        private const val SHIZUKU_REQ_CODE = 0x51A0
        private const val SAF_PICK_REQ_CODE = 0x51A1
        private const val COPY_BUFFER_SIZE = 128 * 1024
        private val OFFICIAL_PACKAGES = listOf(
            "tv.danmaku.bili",
            "com.bilibili.app.in",
            "com.bilibili.app.blue",
        )
    }

    private val mainHandler = Handler(Looper.getMainLooper())
    private val ioExecutor = Executors.newSingleThreadExecutor()

    private var autoRequestedThisProcess = false
    private var pendingShizukuResult: MethodChannel.Result? = null
    private var pendingSafResult: MethodChannel.Result? = null

    @Volatile
    private var shizukuService: IShizukuFileService? = null
    private var serviceConnection: ServiceConnection? = null
    private var boundArgs: Shizuku.UserServiceArgs? = null
    private val serviceLock = Any()

    private val binderReceivedListener = Shizuku.OnBinderReceivedListener {
        mainHandler.post { autoRequestShizukuOnStartup() }
    }

    private val binderDeadListener = Shizuku.OnBinderDeadListener {
        synchronized(serviceLock) {
            shizukuService = null
        }
    }

    private val permissionResultListener =
        Shizuku.OnRequestPermissionResultListener { requestCode, grantResult ->
            if (requestCode == SHIZUKU_REQ_CODE) {
                val granted = grantResult == PackageManager.PERMISSION_GRANTED
                mainHandler.post {
                    val result = pendingShizukuResult
                    pendingShizukuResult = null
                    result?.success(granted)
                }
            }
        }

    fun onCreate() {
        try {
            Shizuku.addBinderReceivedListenerSticky(binderReceivedListener)
            Shizuku.addBinderDeadListener(binderDeadListener)
            Shizuku.addRequestPermissionResultListener(permissionResultListener)
        } catch (_: Throwable) {
            // Safe no-op if Shizuku binder runtime is unavailable.
        }
    }

    fun onResume() {
        autoRequestShizukuOnStartup()
    }

    fun onDestroy() {
        try {
            Shizuku.removeBinderReceivedListener(binderReceivedListener)
            Shizuku.removeBinderDeadListener(binderDeadListener)
            Shizuku.removeRequestPermissionResultListener(permissionResultListener)
        } catch (_: Throwable) {
        }
        val conn = serviceConnection
        val args = boundArgs
        if (conn != null && args != null) {
            try {
                Shizuku.unbindUserService(args, conn, true)
            } catch (_: Throwable) {
            }
        }
        serviceConnection = null
        boundArgs = null
        shizukuService = null
        ioExecutor.shutdownNow()
    }

    fun autoRequestShizukuOnStartup() {
        if (autoRequestedThisProcess) return
        try {
            if (!Shizuku.pingBinder() || Shizuku.isPreV11()) return
            if (Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED) return
            autoRequestedThisProcess = true
            Shizuku.requestPermission(SHIZUKU_REQ_CODE)
        } catch (_: Throwable) {
            // Silent no-op when Shizuku is not installed/running or rejects early call.
        }
    }

    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != SAF_PICK_REQ_CODE) return false
        val pending = pendingSafResult
        pendingSafResult = null
        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            pending?.success(null)
            return true
        }
        val uri = data.data!!
        val takeFlags =
            data.flags and (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
        try {
            activity.contentResolver.takePersistableUriPermission(
                uri,
                if (takeFlags != 0) takeFlags else Intent.FLAG_GRANT_READ_URI_PERMISSION,
            )
        } catch (_: Throwable) {
        }
        pending?.success(uri.toString())
        return true
    }

    fun handleMethodCall(call: MethodCall, result: MethodChannel.Result): Boolean {
        return when (call.method) {
            "officialCacheAutoRequestShizuku" -> {
                autoRequestShizukuOnStartup()
                result.success(true)
                true
            }

            "officialCacheDetectEnv" -> {
                result.success(detectEnv())
                true
            }

            "officialCacheRequestShizuku" -> {
                requestShizukuPermission(result)
                true
            }

            "officialCacheShizukuListTree" -> {
                val rootPath = call.argument<String>("rootPath") ?: ""
                val maxDepth = call.argument<Int>("maxDepth") ?: 5
                runAsync(result) {
                    val svc = requireShizukuService()
                    svc.listTreeJson(rootPath, maxDepth) ?: "[]"
                }
                true
            }

            "officialCacheShizukuReadText" -> {
                val path = call.argument<String>("path") ?: ""
                val maxBytes = call.argument<Int>("maxBytes") ?: (8 * 1024 * 1024)
                runAsync(result) {
                    val svc = requireShizukuService()
                    svc.readTextFile(path, maxBytes)
                }
                true
            }

            "officialCacheShizukuReadBytes" -> {
                val path = call.argument<String>("path") ?: ""
                val maxBytes = call.argument<Int>("maxBytes") ?: 65536
                runAsync(result) {
                    val svc = requireShizukuService()
                    val pfd = svc.openFileReadOnly(path) ?: return@runAsync null
                    pfd.use {
                        ParcelFileDescriptor.AutoCloseInputStream(it).use { input ->
                            readHeadBytes(input, maxBytes)
                        }
                    }
                }
                true
            }

            "officialCacheShizukuCopyFile" -> {
                val srcPath = call.argument<String>("srcPath") ?: ""
                val dstPath = call.argument<String>("dstPath") ?: ""
                val strip = call.argument<Boolean>("stripNineZeroHeader") ?: false
                runAsync(result) {
                    val svc = requireShizukuService()
                    val pfd = svc.openFileReadOnly(srcPath)
                        ?: throw IllegalStateException("Cannot open $srcPath via Shizuku")
                    pfd.use {
                        ParcelFileDescriptor.AutoCloseInputStream(it).use { input ->
                            streamCopyWithOptionalStrip(input, File(dstPath), strip)
                        }
                    }
                }
                true
            }

            "officialCachePickSafTree" -> {
                val initialPackage = call.argument<String>("initialPackage")
                pickSafTree(initialPackage, result)
                true
            }

            "officialCacheSafListTree" -> {
                val treeUri = call.argument<String>("treeUri") ?: ""
                val maxDepth = call.argument<Int>("maxDepth") ?: 5
                runAsync(result) {
                    safListTreeJson(treeUri, maxDepth)
                }
                true
            }

            "officialCacheSafReadText" -> {
                val docUri = call.argument<String>("docUri") ?: ""
                val maxBytes = call.argument<Int>("maxBytes") ?: (8 * 1024 * 1024)
                runAsync(result) {
                    safReadText(docUri, maxBytes)
                }
                true
            }

            "officialCacheSafReadBytes" -> {
                val docUri = call.argument<String>("docUri") ?: ""
                val maxBytes = call.argument<Int>("maxBytes") ?: 65536
                runAsync(result) {
                    activity.contentResolver.openInputStream(Uri.parse(docUri))?.use { input ->
                        readHeadBytes(input, maxBytes)
                    }
                }
                true
            }

            "officialCacheSafCopyFile" -> {
                val docUri = call.argument<String>("docUri") ?: ""
                val dstPath = call.argument<String>("dstPath") ?: ""
                val strip = call.argument<Boolean>("stripNineZeroHeader") ?: false
                runAsync(result) {
                    val input = activity.contentResolver.openInputStream(Uri.parse(docUri))
                        ?: throw IllegalStateException("Cannot open SAF URI $docUri")
                    input.use {
                        streamCopyWithOptionalStrip(it, File(dstPath), strip)
                    }
                }
                true
            }

            "officialCacheAvailableBytes" -> {
                val dirPath = call.argument<String>("dirPath")
                result.success(queryAvailableBytes(dirPath))
                true
            }

            else -> false
        }
    }

    private fun <T> runAsync(result: MethodChannel.Result, block: () -> T) {
        ioExecutor.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (e: Throwable) {
                mainHandler.post {
                    result.error("OFFICIAL_CACHE_ERROR", e.message ?: e.toString(), null)
                }
            }
        }
    }

    private fun isPackageInstalled(pkg: String): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                activity.packageManager.getPackageInfo(
                    pkg,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                activity.packageManager.getPackageInfo(pkg, 0)
            }
            true
        } catch (_: Throwable) {
            false
        }
    }

    private fun detectEnv(): Map<String, Any> {
        val installed = OFFICIAL_PACKAGES.filter { isPackageInstalled(it) }
        val shizukuInstalled = isPackageInstalled(SHIZUKU_PACKAGE)
        val shizukuRunning = try {
            Shizuku.pingBinder() && !Shizuku.isPreV11()
        } catch (_: Throwable) {
            false
        }
        val shizukuGranted = if (shizukuRunning) {
            try {
                Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
            } catch (_: Throwable) {
                false
            }
        } else {
            false
        }
        val persistedUris = try {
            activity.contentResolver.persistedUriPermissions
                .filter { it.isReadPermission }
                .map { it.uri.toString() }
        } catch (_: Throwable) {
            emptyList()
        }
        val shizukuUid = if (shizukuRunning) {
            try {
                Shizuku.getUid()
            } catch (_: Throwable) {
                -1
            }
        } else {
            -1
        }
        return mapOf(
            "installedPackages" to installed,
            "sdkInt" to Build.VERSION.SDK_INT,
            "shizukuInstalled" to shizukuInstalled,
            "shizukuRunning" to shizukuRunning,
            "shizukuGranted" to shizukuGranted,
            "shizukuUid" to shizukuUid,
            "availableBytes" to queryAvailableBytes(null),
            "persistedSafUris" to persistedUris,
        )
    }

    private fun requestShizukuPermission(result: MethodChannel.Result) {
        try {
            if (!Shizuku.pingBinder() || Shizuku.isPreV11()) {
                result.success(false)
                return
            }
            if (Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED) {
                result.success(true)
                return
            }
            pendingShizukuResult?.success(false)
            pendingShizukuResult = result
            Shizuku.requestPermission(SHIZUKU_REQ_CODE)
        } catch (_: Throwable) {
            pendingShizukuResult = null
            result.success(false)
        }
    }

    private fun getAppVersionCode(): Int {
        return try {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                activity.packageManager.getPackageInfo(
                    activity.packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                activity.packageManager.getPackageInfo(activity.packageName, 0)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode.toInt()
            } else {
                @Suppress("DEPRECATION")
                info.versionCode
            }
        } catch (_: Throwable) {
            1
        }
    }

    private fun requireShizukuService(timeoutMs: Long = 12000L): IShizukuFileService {
        synchronized(serviceLock) {
            val existing = shizukuService
            if (existing != null && existing.asBinder().pingBinder()) {
                return existing
            }
        }
        val binderAlive = try {
            Shizuku.pingBinder()
        } catch (e: Throwable) {
            throw IllegalStateException("Shizuku pingBinder error: ${e.message ?: e}")
        }
        if (!binderAlive) {
            throw IllegalStateException("Shizuku binder not alive (service not running or provider missing)")
        }
        if (Shizuku.isPreV11()) {
            throw IllegalStateException("Shizuku version is too old (pre-v11)")
        }
        val perm = try {
            Shizuku.checkSelfPermission()
        } catch (e: Throwable) {
            throw IllegalStateException("Shizuku checkSelfPermission error: ${e.message ?: e}")
        }
        if (perm != PackageManager.PERMISSION_GRANTED) {
            throw IllegalStateException("Shizuku permission not granted (status=$perm)")
        }

        val latch = CountDownLatch(1)
        val bindError = AtomicReference<Throwable?>(null)
        val args = Shizuku.UserServiceArgs(
            ComponentName(activity.packageName, ShizukuFileService::class.java.name),
        )
            .tag("pilibabel_cache_svc")
            .daemon(false)
            .processNameSuffix("shizuku_cache")
            .debuggable(false)
            .version(getAppVersionCode())

        val conn = object : ServiceConnection {
            override fun onServiceConnected(name: ComponentName?, service: IBinder?) {
                if (service != null && service.pingBinder()) {
                    synchronized(serviceLock) {
                        shizukuService = IShizukuFileService.Stub.asInterface(service)
                    }
                }
                latch.countDown()
            }

            override fun onServiceDisconnected(name: ComponentName?) {
                synchronized(serviceLock) {
                    shizukuService = null
                }
            }
        }

        mainHandler.post {
            try {
                boundArgs = args
                serviceConnection = conn
                Shizuku.bindUserService(args, conn)
            } catch (e: Throwable) {
                bindError.set(e)
                latch.countDown()
            }
        }
        val finished = latch.await(timeoutMs, TimeUnit.MILLISECONDS)
        val svc = synchronized(serviceLock) { shizukuService }
        if (svc != null) {
            return svc
        }
        val err = bindError.get()
        if (err != null) {
            throw IllegalStateException("Shizuku bindUserService failed: ${err.message ?: err}", err)
        }
        if (!finished) {
            throw IllegalStateException("Shizuku UserService bind timed out after ${timeoutMs}ms")
        }
        throw IllegalStateException("Shizuku UserService connected with null/dead binder")
    }

    private fun pickSafTree(initialPackage: String?, result: MethodChannel.Result) {
        if (pendingSafResult != null) {
            pendingSafResult?.success(null)
            pendingSafResult = null
        }
        pendingSafResult = result
        try {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                addFlags(
                    Intent.FLAG_GRANT_READ_URI_PERMISSION or
                        Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                        Intent.FLAG_GRANT_PREFIX_URI_PERMISSION,
                )
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !initialPackage.isNullOrBlank()) {
                    val docId = "primary:Android/data/$initialPackage/download"
                    val initialUri = DocumentsContract.buildDocumentUri(
                        "com.android.externalstorage.documents",
                        docId,
                    )
                    putExtra(DocumentsContract.EXTRA_INITIAL_URI, initialUri)
                }
            }
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, SAF_PICK_REQ_CODE)
        } catch (_: Throwable) {
            pendingSafResult = null
            result.success(null)
        }
    }

    private fun safListTreeJson(treeUriString: String, maxDepth: Int): String {
        val result = JSONArray()
        val treeUri = Uri.parse(treeUriString)
        val root = DocumentFile.fromTreeUri(activity, treeUri) ?: return result.toString()
        val depthLimit = maxDepth.coerceIn(1, 8)

        fun walk(dir: DocumentFile, relPrefix: String, depth: Int) {
            if (depth > depthLimit) return
            val children = try {
                dir.listFiles()
            } catch (_: Throwable) {
                emptyArray()
            }
            for (child in children) {
                val name = child.name ?: continue
                if (name.endsWith(".tmp") || name.endsWith(".part")) continue
                val rel = if (relPrefix.isEmpty()) name else "$relPrefix/$name"
                val isDir = child.isDirectory
                result.put(
                    JSONObject()
                        .put("p", rel)
                        .put("u", child.uri.toString())
                        .put("d", isDir)
                        .put("s", if (isDir) 0L else child.length()),
                )
                if (isDir && depth < depthLimit) {
                    walk(child, rel, depth + 1)
                }
            }
        }

        walk(root, "", 1)
        return result.toString()
    }

    private fun safReadText(docUriString: String, maxBytes: Int): String? {
        val limit = maxBytes.coerceIn(1024, 32 * 1024 * 1024)
        return try {
            activity.contentResolver.openInputStream(Uri.parse(docUriString))?.use { input ->
                val out = ByteArrayOutputStream()
                val buf = ByteArray(16 * 1024)
                var total = 0
                while (total < limit) {
                    val toRead = minOf(buf.size, limit - total)
                    val read = input.read(buf, 0, toRead)
                    if (read <= 0) break
                    out.write(buf, 0, read)
                    total += read
                }
                out.toString(Charsets.UTF_8.name())
            }
        } catch (_: Throwable) {
            null
        }
    }

    private fun readHeadBytes(input: InputStream, maxBytes: Int): ByteArray {
        val limit = maxBytes.coerceIn(1, 256 * 1024)
        val out = ByteArrayOutputStream()
        val buf = ByteArray(minOf(limit, 8192))
        var total = 0
        while (total < limit) {
            val read = input.read(buf, 0, minOf(buf.size, limit - total))
            if (read <= 0) break
            out.write(buf, 0, read)
            total += read
        }
        return out.toByteArray()
    }

    private fun streamCopyWithOptionalStrip(
        input: InputStream,
        dstFile: File,
        stripNineZeroHeader: Boolean,
    ): Long {
        dstFile.parentFile?.let { parent ->
            if (!parent.exists()) parent.mkdirs()
        }
        val buf = ByteArray(COPY_BUFFER_SIZE)
        var written = 0L
        FileOutputStream(dstFile).use { output ->
            var firstChunk = true
            while (true) {
                val read = input.read(buf)
                if (read <= 0) break
                if (firstChunk && stripNineZeroHeader) {
                    firstChunk = false
                    var headerRead = read
                    while (headerRead < 9) {
                        val extra = input.read(buf, headerRead, buf.size - headerRead)
                        if (extra <= 0) break
                        headerRead += extra
                    }
                    val hasNineZeros = headerRead >= 9 && (0 until 9).all { buf[it] == 0x30.toByte() }
                    val offset = if (hasNineZeros) 9 else 0
                    val count = headerRead - offset
                    if (count > 0) {
                        output.write(buf, offset, count)
                        written += count
                    }
                    continue
                }
                firstChunk = false
                output.write(buf, 0, read)
                written += read
            }
        }
        return written
    }

    private fun queryAvailableBytes(dirPath: String?): Long {
        return try {
            val target = if (!dirPath.isNullOrBlank() && File(dirPath).exists()) {
                File(dirPath)
            } else {
                activity.getExternalFilesDir(null) ?: activity.filesDir
            }
            StatFs(target.absolutePath).availableBytes
        } catch (_: Throwable) {
            -1L
        }
    }
}
