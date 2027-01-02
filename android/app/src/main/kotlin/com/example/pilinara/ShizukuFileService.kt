package com.example.pilinara

import android.os.ParcelFileDescriptor
import android.os.Process
import androidx.annotation.Keep
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileInputStream
import kotlin.system.exitProcess

/**
 * Runs inside Shizuku's privileged user-service process (ADB uid 2000 or Root uid 0)
 * to list, inspect, and stream files from /Android/data/<official_pkg>/download/.
 */
@Keep
class ShizukuFileService @Keep constructor() : IShizukuFileService.Stub() {
    private fun resolveReadableFile(rawPath: String): File {
        val primary = File(rawPath)
        if (primary.exists() && primary.canRead()) {
            return primary
        }
        if (Process.myUid() == 0 && rawPath.startsWith("/storage/emulated/0/")) {
            val dataMedia = File(
                "/data/media/0/" + rawPath.removePrefix("/storage/emulated/0/"),
            )
            if (dataMedia.exists()) {
                return dataMedia
            }
        }
        return primary
    }

    override fun destroy() {
        exitProcess(0)
    }

    override fun exists(path: String?): Boolean {
        if (path.isNullOrBlank()) return false
        return try {
            resolveReadableFile(path).exists()
        } catch (_: Throwable) {
            false
        }
    }

    override fun listTreeJson(rootPath: String?, maxDepth: Int): String {
        val result = JSONArray()
        if (rootPath.isNullOrBlank()) return result.toString()
        val root = resolveReadableFile(rootPath)
        if (!root.exists() || !root.isDirectory) return result.toString()
        val topChildren = root.listFiles()
            ?: throw SecurityException(
                "Permission denied listing ${root.absolutePath} (uid=${Process.myUid()})",
            )
        val depthLimit = maxDepth.coerceIn(1, 8)
        val rootPrefix = root.absolutePath.trimEnd('/') + "/"

        fun walkChildren(children: Array<File>, depth: Int) {
            if (depth > depthLimit) return
            for (child in children) {
                val name = child.name
                if (name.endsWith(".tmp") || name.endsWith(".part")) continue
                val abs = child.absolutePath
                val rel = if (abs.startsWith(rootPrefix)) {
                    abs.substring(rootPrefix.length)
                } else {
                    name
                }
                val isDir = child.isDirectory
                result.put(
                    JSONObject()
                        .put("p", rel)
                        .put("a", abs)
                        .put("d", isDir)
                        .put("s", if (isDir) 0L else child.length()),
                )
                if (isDir && depth < depthLimit) {
                    val nested = try {
                        child.listFiles()
                    } catch (_: Throwable) {
                        null
                    }
                    if (nested != null) {
                        walkChildren(nested, depth + 1)
                    }
                }
            }
        }

        walkChildren(topChildren, 1)
        return result.toString()
    }

    override fun readTextFile(path: String?, maxBytes: Int): String? {
        if (path.isNullOrBlank()) return null
        val file = resolveReadableFile(path)
        if (!file.exists() || !file.isFile) return null
        val limit = maxBytes.coerceIn(1024, 32 * 1024 * 1024)
        return try {
            FileInputStream(file).use { input ->
                val toRead = minOf(file.length(), limit.toLong()).toInt()
                if (toRead <= 0) return@use ""
                val buf = ByteArray(toRead)
                var offset = 0
                while (offset < toRead) {
                    val read = input.read(buf, offset, toRead - offset)
                    if (read <= 0) break
                    offset += read
                }
                String(buf, 0, offset, Charsets.UTF_8)
            }
        } catch (_: Throwable) {
            null
        }
    }

    override fun openFileReadOnly(path: String?): ParcelFileDescriptor? {
        if (path.isNullOrBlank()) return null
        val file = resolveReadableFile(path)
        if (!file.exists() || !file.isFile) return null
        return ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY)
    }
}
