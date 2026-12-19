// NATIVE · Engine
// The only door to the Rust engine (native/ at the project root). Nothing
// else imports the bindings that UniFFI generates. Every library call runs
// off the main thread and fails with an IOException.

package com.mcfactory.mangareader.native

import android.content.Context
import android.net.Uri
import java.io.File
import java.io.IOException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import org.json.JSONException
import org.json.JSONObject
import uniffi.manga_engine.LibraryException
import uniffi.manga_engine.MangaLibrary
import uniffi.manga_engine.engineVersion

object Engine {
    private val opening = Mutex()
    private var library: MangaLibrary? = null

    /** Version of the Rust crate; null if it was not built for this processor. */
    fun version(): String? = try {
        engineVersion()
    } catch (_: LinkageError) {
        null
    }

    /** Opens the library, only the first time. False if it cannot be used. */
    suspend fun open(context: Context): Boolean = withContext(Dispatchers.IO) {
        opening.withLock {
            try {
                if (library == null) library = MangaLibrary.open(File(context.filesDir, "library").path)
                true
            } catch (_: LibraryException) {
                false
            } catch (_: LinkageError) {
                false
            }
        }
    }

    // ---- Records: small JSON texts by kind ("manga", "chapter") ----

    suspend fun put(kind: String, id: String, json: JSONObject) = call { put(kind, id, json.toString()) }

    /** Null if it does not exist or is broken. */
    suspend fun get(kind: String, id: String): JSONObject? = call { get(kind, id)?.let(::parse) }

    /** Every record of a kind by id, without the broken ones. */
    suspend fun list(kind: String): Map<String, JSONObject> = call {
        buildMap { for (record in list(kind)) parse(record.json)?.let { put(record.id, it) } }
    }

    suspend fun delete(kind: String, id: String) = call { delete(kind, id) }

    // ---- Files: covers and pages ----

    suspend fun putFile(id: String, bytes: ByteArray) = call { putFile(id, bytes) }

    /**
     * Copies a file the user picked. Android gives it as a stream, not as a
     * path, so it goes through a temporary file; it is never whole in memory.
     */
    suspend fun copyFile(context: Context, id: String, source: Uri) = call {
        val temp = File.createTempFile("picked", null, context.cacheDir)
        try {
            val input = context.contentResolver.openInputStream(source) ?: throw IOException("Cannot open $source")
            input.use { from -> temp.outputStream().use { from.copyTo(it) } }
            copyFile(id, temp.path)
        } finally {
            temp.delete()
        }
    }

    /** Null if it does not exist. */
    suspend fun file(id: String): File? = call { filePath(id)?.let(::File) }

    suspend fun deleteFile(id: String) = call { deleteFile(id) }

    /** Bytes the whole library takes. */
    suspend fun size(): Long = call { size().toLong() }

    private suspend fun <T> call(action: MangaLibrary.() -> T): T = withContext(Dispatchers.IO) {
        val opened = opening.withLock { library } ?: throw IOException("The library is not open")
        try {
            opened.action()
        } catch (e: LibraryException) {
            throw IOException(e)
        }
    }

    private fun parse(json: String): JSONObject? = try {
        JSONObject(json)
    } catch (_: JSONException) {
        null
    }
}
