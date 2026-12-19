// BLOCK · CoverCard
// Cover with title and subtitle below. The image is optional: without one,
// the placeholder color is used.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

/** Without `onPressed` it is plain content, not a disabled button. */
@Composable
fun CoverCard(
    title: String,
    modifier: Modifier = Modifier,
    subtitle: String? = null,
    image: ImageBitmap? = null,
    placeholder: Color? = null,
    coverHeight: Dp = 190.dp,
    onPressed: (() -> Unit)? = null,
) {
    if (onPressed == null) {
        Card(title, subtitle, image, placeholder, coverHeight, modifier.semantics(mergeDescendants = true) {})
    } else {
        Pressable(onPressed, modifier, label = if (subtitle == null) title else "$title, $subtitle") {
            Card(title, subtitle, image, placeholder, coverHeight)
        }
    }
}

@Composable
private fun Card(
    title: String,
    subtitle: String?,
    image: ImageBitmap?,
    placeholder: Color?,
    coverHeight: Dp,
    modifier: Modifier = Modifier,
) {
    val s = LocalStyle.current
    val shape = RoundedCornerShape(s.rLarge - 2.dp)
    Column(
        modifier
            .fillMaxWidth()
            .background(s.surface, shape)
            .border(1.dp, s.line, shape)
            .padding(start = s.s2, top = s.s2, end = s.s2, bottom = s.s3),
    ) {
        Box(Modifier.fillMaxWidth().height(coverHeight).clip(RoundedCornerShape(s.rMedium - 4.dp))) {
            if (image != null) {
                Image(image, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
            } else {
                Box(Modifier.fillMaxSize().background(placeholder ?: s.track))
            }
        }
        Column(Modifier.padding(start = s.s1 + 2.dp, top = s.s2, end = s.s1 + 2.dp)) {
            BasicText(title, style = s.label, overflow = TextOverflow.Ellipsis, maxLines = 1)
            if (subtitle != null) {
                BasicText(subtitle, style = s.caption.copy(fontSize = 12.sp), overflow = TextOverflow.Ellipsis, maxLines = 1)
            }
        }
    }
}
