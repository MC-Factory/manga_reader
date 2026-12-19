// SCREEN · Library
// Composes blocks: SearchField, CircleIconButton, ChipBar, CoverCard,
// EdgeFade, Surface.
// Has no styles of its own: everything comes from the blocks and Style.

package com.mcfactory.mangareader.ui.screens

import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.WindowInsetsSides
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.only
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.data.mangaLists
import com.mcfactory.mangareader.data.search
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.ChipBar
import com.mcfactory.mangareader.ui.blocks.ChipOption
import com.mcfactory.mangareader.ui.blocks.CircleIconButton
import com.mcfactory.mangareader.ui.blocks.CoverCard
import com.mcfactory.mangareader.ui.blocks.EdgeFade
import com.mcfactory.mangareader.ui.blocks.SearchField
import com.mcfactory.mangareader.ui.blocks.Surface

/**
 * `mangas` is null until they are read. `cover` gives the cover of a manga for
 * the size it is shown at, or null without one.
 */
@Composable
fun LibraryScreen(
    mangas: List<Manga>?,
    cover: @Composable (Manga, DpSize) -> ImageBitmap?,
    onAdd: () -> Unit,
    onOpenManga: ((Manga) -> Unit)? = null,
) {
    val s = LocalStyle.current
    var query by rememberSaveable { mutableStateOf("") }
    var list by rememberSaveable { mutableStateOf("all") }
    var filters by rememberSaveable { mutableStateOf(false) }
    val items = mangas.orEmpty().search(query, list)
    val safe = WindowInsets.safeDrawing.asPaddingValues()
    val header = safe.calculateTopPadding() + s.s2 + 48.dp + if (filters) 44.dp + s.s2 else 0.dp

    Box(Modifier.fillMaxSize()) {
        EdgeFade(Modifier.fillMaxSize(), top = header) {
            if (mangas != null && items.isEmpty()) {
                Box(Modifier.fillMaxSize(), Alignment.Center) {
                    BasicText(
                        if (mangas.isEmpty()) "No mangas yet. Tap + to add one." else "No results",
                        style = s.caption.copy(fontSize = 14.sp),
                    )
                }
            }
            if (items.isNotEmpty()) LazyVerticalGrid(
                // Two columns on phones, more on wide windows.
                columns = GridCells.Adaptive(130.dp),
                modifier = Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal)),
                contentPadding = PaddingValues(s.s4, header + s.s4, s.s4, safe.calculateBottomPadding() + 100.dp),
                horizontalArrangement = Arrangement.spacedBy(s.s3 + 2.dp),
                verticalArrangement = Arrangement.spacedBy(s.s3 + 2.dp),
            ) {
                items(items, key = { it.id }) { manga ->
                    CoverCard(
                        title = manga.title,
                        subtitle = when {
                            manga.chapters == 0 -> "No chapters"
                            manga.current == 0 -> "Not started"
                            else -> "Ch. ${manga.current}"
                        },
                        image = cover(manga, DpSize(190.dp, 190.dp)),
                        placeholder = manga.color,
                        onPressed = onOpenManga?.let { { it(manga) } },
                    )
                }
            }
        }
        Column(
            Modifier
                .windowInsetsPadding(WindowInsets.safeDrawing.only(WindowInsetsSides.Horizontal + WindowInsetsSides.Top))
                .padding(start = s.s3, top = s.s2, end = s.s3),
            verticalArrangement = Arrangement.spacedBy(s.s2),
        ) {
            Row(horizontalArrangement = Arrangement.spacedBy(s.s2)) {
                SearchField(query, { query = it }, Modifier.weight(1f), label = "Search the library")
                Surface(padding = PaddingValues(2.dp)) {
                    Row {
                        CircleIconButton(
                            R.drawable.ic_filter,
                            "Filters",
                            onPressed = {
                                filters = !filters
                                list = "all"
                            },
                            active = filters,
                        )
                        CircleIconButton(R.drawable.ic_add, "Add manga", onAdd)
                    }
                }
            }
            if (filters) {
                Surface(Modifier.fillMaxWidth(), PaddingValues(horizontal = s.s1)) {
                    ChipBar(mangaLists.map { (id, name) -> ChipOption(id, name) }, list, { list = it })
                }
            }
        }
    }
}
