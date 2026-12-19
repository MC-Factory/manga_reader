// BLOCK · CoverImage
// A cover at a fixed size: the image if there is one, otherwise a flat
// placeholder color with an optional short text.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.ui.base.LocalStyle

@Composable
fun CoverImage(
    image: ImageBitmap?,
    modifier: Modifier = Modifier,
    color: Color? = null,
    label: String? = null,
    width: Dp = 112.dp,
    height: Dp = 160.dp,
    radius: Dp = LocalStyle.current.rMedium - 4.dp,
) {
    val s = LocalStyle.current
    Box(modifier.size(width, height).clip(RoundedCornerShape(radius)), Alignment.Center) {
        if (image != null) {
            Image(image, null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
        } else {
            Box(Modifier.fillMaxSize().background(color ?: s.track))
            // The given colors are light in both themes.
            val text = if (color != null) Color(0xFF111113) else s.muted
            if (label != null) BasicText(label, style = s.caption.copy(color = text, fontSize = 12.sp))
        }
    }
}
