// SCREEN · Reader
// Composes blocks: Hideable, Surface, CircleIconButton, ProgressLine,
// Segmented.
// A chapter full screen with floating controls, in three modes: Manga (right
// to left), Western (left to right) and Scroll (one page below the other).
// Going past the last page opens the next chapter.

package com.mcfactory.mangareader.ui.screens

import androidx.compose.animation.core.tween
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.ScrollableState
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyListState
import androidx.compose.foundation.lazy.layout.LazyLayoutCacheWindow
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.PagerState
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.key
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.produceState
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.FilterQuality
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.input.nestedscroll.NestedScrollConnection
import androidx.compose.ui.input.nestedscroll.NestedScrollSource
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.input.pointer.PointerInputScope
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Velocity
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.data.Chapter
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.StyleData
import com.mcfactory.mangareader.ui.blocks.CircleIconButton
import com.mcfactory.mangareader.ui.blocks.HideFrom
import com.mcfactory.mangareader.ui.blocks.Hideable
import com.mcfactory.mangareader.ui.blocks.ProgressLine
import com.mcfactory.mangareader.ui.blocks.SegmentOption
import com.mcfactory.mangareader.ui.blocks.Segmented
import com.mcfactory.mangareader.ui.blocks.Surface
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.filterNotNull
import kotlinx.coroutines.launch

/** `leftArrow` is what the left arrow does: 1 goes forward, -1 back, null has no arrows. */
enum class ReaderMode(val label: String, internal val leftArrow: Int?) {
    Manga("Manga", 1),
    Western("Western", -1),
    Scroll("Scroll", null);

    /** Pages and progress go from right to left. */
    internal val reversed get() = this == Manga
    internal val paged get() = this != Scroll

    /**
     * What a tap at `x` does on a screen of this width: the sides turn the page
     * like the arrow on that side (1 forward, -1 back). Null shows or hides the
     * controls: the middle third, or anywhere without arrows.
     */
    internal fun tapTurn(x: Float, width: Int): Int? = when {
        leftArrow == null -> null
        x < width / 3f -> leftArrow
        x >= width * 2 / 3f -> -leftArrow
        else -> null
    }
}

/** Where the reader is: the chapter by its position in the list, and its page. Both start at 0. */
internal data class Place(val chapter: Int, val page: Int)

/** The place of a chapter by its number; the first chapter if it is not there. */
internal fun List<Chapter>.placeOf(number: Int, page: Int): Place {
    val chapter = indexOfFirst { it.number == number }.coerceAtLeast(0)
    return Place(chapter, page.coerceIn(0, lastPage(chapter)))
}

/** The first page of the next chapter (1) or the last one of the previous (-1). Null at the ends. */
internal fun List<Chapter>.changeChapter(from: Place, delta: Int): Place? {
    val chapter = from.chapter + delta
    if (chapter !in indices) return null
    return Place(chapter, if (delta > 0) 0 else lastPage(chapter))
}

/** One page forward (1) or back (-1); past the edges changes chapter. Null at the ends. */
internal fun List<Chapter>.turnPage(from: Place, delta: Int): Place? {
    val page = from.page + delta
    return if (page in this[from.chapter].pages.indices) from.copy(page = page) else changeChapter(from, delta)
}

private fun List<Chapter>.lastPage(chapter: Int) = (getOrNull(chapter)?.pages?.lastIndex ?: 0).coerceAtLeast(0)

/** A short message in place of the counter. Each one is different, even with the same text. */
private class Announcement(val text: String)

/** How far to pull past the edge to change chapter. */
private val pullDistance = 48.dp

/**
 * `chapters` are the ones of this manga, in any order and at least one;
 * `chapter` is the number of the one to open, at `page` (0 is the first).
 * `loadPage` decodes a page to fit a width and height in pixels, null if it
 * cannot be read; `loadRatios` gives the width / height of each page.
 * `onProgress` gets every chapter and page the user reaches.
 */
