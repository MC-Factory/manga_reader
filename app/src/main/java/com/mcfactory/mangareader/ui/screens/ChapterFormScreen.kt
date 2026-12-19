// SCREEN · Chapter form
// Composes blocks: CircleIconButton, LargeTitle, Notice, ActionCard, Surface,
// BlockButton, SectionLabel, FieldRow, PageThumb.
// New chapter: source, number and title, and the order of the pages. It keeps
// the order in memory and reports through callbacks; it stores nothing.

package com.mcfactory.mangareader.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.GridItemSpan
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.data.ChapterDraft
import com.mcfactory.mangareader.data.chapterNumber
import com.mcfactory.mangareader.data.clashText
import com.mcfactory.mangareader.data.missingText
import com.mcfactory.mangareader.data.moved
import com.mcfactory.mangareader.data.pagesText
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.ActionCard
import com.mcfactory.mangareader.ui.blocks.BlockButton
import com.mcfactory.mangareader.ui.blocks.BlockButtonKind
import com.mcfactory.mangareader.ui.blocks.CircleIconButton
import com.mcfactory.mangareader.ui.blocks.FieldRow
import com.mcfactory.mangareader.ui.blocks.LargeTitle
import com.mcfactory.mangareader.ui.blocks.Notice
import com.mcfactory.mangareader.ui.blocks.PageThumb
import com.mcfactory.mangareader.ui.blocks.SectionLabel
import com.mcfactory.mangareader.ui.blocks.Surface
import java.io.IOException
import kotlinx.coroutines.launch

/** What a picker brought: a name for it and its pages, sorted by file name. */
class PagesSource(val label: String, val pages: List<String>) {
    /** These pages in the order of their file names. */
    fun byName(chosen: List<String>): List<String> = chosen.toSet().let { left -> pages.filter { it in left } }
}

/**
 * `taken` are the chapter numbers the manga already has. The pickers give null
 * if nothing was chosen; they, `onUseAsCover` and `onSave` fail with an
 * IOException. `thumb` gives a page at the size it is shown, or null until it
 * is read.
 */
