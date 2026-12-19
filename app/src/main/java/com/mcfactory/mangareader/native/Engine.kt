// NATIVE · Engine
// The only door to the Rust engine (native/ at the project root). Nothing
// else imports the bindings that UniFFI generates. Every library call runs
// off the main thread and fails with an IOException.

package com.mcfactory.mangareader.native

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.provider.OpenableColumns
import android.util.Size
import java.io.File
import java.io.IOException
import kotlin.math.roundToInt
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import org.json.JSONException
import org.json.JSONObject
import uniffi.manga_engine.InternalException
import uniffi.manga_engine.LibraryException
import uniffi.manga_engine.MangaLibrary
import uniffi.manga_engine.engineVersion
import uniffi.manga_engine.naturalOrder
import uniffi.manga_engine.shrinkImage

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

    /** Copies a file the user picked; it is never whole in memory. */
    suspend fun copyFile(context: Context, id: String, source: Uri) = call {
        withPicked(context, source) { copyFile(id, it.path) }
    }

    /** Null if it does not exist. */
    suspend fun file(id: String): File? = call { filePath(id)?.let(::File) }

    suspend fun deleteFile(id: String) = call { deleteFile(id) }

    // ---- Drafts: the pages of a chapter that is not saved yet ----

    /**
     * Fills a draft with pictures the user picked and gives its pages, sorted
     * by file name. Reads JPEG, PNG, WebP and GIF.
     */
    suspend fun draftFromImages(context: Context, draft: String, sources: List<Uri>): List<String> {
        val order = call { naturalOrder(sources.map { name(context, it) }) }
        return order.map { i -> call { withPicked(context, sources[i.toInt()]) { draftAddImage(draft, it.path) } } }
    }

    /** The same with the pictures inside a CBZ/ZIP file; empty if there are none. */
    suspend fun draftFromZip(context: Context, draft: String, source: Uri): List<String> = call {
        withPicked(context, source) { draftFromZip(draft, it.path) }
    }

    /** A page of a draft, like `image`. */
    suspend fun draftImage(draft: String, page: String, width: Int, height: Int): Bitmap? = call {
        draftPagePath(draft, page)?.let { path -> decode(width, height) { BitmapFactory.decodeFile(path, it) } }
    }

    /** A page of a draft as a JPEG with its long side at most `maxSide` pixels. */
    suspend fun shrinkDraftPage(draft: String, page: String, maxSide: Int, quality: Int = 85): ByteArray = call {
        val path = draftPagePath(draft, page) ?: throw IOException("The page is gone")
        shrinkImage(path, maxSide.toUInt(), quality.toUByte())
    }

    /** Turns the pages in `order` into library files and gives their ids. If it fails, the draft stays. */
    suspend fun saveDraft(draft: String, chapterId: String, order: List<String>): List<String> =
        call { saveDraft(draft, chapterId, order) }

    suspend fun discardDraft(draft: String) = call { discardDraft(draft) }

    /** The file name of something the user picked. */
    suspend fun fileName(context: Context, source: Uri): String = withContext(Dispatchers.IO) { name(context, source) }

    private fun name(context: Context, source: Uri): String {
        val columns = arrayOf(OpenableColumns.DISPLAY_NAME)
        val name = context.contentResolver.query(source, columns, null, null, null)?.use {
            if (it.moveToFirst()) it.getString(0) else null
        }
        return name ?: source.lastPathSegment.orEmpty()
    }

    // ---- Pictures ----

    /**
     * A picture the user picked as a JPEG, right side up and with its long
     * side at most `maxSide` pixels. Reads JPEG, PNG, WebP and GIF.
     */
    suspend fun shrinkImage(context: Context, source: Uri, maxSide: Int, quality: Int = 85): ByteArray =
        withContext(Dispatchers.IO) {
            try {
                withPicked(context, source) { shrinkImage(it.path, maxSide.toUInt(), quality.toUByte()) }
            } catch (e: LibraryException) {
                throw IOException(e)
            } catch (e: InternalException) {
                // A decoder gave up on a damaged file.
                throw IOException(e)
            } catch (e: LinkageError) {
                throw IOException(e)
            }
        }

    /**
     * An image file of the library, straight from disk and no larger than
     * needed to fill `width` x `height` pixels. Null if missing or broken.
     */
    suspend fun image(id: String, width: Int, height: Int): Bitmap? = call {
        filePath(id)?.let { path -> decode(width, height) { BitmapFactory.decodeFile(path, it) } }
    }

    /** The same for an image that is not saved yet. */
    suspend fun image(bytes: ByteArray, width: Int, height: Int): Bitmap? = withContext(Dispatchers.Default) {
        decode(width, height) { BitmapFactory.decodeByteArray(bytes, 0, bytes.size, it) }
    }

    /**
     * A page as large as it can be inside `width` x `height` pixels, never
     * larger than the file. Null if missing or broken.
     */
    suspend fun page(id: String, width: Int, height: Int): Bitmap? = call {
        val path = filePath(id) ?: return@call null
        val size = imageSize(path) ?: return@call null
        val scale = minOf(width / size.width.toFloat(), height / size.height.toFloat(), 1f)
        val options = BitmapFactory.Options().apply {
            inSampleSize = 1
            while (scale * inSampleSize * 2 <= 1f) inSampleSize *= 2
            // The decoder does the rest of the reduction, with these two as a fraction.
            inDensity = size.width / inSampleSize
            inTargetDensity = (size.width * scale).roundToInt().coerceAtLeast(1)
        }
        BitmapFactory.decodeFile(path, options)
    }

    /** Size in pixels of each image file, without decoding it. Null for the missing or broken ones. */
    suspend fun imageSizes(ids: List<String>): List<Size?> = call { ids.map { id -> filePath(id)?.let(::imageSize) } }

    private fun imageSize(path: String): Size? {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        val _ = BitmapFactory.decodeFile(path, options)
        return if (options.outWidth > 0 && options.outHeight > 0) Size(options.outWidth, options.outHeight) else null
    }

    /** Bytes the whole library takes. */
    suspend fun size(): Long = call { size().toLong() }

    private suspend fun <T> call(action: MangaLibrary.() -> T): T = withContext(Dispatchers.IO) {
        val opened = opening.withLock { library } ?: throw IOException("The library is not open")
        try {
            opened.action()
        } catch (e: LibraryException) {
            throw IOException(e)
        } catch (e: InternalException) {
            // A decoder gave up on a damaged file.
            throw IOException(e)
        }
    }

    /**
     * Android gives a picked file as a stream, not as a path, so it goes
     * through a temporary file.
     */
    private inline fun <T> withPicked(context: Context, source: Uri, action: (File) -> T): T {
        val temp = File.createTempFile("picked", null, context.cacheDir)
        try {
            val input = context.contentResolver.openInputStream(source) ?: throw IOException("Cannot open $source")
            input.use { from -> temp.outputStream().use { from.copyTo(it) } }
            return action(temp)
        } finally {
            temp.delete()
        }
    }

    /** Reads the size first, then skips pixels while the image still fills the space. */
    private inline fun decode(width: Int, height: Int, read: (BitmapFactory.Options) -> Bitmap?): Bitmap? {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        val _ = read(options)
        var sample = 1
        while (options.outWidth / (sample * 2) >= width && options.outHeight / (sample * 2) >= height) sample *= 2
        options.inJustDecodeBounds = false
        options.inSampleSize = sample
        return read(options)
    }

    private fun parse(json: String): JSONObject? = try {
        JSONObject(json)
    } catch (_: JSONException) {
        null
    }
}