@Composable
fun ReaderScreen(
    title: String,
    chapters: List<Chapter>,
    chapter: Int,
    page: Int,
    mode: ReaderMode,
    loadPage: suspend (String, Int, Int) -> ImageBitmap?,
    loadRatios: suspend (List<String>) -> List<Float?>,
    onMode: (ReaderMode) -> Unit,
    onProgress: (Chapter, Int) -> Unit,
    onBack: () -> Unit,
) {
    val s = LocalStyle.current
    val list = remember(chapters) { chapters.sortedBy { it.number } }
    var place by remember { mutableStateOf(list.placeOf(chapter, page)) }
    val open = list[place.chapter]
    val pages = open.pages

    var controls by remember { mutableStateOf(true) }
    var said by remember { mutableStateOf<Announcement?>(null) }
    LaunchedEffect(said) {
        if (said == null) return@LaunchedEffect
        delay(1800)
        said = null
    }
    LaunchedEffect(place) { if (pages.isNotEmpty()) onProgress(open, place.page) }

    fun say(text: String) {
        said = Announcement(text)
        controls = true
    }

    /** `next` is the place in another chapter; null when there are no more. */
    fun openChapter(next: Place?, delta: Int) {
        if (next == null) return say(if (delta > 0) "Last chapter" else "First chapter")
        place = next
        say("Chapter ${list[next.chapter].number}")
    }

    /** From the pages of a chapter, which may already be the previous one. */
    fun reached(from: Int, page: Int) {
        if (place.chapter == from) place = place.copy(page = page)
    }

    val pager = remember(place.chapter, mode) { PagerState(place.page) { pages.size } }
    val scope = rememberCoroutineScope()
    // Page turns still sliding. Meanwhile the pager does not listen to the
    // finger, or it would stop the slide and keep the next quick tap.
    var turning by remember(pager) { mutableIntStateOf(0) }

    fun turn(delta: Int) {
        // From the page the pager is going to, so quick taps add up.
        val next = list.turnPage(Place(place.chapter, pager.targetPage), delta)
        if (next?.chapter == place.chapter) {
            scope.launch {
                turning++
                try {
                    pager.animateScrollToPage(next.page, animationSpec = tween(250))
                } finally {
                    turning--
                }
            }
        } else {
            openChapter(next, delta)
        }
    }

    // The page sits on black in both themes, like a photo viewer.
    BoxWithConstraints(Modifier.fillMaxSize().background(Color.Black)) {
        val width = constraints.maxWidth
        val height = constraints.maxHeight
        val onTap by rememberUpdatedState { x: Float ->
            val delta = mode.tapTurn(x, width)
            if (delta == null) controls = !controls else turn(delta)
        }
        if (pages.isEmpty()) {
            PageNote("This chapter has no pages.")
        } else {
            Box(
                Modifier
                    .fillMaxSize()
                    .clickable(null, indication = null, onClickLabel = if (controls) "Hide the controls" else "Show the controls") {
                        controls = !controls
                    }
                    // Takes every touch, as it knows where it was; the one above is for TalkBack and keyboards.
                    .pointerInput(Unit) { detectStillTaps { onTap(it) } },
            ) {
                key(place.chapter, mode) {
                    val shown = place.chapter
                    val onPull = { delta: Int -> openChapter(list.changeChapter(place, delta), delta) }
                    if (mode.paged) {
                        PagedPages(pages, pager, mode.reversed, turning == 0, width, height, loadPage, { reached(shown, it) }, onPull)
                    } else {
                        ScrollPages(pages, place.page, width, height, loadPage, loadRatios, { reached(shown, it) }, onPull)
                    }
                }
            }
        }

        Box(Modifier.fillMaxSize().safeDrawingPadding().padding(horizontal = s.s3, vertical = s.s2)) {
            Hideable(controls || pages.isEmpty(), Modifier.align(Alignment.TopCenter), HideFrom.Top) {
                Surface(Modifier.bar(), PaddingValues(start = s.s1, top = s.s1, end = s.s5, bottom = s.s1)) {
                    Row(horizontalArrangement = Arrangement.spacedBy(s.s1), verticalAlignment = Alignment.CenterVertically) {
                        CircleIconButton(R.drawable.ic_chevron_left, "Back", onBack)
                        Column(Modifier.weight(1f)) {
                            BasicText(title, style = s.label.copy(fontSize = 15.sp), overflow = TextOverflow.Ellipsis, maxLines = 1)
                            BasicText(open.label, style = s.caption, overflow = TextOverflow.Ellipsis, maxLines = 1)
                        }
                    }
                }
            }
            Hideable(controls && pages.isNotEmpty(), Modifier.align(Alignment.BottomCenter)) {
                Surface(Modifier.bar(), PaddingValues(s.s2)) {
                    Column(verticalArrangement = Arrangement.spacedBy(s.s2)) {
                        Row(horizontalArrangement = Arrangement.spacedBy(s.s2), verticalAlignment = Alignment.CenterVertically) {
                            Arrow(R.drawable.ic_chevron_left, mode.leftArrow, ::turn)
                            Column(
                                Modifier.weight(1f),
                                verticalArrangement = Arrangement.spacedBy(s.s2),
                                horizontalAlignment = Alignment.CenterHorizontally,
                            ) {
                                BasicText(
                                    said?.text ?: "Page ${place.page + 1} of ${pages.size}",
                                    Modifier.semantics { liveRegion = LiveRegionMode.Polite },
                                    style = s.label,
                                    overflow = TextOverflow.Ellipsis,
                                    maxLines = 1,
                                )
                                ProgressLine((place.page + 1f) / pages.size.coerceAtLeast(1), reverse = mode.reversed)
                            }
                            Arrow(R.drawable.ic_chevron_right, mode.leftArrow?.let { -it }, ::turn)
                        }
                        Segmented(ReaderMode.entries.map { SegmentOption(it, it.label) }, mode, onMode)
                    }
                }
            }
        }
    }
}

