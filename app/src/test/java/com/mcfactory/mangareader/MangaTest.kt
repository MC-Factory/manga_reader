package com.mcfactory.mangareader

import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.data.newestFirst
import com.mcfactory.mangareader.data.search
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * `org.json` is part of Android and does nothing on the computer, so these
 * tests use the plain values that go into the JSON and come out of it.
 */
class MangaTest {
    private val full = Manga(
        id = "m1",
        title = "Ñandú 漫画 \"1\"",
        cover = "cover-m1-a",
        chapters = 12,
        current = 3,
        page = 8,
        lists = listOf("fav", "read"),
        created = 1_797_000_000_000,
        updated = 1_797_000_000_001,
    )

    private fun read(fields: Map<String, Any?>) = Manga.fromFields(fields::get)

    @Test
    fun everyFieldComesBack() {
        assertEquals(full, read(full.toFields()))
        val plain = Manga(id = "m2", title = "Plain")
        assertEquals(plain, read(plain.toFields()))
    }

    @Test
    fun recordsWithoutIdOrTitleAreBroken() {
        assertNull(read(emptyMap()))
        assertNull(read(full.toFields() - "id"))
        assertNull(read(full.toFields() - "title"))
        assertNull(read(full.toFields() + ("title" to 5)))
    }

    @Test
    fun wrongValuesGiveTheDefaults() {
        val odd = mapOf("id" to "m", "title" to "T", "cover" to 1, "chapters" to "x", "lists" to listOf("fav", 2), "created" to true)
        assertEquals(Manga(id = "m", title = "T", lists = listOf("fav")), read(odd))
        // A small number comes out of the JSON as an Int.
        assertEquals(7L, read(full.toFields() + ("created" to 7))?.created)
    }

    @Test
    fun placeholderColorDependsOnlyOnTheId() {
        assertEquals(full.color, Manga(id = full.id, title = "Other").color)
        val colors = (0 until 200).map { Manga(id = "manga-long-id-$it", title = "").color }
        assertEquals(6, colors.toSet().size)
    }

    @Test
    fun newestGoesFirst() {
        val mangas = listOf(2L, 3L, 1L).map { Manga(id = "$it", title = "", created = it) }
        assertEquals(listOf("3", "2", "1"), mangas.newestFirst().map { it.id })
    }

    @Test
    fun searchLooksInTheTitleAndTheList() {
        val mangas = listOf(
            Manga(id = "a", title = "One Piece", lists = listOf("fav")),
            Manga(id = "b", title = "ONE-PUNCH MAN"),
            Manga(id = "c", title = "Berserk", lists = listOf("fav", "later")),
        )
        fun ids(text: String, list: String = "all") = mangas.search(text, list).joinToString("") { it.id }
        assertEquals("abc", ids(" "))
        assertEquals("ab", ids(" one "))
        assertEquals("ac", ids("", "fav"))
        assertEquals("a", ids("one", "fav"))
        assertTrue(ids("naruto").isEmpty())
    }
}
