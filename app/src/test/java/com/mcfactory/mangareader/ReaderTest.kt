package com.mcfactory.mangareader

import com.mcfactory.mangareader.data.Chapter
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.data.continueAt
import com.mcfactory.mangareader.data.startPage
import com.mcfactory.mangareader.ui.screens.Place
import com.mcfactory.mangareader.ui.screens.ReaderMode
import com.mcfactory.mangareader.ui.screens.changeChapter
import com.mcfactory.mangareader.ui.screens.placeOf
import com.mcfactory.mangareader.ui.screens.turnPage
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ReaderTest {
    /** Chapters 1, 2 and 5 with three, two and four pages. */
    private val list = listOf(1 to 3, 2 to 2, 5 to 4).map { (number, pages) ->
        Chapter(id = "c$number", mangaId = "m", number = number, pages = List(pages) { "p$number-$it" })
    }

    private fun manga(current: Int, page: Int) = Manga(id = "m", title = "T", current = current, page = page)

    @Test
    fun theLeftArrowGoesForwardOnlyInManga() {
        assertEquals(listOf(1, -1, null), ReaderMode.entries.map { it.leftArrow })
    }

    @Test
    fun onlyMangaGoesFromRightToLeft() {
        assertEquals(listOf(true, false, false), ReaderMode.entries.map { it.reversed })
        assertEquals(listOf(true, true, false), ReaderMode.entries.map { it.paged })
    }

    @Test
    fun aTapOnASideTurnsThePageLikeItsArrow() {
        fun turns(mode: ReaderMode) = listOf(0f, 299f, 300f, 599f, 600f, 899f).map { mode.tapTurn(it, 900) }
        assertEquals(listOf(1, 1, null, null, -1, -1), turns(ReaderMode.Manga))
        assertEquals(listOf(-1, -1, null, null, 1, 1), turns(ReaderMode.Western))
    }

    @Test
    fun aTapInScrollNeverTurnsThePage() {
        assertEquals(listOf(null, null, null), listOf(0f, 450f, 899f).map { ReaderMode.Scroll.tapTurn(it, 900) })
    }

    @Test
    fun pagesTurnInsideAChapter() {
        assertEquals(Place(0, 1), list.turnPage(Place(0, 0), 1))
        assertEquals(Place(0, 0), list.turnPage(Place(0, 1), -1))
    }

    @Test
    fun pastTheEdgesTheChapterChanges() {
        assertEquals(Place(1, 0), list.turnPage(Place(0, 2), 1))
        assertEquals(Place(1, 1), list.turnPage(Place(2, 0), -1))
        assertEquals(Place(2, 0), list.changeChapter(Place(1, 1), 1))
        assertEquals(Place(0, 2), list.changeChapter(Place(1, 0), -1))
    }

    @Test
    fun nothingComesBeforeTheFirstChapterOrAfterTheLast() {
        assertNull(list.turnPage(Place(0, 0), -1))
        assertNull(list.turnPage(Place(2, 3), 1))
        assertNull(list.changeChapter(Place(0, 0), -1))
        assertNull(list.changeChapter(Place(2, 3), 1))
    }

    @Test
    fun aChapterWithoutPagesOpensAtZero() {
        val more = list + Chapter(id = "c6", mangaId = "m", number = 6)
        assertEquals(Place(3, 0), more.placeOf(6, 4))
        assertEquals(Place(3, 0), more.changeChapter(Place(2, 3), 1))
    }

    @Test
    fun opensByNumberAndNeverPastTheLastPage() {
        assertEquals(Place(2, 3), list.placeOf(5, 3))
        assertEquals(Place(1, 1), list.placeOf(2, 9))
        assertEquals(Place(0, 0), list.placeOf(4, 0))
    }

    @Test
    fun aRowOpensTheSavedPageOnlyInTheCurrentChapter() {
        assertEquals(listOf(0, 0, 2), list.map { it.startPage(manga(current = 5, page = 2)) })
        assertEquals(listOf(0, 0, 0), list.map { it.startPage(manga(current = 0, page = 0)) })
        // The chapter was replaced by a shorter one.
        assertEquals(1, list[1].startPage(manga(current = 2, page = 9)))
    }

    @Test
    fun continueOpensTheSavedPageOrTheBeginning() {
        fun start(manga: Manga) = list.find { it.number == list.continueAt(manga) }?.let { it.number to it.startPage(manga) }
        assertEquals(5 to 2, start(manga(current = 5, page = 2)))
        assertEquals(1 to 0, start(manga(current = 0, page = 0)))
    }
}
