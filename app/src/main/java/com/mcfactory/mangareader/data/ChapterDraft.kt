// DATA · Chapter draft
// What the New chapter screen works with: the number, the title and the pages
// in the order the user left them, and what is missing to save them.

package com.mcfactory.mangareader.data

/** `pages` are pages of a draft in the engine, in reading order. */
data class ChapterDraft(val number: Int, val title: String, val pages: List<String>)

/** The number to suggest for a new chapter of a manga that has these ones. */
fun List<Chapter>.nextNumber(): Int = (maxOfOrNull { it.number } ?: 0) + 1

/** Null if the text is not a whole number from 1 on. */
fun chapterNumber(text: String): Int? = text.trim().toIntOrNull()?.takeIf { it > 0 }

/** Warns that saving replaces a chapter; null if the number is free. */
fun clashText(number: Int?, taken: Set<Int>): String? =
    if (number != null && number in taken) "Chapter $number already exists; saving replaces it." else null

/** Why the chapter cannot be saved yet; null if it can. */
fun missingText(number: Int?, pages: List<String>): String? = when {
    pages.isEmpty() -> "Add at least one page."
    number == null -> "Write a chapter number."
    else -> null
}

/** The same list with one item in another place; beyond the ends it stays at the end. */
fun <T> List<T>.moved(from: Int, to: Int): List<T> =
    toMutableList().apply { add(to.coerceIn(0, lastIndex), removeAt(from)) }

/** "1 page" or "12 pages". */
fun pagesText(count: Int): String = if (count == 1) "1 page" else "$count pages"
