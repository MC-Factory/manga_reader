// DATA · Manga
// A manga as the app keeps it on the phone. Plain data: it knows how to turn
// itself into JSON and back, nothing about screens or storage.

package com.mcfactory.mangareader.data

import androidx.compose.ui.graphics.Color
import org.json.JSONArray
import org.json.JSONObject

data class Manga(
    val id: String,
    val title: String,
    /** Id of the cover file in the library; null without a cover. */
    val cover: String? = null,
    /** Number of chapters; the app counts the stored ones. */
    val chapters: Int = 0,
    /** Number of the chapter being read; 0 when none. */
    val current: Int = 0,
    /** Page being read in that chapter; 0 is the first one. */
    val page: Int = 0,
    val lists: List<String> = emptyList(),
    /** Milliseconds since 1970. */
    val created: Long = 0,
    val updated: Long = 0,
) {
    /** Flat placeholder color, always the same for the same manga. */
    val color: Color get() = palette[id.fold(0) { hash, c -> (hash * 31 + c.code) and 0x7fffffff } % palette.size]

    fun toJson() = JSONObject(toFields())

    /** What the JSON holds, as plain values. */
    internal fun toFields(): Map<String, Any?> = mapOf(
        "id" to id,
        "title" to title,
        "cover" to cover,
        "chapters" to chapters,
        "current" to current,
        "page" to page,
        "lists" to lists,
        "created" to created,
        "updated" to updated,
    )

    companion object {
        private val palette = listOf(
            Color(0xFFD9CBEF),
            Color(0xFFC6E3E0),
            Color(0xFFF0D9C8),
            Color(0xFFCFD5EE),
            Color(0xFFF2D0DA),
            Color(0xFFD6E8C9),
        )

        /** Null when the record is broken (no id or title). */
        fun fromJson(json: JSONObject): Manga? = fromFields { name ->
            when (val value = json.opt(name)) {
                is JSONArray -> List(value.length(), value::opt)
                else -> value
            }
        }

        /** Anything unknown or of another type gives the default. */
        internal fun fromFields(field: (String) -> Any?): Manga? {
            fun number(name: String) = (field(name) as? Number)?.toLong() ?: 0
            return Manga(
                id = field("id") as? String ?: return null,
                title = field("title") as? String ?: return null,
                cover = field("cover") as? String,
                chapters = number("chapters").toInt(),
                current = number("current").toInt(),
                page = number("page").toInt(),
                lists = (field("lists") as? List<*>).orEmpty().filterIsInstance<String>(),
                created = number("created"),
                updated = number("updated"),
            )
        }
    }
}

/** Library filters: id and name. User-defined lists come with R12. */
val mangaLists = listOf("all" to "All", "fav" to "Favorites", "read" to "Reading", "later" to "To read")

fun List<Manga>.newestFirst() = sortedByDescending { it.created }

/** The mangas of a list ("all" for every one) whose title has the text. */
fun List<Manga>.search(text: String, list: String = "all"): List<Manga> {
    val query = text.trim()
    return filter { (list == "all" || list in it.lists) && it.title.contains(query, ignoreCase = true) }
}