@Composable
fun ChapterFormScreen(
    mangaTitle: String,
    taken: Set<Int>,
    suggested: Int,
    thumb: @Composable (String, DpSize) -> ImageBitmap?,
    onPickImages: suspend () -> PagesSource?,
    onPickZip: suspend () -> PagesSource?,
    onUseAsCover: suspend (String) -> Unit,
    onSave: suspend (ChapterDraft) -> Unit,
    onBack: () -> Unit,
) {
    val s = LocalStyle.current
    val scope = rememberCoroutineScope()
    var numberText by remember { mutableStateOf("$suggested") }
    var title by remember { mutableStateOf("") }
    var source by remember { mutableStateOf<PagesSource?>(null) }
    var pages by remember { mutableStateOf(emptyList<String>()) }
    var selected by remember { mutableStateOf<Int?>(null) }
    var busy by remember { mutableStateOf(false) }
    var notice by remember { mutableStateOf<String?>(null) }

    /** Runs one thing at a time; if it fails, says why. */
    fun run(failure: String, action: suspend () -> Unit) {
        if (busy) return
        busy = true
        notice = null
        scope.launch {
            try {
                action()
            } catch (_: IOException) {
                notice = failure
            } finally {
                busy = false
            }
        }
    }

    fun pick(failure: String, picker: suspend () -> PagesSource?) = run(failure) {
        val picked = picker()
        if (picked != null && picked.pages.isEmpty()) {
            notice = "No images found in «${picked.label}»."
        } else if (picked != null) {
            source = picked
            pages = picked.pages
        }
    }

    fun select(index: Int?) {
        selected = index
        notice = null
    }

    fun order(next: List<String>) {
        pages = next
        select(null)
    }

    val number = chapterNumber(numberText)
    val missing = missingText(number, pages)
    val clash = clashText(number, taken)
    val from = source
    val safe = WindowInsets.safeDrawing.asPaddingValues()

    Box(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal))) {
        LazyVerticalGrid(
            columns = GridCells.Fixed(3),
            modifier = Modifier.fillMaxSize(),
            contentPadding = PaddingValues(
                start = s.s4,
                top = safe.calculateTopPadding() + s.s2,
                end = s.s4,
                // Room for the bar of the selected page.
                bottom = safe.calculateBottomPadding() + if (selected == null) 100.dp else 160.dp,
            ),
            horizontalArrangement = Arrangement.spacedBy(s.s2),
            verticalArrangement = Arrangement.spacedBy(s.s2),
        ) {
            item(span = { GridItemSpan(maxLineSpan) }) {
                Column {
                    CircleIconButton(R.drawable.ic_chevron_left, "Back", onBack, Modifier.padding(bottom = s.s3), filled = true)
                    LargeTitle("New chapter", subtitle = mangaTitle)
                    if (from == null) {
                        notice?.let { Notice(it, Modifier.padding(bottom = s.s4)) }
                        ActionCard(
                            icon = R.drawable.ic_images,
                            title = "Images",
                            onPressed = {
                                pick("Those images could not be read. Use JPG, PNG, WebP or GIF.", onPickImages)
                            }.takeUnless { busy },
                            subtitle = "Choose the pages; they are sorted by name",
                        )
                        Spacer(Modifier.height(s.s3))
                        ActionCard(
                            icon = R.drawable.ic_zip,
                            title = "CBZ or ZIP file",
                            onPressed = {
                                pick("That file could not be read. Choose a CBZ or ZIP with images.", onPickZip)
                            }.takeUnless { busy },
                            subtitle = "A chapter packed in one file",
                        )
                        if (busy) Note("Reading pages…")
                    } else {
                        Surface(padding = PaddingValues(start = s.s4, top = s.s2, end = s.s2, bottom = s.s2)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Column(Modifier.weight(1f).padding(end = s.s2)) {
                                    BasicText(from.label, style = s.bodyStrong, overflow = TextOverflow.Ellipsis, maxLines = 1)
                                    BasicText(pagesText(pages.size), style = s.caption)
                                }
                                BlockButton(
                                    label = "Change",
                                    onPressed = {
                                        source = null
                                        order(emptyList())
                                    }.takeUnless { busy },
                                    kind = BlockButtonKind.Secondary,
                                    height = 44.dp,
                                )
                            }
                        }
                        Spacer(Modifier.height(s.s5))
                        SectionLabel("Chapter")
                        FieldRow(
                            "Number",
                            numberText,
                            { text -> numberText = text.filter { it in '0'..'9' } },
                            numeric = true,
                        )
                        Spacer(Modifier.height(s.s2))
                        FieldRow("Title", title, { title = it }, placeholder = "Optional")
                        if (clash != null) {
                            BasicText(
                                clash,
                                Modifier
                                    .padding(start = s.s4, top = s.s2, end = s.s4)
                                    .semantics { liveRegion = LiveRegionMode.Polite },
                                style = s.caption.copy(color = s.accent),
                            )
                        }
                        Spacer(Modifier.height(s.s4))
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            SectionLabel("Pages · ${pages.size}", Modifier.weight(1f))
                            BlockButton("Reverse", { order(pages.reversed()) }, kind = BlockButtonKind.Plain, height = 44.dp)
                            BlockButton("By name", { order(from.byName(pages)) }, kind = BlockButtonKind.Plain, height = 44.dp)
                        }
                        BasicText(
                            "Tap a page to move it, remove it or use it as the cover.",
                            Modifier.padding(start = s.s4, end = s.s4, bottom = s.s1),
                            style = s.caption,
                        )
                    }
                }
            }
            // Without keys: the grid stays where it is when the order changes.
            items(pages.size) { i ->
                PageThumb(
                    number = i + 1,
                    image = thumb(pages[i], DpSize(112.dp, 160.dp)),
                    onPressed = { select(i.takeIf { it != selected }) },
                    tag = if (i == 0) "First" else if (i == pages.lastIndex) "Last" else null,
                    selected = selected == i,
                )
            }
            if (from != null) {
                item(span = { GridItemSpan(maxLineSpan) }) {
                    Column(Modifier.padding(top = s.s4)) {
                        BlockButton(
                            label = "Save chapter",
                            onPressed = {
                                run("Could not save. Check the free space and try again.") {
                                    onSave(ChapterDraft(checkNotNull(number), title.trim(), pages))
                                }
                            }.takeUnless { missing != null || busy },
                            expand = true,
                            height = 52.dp,
                        )
                        if (missing != null) Note(missing)
                    }
                }
            }
        }

        // Over the tab bar, in sight wherever the pages are.
        Column(
            Modifier
                .align(Alignment.BottomCenter)
                .fillMaxWidth()
                .padding(start = s.s4, end = s.s4, bottom = safe.calculateBottomPadding() + 80.dp),
            verticalArrangement = Arrangement.spacedBy(s.s2),
        ) {
            if (from != null) notice?.let { Notice(it) }
            selected?.let { index ->
                PageBar(
                    index = index,
                    last = pages.lastIndex,
                    onMove = { to ->
                        pages = pages.moved(index, to)
                        select(to)
                    },
                    onCover = {
                        run("Could not change the cover. Try again.") {
                            onUseAsCover(pages[index])
                            notice = "Page ${index + 1} is now the manga cover."
                        }
                    }.takeUnless { busy },
                    onRemove = { order(pages.filterIndexed { i, _ -> i != index }) }.takeUnless { busy },
                )
            }
        }
    }
}

/** What can be done with the selected page. */
@Composable
private fun PageBar(index: Int, last: Int, onMove: (Int) -> Unit, onCover: (() -> Unit)?, onRemove: (() -> Unit)?) {
    val s = LocalStyle.current
    Surface(padding = PaddingValues(start = s.s3, top = s.s1, end = s.s1, bottom = s.s1)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            BasicText("Page ${index + 1}", Modifier.weight(1f), style = s.label, overflow = TextOverflow.Ellipsis, maxLines = 1)
            CircleIconButton(R.drawable.ic_first_page, "Move to start", { onMove(0) }.takeIf { index > 0 })
            CircleIconButton(R.drawable.ic_chevron_left, "Move left", { onMove(index - 1) }.takeIf { index > 0 })
            CircleIconButton(R.drawable.ic_chevron_right, "Move right", { onMove(index + 1) }.takeIf { index < last })
            CircleIconButton(R.drawable.ic_last_page, "Move to end", { onMove(last) }.takeIf { index < last })
            CircleIconButton(R.drawable.ic_image, "Use as manga cover", onCover)
            CircleIconButton(R.drawable.ic_delete, "Remove page", onRemove)
        }
    }
}

/** Small centered text below a button. */
@Composable
private fun Note(text: String) {
    val s = LocalStyle.current
    BasicText(
        text,
        Modifier.fillMaxWidth().padding(top = s.s2).semantics { liveRegion = LiveRegionMode.Polite },
        style = s.caption.copy(textAlign = TextAlign.Center),
    )
}
