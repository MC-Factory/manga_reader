// SCREEN · Manga list
// Composes blocks: CircleIconButton, LargeTitle, GroupedList, CoverImage.
// Picks the manga to edit.

package com.mcfactory.mangareader.ui.screens

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.CircleIconButton
import com.mcfactory.mangareader.ui.blocks.CoverImage
import com.mcfactory.mangareader.ui.blocks.GroupRow
import com.mcfactory.mangareader.ui.blocks.GroupedList
import com.mcfactory.mangareader.ui.blocks.LargeTitle

/** `cover` gives the cover of a manga for the size it is shown at, or null without one. */
@Composable
fun MangaListScreen(
    mangas: List<Manga>,
    cover: @Composable (Manga, DpSize) -> ImageBitmap?,
    onPick: (Manga) -> Unit,
    onBack: () -> Unit,
) {
    val s = LocalStyle.current
    val size = DpSize(34.dp, 48.dp)
    Column(
        Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .safeDrawingPadding()
            .padding(start = s.s4, top = s.s2, end = s.s4, bottom = 100.dp),
    ) {
        CircleIconButton(R.drawable.ic_chevron_left, "Back", onBack, Modifier.padding(bottom = s.s3), filled = true)
        LargeTitle("Edit manga")
        if (mangas.isEmpty()) {
            BasicText("No mangas yet. Create one first.", style = s.caption.copy(fontSize = 14.sp))
        } else {
            GroupedList(
                mangas.map { manga ->
                    GroupRow(
                        title = manga.title,
                        subtitle = if (manga.chapters == 1) "1 chapter" else "${manga.chapters} chapters",
                        leading = {
                            CoverImage(cover(manga, size), color = manga.color, width = size.width, height = size.height, radius = 7.dp)
                        },
                        onPressed = { onPick(manga) },
                    )
                },
            )
        }
    }
}