/**
 * Calls `onTap` with the x of a tap of one finger that stays in its place.
 * `detectTapGestures` would also take a drag that nobody else uses, such as
 * one up or down on a page, and turn the page with it.
 */
private suspend fun PointerInputScope.detectStillTaps(onTap: (Float) -> Unit) = awaitEachGesture {
    val down = awaitFirstDown()
    down.consume()
    while (true) {
        val touch = awaitPointerEvent().changes.singleOrNull() ?: return@awaitEachGesture
        val moved = (touch.position - down.position).getDistance() > viewConfiguration.touchSlop
        if (touch.isConsumed || moved) return@awaitEachGesture
        if (!touch.pressed) {
            touch.consume()
            return@awaitEachGesture onTap(down.position.x)
        }
    }
}

/** A touch between the buttons of a bar stays in the bar. */
private fun Modifier.bar() = widthIn(max = 520.dp).fillMaxWidth().pointerInput(Unit) { detectTapGestures {} }

/** Keeps its place without an arrow, so the bar is the same in every mode. */
@Composable
private fun Arrow(icon: Int, delta: Int?, onTurn: (Int) -> Unit) {
    if (delta == null) return Spacer(Modifier.size(LocalStyle.current.tap))
    CircleIconButton(icon, if (delta > 0) "Next page" else "Previous page", { onTurn(delta) })
}

/** One page at a time, with the ones beside it ready. */
@Composable
private fun PagedPages(
    pages: List<String>,
    pager: PagerState,
    reversed: Boolean,
    swipes: Boolean,
    width: Int,
    height: Int,
    loadPage: suspend (String, Int, Int) -> ImageBitmap?,
    onPage: (Int) -> Unit,
    onPull: (Int) -> Unit,
) {
    LaunchedEffect(pager) { snapshotFlow { pager.currentPage }.collect { onPage(it) } }
    val pull = with(LocalDensity.current) { pullDistance.toPx() }
    val edges = remember(pager) { EdgePull(pager, pull, { if (reversed) it.x else -it.x }, onPull) }
    HorizontalPager(
        state = pager,
        modifier = Modifier.fillMaxSize().nestedScroll(edges),
        beyondViewportPageCount = 1,
        userScrollEnabled = swipes,
        reverseLayout = reversed,
        key = { pages[it] },
    ) { i -> PageImage(pages[i], i, width, height, loadPage, Modifier.fillMaxSize()) }
}

