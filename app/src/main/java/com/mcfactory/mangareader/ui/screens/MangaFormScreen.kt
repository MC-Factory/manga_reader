// SCREEN · Manga form
// Composes blocks: CircleIconButton, LargeTitle, SectionLabel, Surface,
// CoverImage, BlockButton, FieldRow.
// Creates a manga or edits one: cover and name. It does not save anything
// itself; it reports through callbacks.

package com.mcfactory.mangareader.ui.screens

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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.data.Manga
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.BlockButton
import com.mcfactory.mangareader.ui.blocks.BlockButtonKind
import com.mcfactory.mangareader.ui.blocks.CircleIconButton
import com.mcfactory.mangareader.ui.blocks.CoverImage
import com.mcfactory.mangareader.ui.blocks.FieldRow
import com.mcfactory.mangareader.ui.blocks.LargeTitle
import com.mcfactory.mangareader.ui.blocks.SectionLabel
import com.mcfactory.mangareader.ui.blocks.Surface
import java.io.IOException
import kotlinx.coroutines.launch

/** A picked cover: the bytes to save and the picture to show. */
class NewCover(val bytes: ByteArray, val image: ImageBitmap)

/** What the form hands back when saving. Without `newCover` the current one stays, unless `removeCover`. */
class MangaDraft(val title: String, val newCover: NewCover? = null, val removeCover: Boolean = false)

/**
 * `manga` is the one being edited; null to create a new one. `onPickCover`
 * opens the picker and gives null if nothing was chosen. It and `onSave` fail
 * with an IOException. `onOpenChapters` goes to the manga's view; null hides it.
 */
@Composable
fun MangaFormScreen(
    manga: Manga?,
    cover: @Composable (Manga, DpSize) -> ImageBitmap?,
    onPickCover: suspend (DpSize) -> NewCover?,
    onSave: suspend (MangaDraft) -> Unit,
    onBack: () -> Unit,
    onOpenChapters: (() -> Unit)? = null,
) {
    val s = LocalStyle.current
    val scope = rememberCoroutineScope()
    val size = DpSize(112.dp, 160.dp)
    var name by rememberSaveable { mutableStateOf(manga?.title.orEmpty()) }
    var newCover by remember { mutableStateOf<NewCover?>(null) }
    var removed by rememberSaveable { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var problem by remember { mutableStateOf<String?>(null) }

    /** Runs one thing at a time; if it fails, says why below the button. */
    fun run(failure: String, action: suspend () -> Unit) {
        if (busy) return
        busy = true
        problem = null
        scope.launch {
            try {
                action()
            } catch (_: IOException) {
                problem = failure
            } finally {
                busy = false
            }
        }
    }

    val current = if (manga != null && !removed) cover(manga, size) else null
    val shown = newCover?.image ?: current
    val hasCover = newCover != null || (manga?.cover != null && !removed)
    val empty = name.isBlank()

    Column(
        Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
            .safeDrawingPadding()
            .padding(start = s.s4, top = s.s2, end = s.s4, bottom = 100.dp),
    ) {
        CircleIconButton(R.drawable.ic_chevron_left, "Back", onBack, Modifier.padding(bottom = s.s3), filled = true)
        LargeTitle(if (manga == null) "New manga" else "Edit manga")
        SectionLabel("Cover")
        Surface(padding = PaddingValues(s.s3)) {
            Row(horizontalArrangement = Arrangement.spacedBy(s.s4), verticalAlignment = Alignment.CenterVertically) {
                CoverImage(
                    shown,
                    color = manga?.color,
                    label = if (hasCover) null else "No cover",
                    width = size.width,
                    height = size.height,
                )
                Column(Modifier.weight(1f), Arrangement.spacedBy(s.s2)) {
                    BasicText(
                        when {
                            newCover != null -> "New cover ready."
                            hasCover -> "Current cover. Upload another to change it."
                            else -> "Upload the cover image."
                        },
                        style = s.caption,
                    )
                    BlockButton(
                        label = if (hasCover) "Change image" else "Upload image",
                        onPressed = {
                            run("This image cannot be used. Try another one.") {
                                onPickCover(size)?.let { newCover = it }
                            }
                        }.takeUnless { busy },
                        kind = BlockButtonKind.Secondary,
                        expand = true,
                    )
                    if (hasCover) {
                        BlockButton(
                            label = "Remove",
                            onPressed = {
                                newCover = null
                                removed = true
                                problem = null
                            }.takeUnless { busy },
                            kind = BlockButtonKind.Plain,
                            expand = true,
                        )
                    }
                }
            }
        }
        Spacer(Modifier.height(s.s5))
        SectionLabel("Details")
        FieldRow("Name", name, { name = it }, placeholder = "Title of the manga")
        Spacer(Modifier.height(s.s5 + 4.dp))
        BlockButton(
            label = if (manga == null) "Create manga" else "Save changes",
            onPressed = {
                run("Could not save. Check the free space and try again.") {
                    onSave(MangaDraft(name.trim(), newCover, removeCover = removed))
                }
            }.takeUnless { empty || busy },
            expand = true,
            height = 52.dp,
        )
        val note = problem ?: if (empty) "Write a name to continue." else null
        if (note != null) {
            BasicText(
                note,
                Modifier.fillMaxWidth().padding(top = s.s2).semantics { liveRegion = LiveRegionMode.Polite },
                style = s.caption.copy(textAlign = TextAlign.Center),
            )
        }
        if (onOpenChapters != null) {
            BlockButton(
                label = "See chapters and add one",
                onPressed = onOpenChapters.takeUnless { busy },
                modifier = Modifier.padding(top = s.s2),
                kind = BlockButtonKind.Plain,
                expand = true,
            )
        }
    }
}
