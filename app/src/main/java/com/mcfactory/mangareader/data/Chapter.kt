// DATA · Chapter
// A chapter of a manga: its number, optional title and the files of its
// pages. Plain data: it knows how to turn itself into JSON and back, and how
// the chapters of a manga relate to the one being read.

package com.mcfactory.mangareader.data

import org.json.JSONArray
import org.json.JSONObject

data class Chapter(
    val id: String,
    val mangaId: String,
    val number: Int,
    val title: String = "",
    /** Ids of the page files in the library, in reading order. */
    val pages: List<String> = emptyList(),
    /** Milliseconds since 1970. */
    val created: Long = 0,
) {
    /** "Chapter 3" or "Chapter 3 · The storm". */
    val label: String get() = if (title.isEmpty()) "Chapter $number" else "Chapter $number · $title"

    fun toJson() = JSONObject(toFields())

    /** What the JSON holds, as plain values. */
    internal fun toFields(): Map<String, Any?> = mapOf(
        "id" to id,
        "mangaId" to mangaId,
        "number" to number,
        "title" to title,
        "pages" to pages,
        "created" to created,
    )

    companion object {
        /** Null when the record is broken (no id, manga or number). */
        fun fromJson(json: JSONObject): Chapter? = fromFields { name ->
            when (val value = json.opt(name)) {
                is JSONArray -> List(value.length(), value::opt)
                else -> value
            }
        }

        /** Anything unknown or of another type gives the default. */
        internal fun fromFields(field: (String) -> Any?): Chapter? = Chapter(
            id = field("id") as? String ?: return null,
            mangaId = field("mangaId") as? String ?: return null,
            number = (field("number") as? Number)?.toInt() ?: return null,
            title = field("title") as? String ?: "",
            pages = (field("pages") as? List<*>).orEmpty().filterIsInstance<String>(),
            created = (field("created") as? Number)?.toLong() ?: 0,
        )
    }
}

enum class ChapterState { Read, Current, Unread }

/** The ones before the chapter being read are read. */
fun Chapter.state(manga: Manga): ChapterState = when {
    number < manga.current -> ChapterState.Read
    number == manga.current -> ChapterState.Current
    else -> ChapterState.Unread
}

/** Newest first: from the highest number to the lowest. */
fun List<Chapter>.latestFirst() = sortedByDescending { it.number }

/** Number of the chapter *Continue* opens: the one being read or else the first. Null without chapters. */
fun List<Chapter>.continueAt(manga: Manga): Int? =
    if (manga.current > 0 && isNotEmpty()) manga.current else minOfOrNull { it.number }

/** Page where a chapter opens: the saved one if it is being read, or else the first. */
fun Chapter.startPage(manga: Manga): Int =
    if (number == manga.current) manga.page.coerceIn(0, pages.lastIndex.coerceAtLeast(0)) else 0

/** "3 chapters · reading Ch. 2" or "No chapters yet". */
fun List<Chapter>.summary(manga: Manga): String {
    if (isEmpty()) return "No chapters yet"
    val count = if (size == 1) "1 chapter" else "$size chapters"
    return if (manga.current > 0) "$count · reading Ch. ${manga.current}" else count
}
