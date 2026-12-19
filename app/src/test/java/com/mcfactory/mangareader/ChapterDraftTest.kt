package com.mcfactory.mangareader

import com.mcfactory.mangareader.data.Chapter
import com.mcfactory.mangareader.data.chapterNumber
import com.mcfactory.mangareader.data.clashText
import com.mcfactory.mangareader.data.missingText
import com.mcfactory.mangareader.data.moved
import com.mcfactory.mangareader.data.nextNumber
import com.mcfactory.mangareader.data.pagesText
import com.mcfactory.mangareader.ui.screens.PagesSource
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ChapterDraftTest {
    private val pages = listOf("a", "b", "c", "d")

    @Test
    fun suggestsTheNumberAfterTheHighest() {
        assertEquals(1, emptyList<Chapter>().nextNumber())
        assertEquals(8, listOf(3, 7, 1).map { Chapter(id = "c$it", mangaId = "m", number = it) }.nextNumber())
    }

    @Test
    fun onlyWholeNumbersFromOneAreValid() {
        assertEquals(40, chapterNumber(" 40 "))
        for (text in listOf("", "0", "-1", "1.5", "x", "99999999999")) assertNull(text, chapterNumber(text))
    }

    @Test
    fun warnsWhenTheNumberExists() {
        assertEquals("Chapter 2 already exists; saving replaces it.", clashText(2, setOf(1, 2)))
        assertNull(clashText(3, setOf(1, 2)))
        assertNull(clashText(null, setOf(1, 2)))
    }

    @Test
    fun saysWhatIsMissingToSave() {
        assertEquals("Add at least one page.", missingText(null, emptyList()))
        assertEquals("Add at least one page.", missingText(1, emptyList()))
        assertEquals("Write a chapter number.", missingText(null, pages))
        assertNull(missingText(1, pages))
    }

    @Test
    fun movesOnePage() {
        assertEquals(listOf("c", "a", "b", "d"), pages.moved(2, 0))
        assertEquals(listOf("a", "c", "b", "d"), pages.moved(2, 1))
        assertEquals(listOf("a", "b", "d", "c"), pages.moved(2, 3))
        assertEquals(listOf("b", "c", "d", "a"), pages.moved(0, pages.lastIndex))
        assertEquals(pages, pages.moved(0, -1))
        assertEquals(pages, pages.moved(3, 9))
    }

    @Test
    fun byNameGoesBackToTheOrderOfTheSource() {
        val source = PagesSource("4 images", pages)
        assertEquals(pages, source.byName(pages.reversed()))
        // Without the ones that were removed.
        assertEquals(listOf("a", "d"), source.byName(listOf("d", "a")))
    }

    @Test
    fun countsPages() {
        assertEquals("1 page", pagesText(1))
        assertEquals("40 pages", pagesText(40))
    }
}
