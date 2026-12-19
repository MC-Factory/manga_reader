package com.mcfactory.mangareader

import com.mcfactory.mangareader.data.Chapter
import com.mcfactory.mangareader.data.ChapterState
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.data.continueAt
import com.mcfactory.mangareader.data.latestFirst
import com.mcfactory.mangareader.data.state
import com.mcfactory.mangareader.data.summary
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

/** Like `MangaTest`, on the plain values of the JSON. */
class ChapterTest {
    private val full = Chapter(
        id = "c1",
        mangaId = "m1",
        number = 12,
        title = "The storm 嵐",
        pages = listOf("p1", "p2"),
        created = 1_797_000_000_000,
    )
    private val three = listOf(2, 3, 1).map { Chapter(id = "c$it", mangaId = "m1", number = it) }

    private fun read(fields: Map<String, Any?>) = Chapter.fromFields(fields::get)

    private fun manga(current: Int) = Manga(id = "m1", title = "T", current = current)

    @Test
    fun everyFieldComesBack() {
        assertEquals(full, read(full.toFields()))
        val plain = Chapter(id = "c2", mangaId = "m1", number = 1)
        assertEquals(plain, read(plain.toFields()))
    }

    @Test
    fun recordsWithoutIdMangaOrNumberAreBroken() {
        for (name in listOf("id", "mangaId", "number")) {
            assertNull(read(full.toFields() - name))
            assertNull(read(full.toFields() + (name to true)))
        }
    }

    @Test
    fun wrongValuesGiveTheDefaults() {
        val odd = mapOf("id" to "c", "mangaId" to "m", "number" to 4L, "title" to 1, "pages" to listOf("p", 2), "created" to "x")
        assertEquals(Chapter(id = "c", mangaId = "m", number = 4, pages = listOf("p")), read(odd))
    }

    @Test
    fun theLabelHasTheTitleIfThereIsOne() {
        assertEquals("Chapter 12 · The storm 嵐", full.label)
        assertEquals("Chapter 12", full.copy(title = "").label)
    }

    @Test
    fun highestNumberGoesFirst() {
        assertEquals(listOf(3, 2, 1), three.latestFirst().map { it.number })
    }

    @Test
    fun chaptersBeforeTheCurrentOneAreRead() {
        assertEquals(
            listOf(ChapterState.Unread, ChapterState.Current, ChapterState.Read),
            three.latestFirst().map { it.state(manga(current = 2)) },
        )
        assertEquals(setOf(ChapterState.Unread), three.map { it.state(manga(current = 0)) }.toSet())
    }

    @Test
    fun theSummaryCountsChapters() {
        assertEquals("3 chapters · reading Ch. 2", three.summary(manga(current = 2)))
        assertEquals("3 chapters", three.summary(manga(current = 0)))
        assertEquals("1 chapter", three.take(1).summary(manga(current = 0)))
        assertEquals("No chapters yet", emptyList<Chapter>().summary(manga(current = 0)))
    }

    @Test
    fun continueGoesToTheCurrentChapterOrTheFirst() {
        assertEquals(2, three.continueAt(manga(current = 2)))
        assertEquals(1, three.continueAt(manga(current = 0)))
        assertNull(emptyList<Chapter>().continueAt(manga(current = 0)))
    }
}
