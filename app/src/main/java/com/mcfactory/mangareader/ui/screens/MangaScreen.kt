// SCREEN · Manga
// Composes blocks: CircleIconButton, CoverImage, BlockButton, Notice,
// SectionLabel, GroupedList, TagText, Surface.
// One manga: header, Continue, Create chapter and the list of chapters.

package com.mcfactory.mangareader.ui.screens

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.data.Chapter
import com.mcfactory.mangareader.data.ChapterState
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.data.continueAt
import com.mcfactory.mangareader.data.latestFirst
import com.mcfactory.mangareader.data.pagesText
import com.mcfactory.mangareader.data.state
import com.mcfactory.mangareader.data.summary
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.BlockButton
import com.mcfactory.mangareader.ui.blocks.BlockButtonKind
import com.mcfactory.mangareader.ui.blocks.CircleIconButton
import com.mcfactory.mangareader.ui.blocks.CoverImage
import com.mcfactory.mangareader.ui.blocks.GroupRow
import com.mcfactory.mangareader.ui.blocks.GroupedList
import com.mcfactory.mangareader.ui.blocks.Notice
import com.mcfactory.mangareader.ui.blocks.SectionLabel
import com.mcfactory.mangareader.ui.blocks.Surface
import com.mcfactory.mangareader.ui.blocks.TagText

/**
 * `chapters` are the ones of this manga, in any order. `notice` is a short
 * message, for example "Changes saved".
 */
@Composable
fun MangaScreen(
    manga: Manga,
    chapters: List<Chapter>,
    cover: @Composable (Manga, DpSize) -> ImageBitmap?,
    notice: String?,
    onBack: () -> Unit,
    onEdit: () -> Unit,
    onContinue: () -> Unit,
    onCreateChapter: () -> Unit,
    onOpenChapter: (Chapter) -> Unit,
    onEditChapter: (Chapter) -> Unit,
) {
    val s = LocalStyle.current
    val size = DpSize(112.dp, 160.dp)
    val continueAt = chapters.continueAt(manga)
    Column(
        Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .safeDrawingPadding()
            .padding(start = s.s4, top = s.s2, end = s.s4, bottom = 100.dp),
    ) {
        Row(Modifier.fillMaxWidth().padding(bottom = s.s3), Arrangement.SpaceBetween) {
            CircleIconButton(R.drawable.ic_chevron_left, "Back", onBack, filled = true)
            CircleIconButton(R.drawable.ic_edit, "Edit manga", onEdit, filled = true)
        }
        Row(horizontalArrangement = Arrangement.spacedBy(s.s4), verticalAlignment = Alignment.Bottom) {
            CoverImage(cover(manga, size), color = manga.color, width = size.width, height = size.height)
            Column(Modifier.weight(1f)) {
                BasicText(manga.title, Modifier.semantics { heading() }, style = s.title)
                BasicText(chapters.summary(manga), Modifier.padding(top = s.s1), style = s.caption.copy(fontSize = 14.sp))
                if (continueAt != null) {
                    BlockButton("Continue Ch. $continueAt", onContinue, Modifier.padding(top = s.s3), expand = true, height = 44.dp)
                }
            }
        }
        Spacer(Modifier.height(s.s6 - 4.dp))
        if (notice != null) Notice(notice, Modifier.padding(bottom = s.s4))
        BlockButton(
            label = "Create chapter",
            onPressed = onCreateChapter,
            icon = R.drawable.ic_add,
            kind = BlockButtonKind.Secondary,
            expand = true,
            height = 56.dp,
        )
        Spacer(Modifier.height(s.s5))
        SectionLabel("Chapters")
        if (chapters.isEmpty()) {
            Surface(Modifier.fillMaxWidth(), PaddingValues(horizontal = s.s4, vertical = s.s5 - 4.dp)) {
                BasicText(
                    "No chapters yet. Tap «Create chapter» to add the first one.",
                    Modifier.fillMaxWidth(),
                    style = s.caption.copy(fontSize = 14.sp, textAlign = TextAlign.Center),
                )
            }
        } else {
            GroupedList(
                chapters.latestFirst().map { chapter ->
                    val state = chapter.state(manga)
                    GroupRow(
                        title = chapter.label,
                        subtitle = pagesText(chapter.pages.size),
                        dimmed = state == ChapterState.Read,
                        trailing = {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                when (state) {
                                    ChapterState.Read -> Image(
                                        painterResource(R.drawable.ic_check),
                                        contentDescription = "Read",
                                        modifier = Modifier.size(18.dp),
                                        colorFilter = ColorFilter.tint(s.muted),
                                    )
                                    ChapterState.Current -> TagText("Reading")
                                    ChapterState.Unread -> {}
                                }
                                CircleIconButton(R.drawable.ic_edit, "Edit chapter ${chapter.number}", { onEditChapter(chapter) })
                            }
                        },
                        onPressed = { onOpenChapter(chapter) },
                    )
                },
            )
        }
    }
}
