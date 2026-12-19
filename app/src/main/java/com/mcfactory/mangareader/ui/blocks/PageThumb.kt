// BLOCK · PageThumb
// Numbered page thumbnail, with an optional tag (First, Last) and a ring when
// selected. It takes the width it is given.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

/** Width of a page divided by its height. */
private const val PAGE_SHAPE = 1 / 1.42f

@Composable
fun PageThumb(
    number: Int,
    image: ImageBitmap?,
    onPressed: () -> Unit,
    modifier: Modifier = Modifier,
    tag: String? = null,
    selected: Boolean = false,
) {
    val s = LocalStyle.current
    val shape = RoundedCornerShape(s.rSmall)
    Pressable(
        onPressed,
        modifier.fillMaxWidth().aspectRatio(PAGE_SHAPE),
        label = if (tag == null) "Page $number" else "Page $number, $tag",
        selected = selected,
    ) {
        Box(Modifier.clip(shape).background(s.track)) {
            if (image != null) Image(image, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
            Row(Modifier.fillMaxWidth().padding(6.dp), Arrangement.SpaceBetween) {
                Badge("$number")
                if (tag != null) Badge(tag)
            }
            // On top, so the picture does not cover it.
            Box(Modifier.fillMaxSize().border(if (selected) 3.dp else 1.dp, if (selected) s.accent else s.line, shape))
        }
    }
}

@Composable
private fun Badge(text: String) {
    val s = LocalStyle.current
    BasicText(
        text,
        Modifier.background(s.surface, CircleShape).padding(horizontal = s.s2, vertical = 3.dp),
        style = s.caption.copy(color = s.fg, fontSize = 12.sp, fontWeight = FontWeight.Bold),
        maxLines = 1,
    )
}