/** One page below the other. The heights are known from the start, so nothing jumps while pages load. */
@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun ScrollPages(
    pages: List<String>,
    start: Int,
    width: Int,
    height: Int,
    loadPage: suspend (String, Int, Int) -> ImageBitmap?,
    loadRatios: suspend (List<String>) -> List<Float?>,
    onPage: (Int) -> Unit,
    onPull: (Int) -> Unit,
) {
    val ratios = produceState<List<Float?>?>(null) { value = loadRatios(pages) }.value ?: return
    val column = remember {
        // A low page opens in the middle of the screen, the others at their top.
        val startHeight = ratios[start]?.let { width / it } ?: height.toFloat()
        val offset = if (startHeight < height / 2f) ((startHeight - height) / 2).toInt() else 0
        LazyListState(LazyLayoutCacheWindow(aheadFraction = 1f, behindFraction = 1f), start, offset)
    }
    LaunchedEffect(column) {
        // Only once the user scrolls: opening a page does not change it.
        snapshotFlow { if (column.isScrollInProgress) column.middlePage() else null }.filterNotNull().collect { onPage(it) }
    }
    val pull = with(LocalDensity.current) { pullDistance.toPx() }
    val edges = remember(column) { EdgePull(column, pull, { -it.y }, onPull) }
    LazyColumn(Modifier.fillMaxSize().nestedScroll(edges), column) {
        items(pages.size, key = { pages[it] }) { i ->
            val ratio = ratios[i]
            val shape = if (ratio != null) {
                Modifier.fillMaxWidth().aspectRatio(ratio)
            } else {
                Modifier.fillMaxWidth().height(with(LocalDensity.current) { height.toDp() })
            }
            PageImage(pages[i], i, width, Int.MAX_VALUE, loadPage, shape)
        }
    }
}

/** The page under the middle of the screen; the last one at the end, even if it is low. */
private fun LazyListState.middlePage(): Int? {
    val info = layoutInfo
    if (!canScrollForward) return info.totalItemsCount - 1
    val middle = (info.viewportStartOffset + info.viewportEndOffset) / 2
    return info.visibleItemsInfo.find { middle >= it.offset && middle < it.offset + it.size }?.index
}

/**
 * Notices a drag that goes on past the first or the last page, and calls
 * `onPull` with -1 or 1. Only a drag that started at that edge counts.
 * `forward` is how much of a drag goes towards the last page.
 */
private class EdgePull(
    private val state: ScrollableState,
    private val distance: Float,
    private val forward: (Offset) -> Float,
    private val onPull: (Int) -> Unit,
) : NestedScrollConnection {
    private var dragging = false
    private var atStart = false
    private var atEnd = false
    private var pulled = 0f

    override fun onPreScroll(available: Offset, source: NestedScrollSource): Offset {
        if (source == NestedScrollSource.UserInput && !dragging) {
            dragging = true
            atStart = !state.canScrollBackward
            atEnd = !state.canScrollForward
            pulled = 0f
        }
        return Offset.Zero
    }

    override fun onPostScroll(consumed: Offset, available: Offset, source: NestedScrollSource): Offset {
        if (source != NestedScrollSource.UserInput) return Offset.Zero
        pulled += forward(available)
        if (atEnd && pulled > distance) {
            atEnd = false
            onPull(1)
        } else if (atStart && pulled < -distance) {
            atStart = false
            onPull(-1)
        }
        return Offset.Zero
    }

    override suspend fun onPreFling(available: Velocity): Velocity {
        dragging = false
        return Velocity.Zero
    }
}

/** What came out of reading a page; without an image it could not be read. */
private class ReadPage(val image: ImageBitmap?)

/** A page, in memory only while it is on screen or next to it. */
@Composable
private fun PageImage(
    file: String,
    index: Int,
    width: Int,
    height: Int,
    load: suspend (String, Int, Int) -> ImageBitmap?,
    modifier: Modifier,
) {
    val read by produceState<ReadPage?>(null, width, height) { value = ReadPage(load(file, width, height)) }
    Box(modifier) {
        val page = read ?: return@Box
        if (page.image == null) return@Box PageNote("This page could not be read.")
        Image(
            bitmap = page.image,
            contentDescription = "Page ${index + 1}",
            modifier = Modifier.fillMaxSize(),
            contentScale = ContentScale.Fit,
            filterQuality = FilterQuality.Medium,
        )
    }
}

@Composable
private fun PageNote(text: String) {
    Box(Modifier.fillMaxSize(), Alignment.Center) { BasicText(text, style = StyleData.dark().caption) }
}
