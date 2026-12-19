// BLOCK · BlockButton
// Button with text (and optional icon).
//   Primary   → filled with the accent color
//   Secondary → soft fill
//   Plain     → text only, in the accent color

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

enum class BlockButtonKind { Primary, Secondary, Plain }

/** Disabled when `onPressed` is null. `icon` is a drawable. `expand` takes the whole width. */
@Composable
fun BlockButton(
    label: String,
    onPressed: (() -> Unit)?,
    modifier: Modifier = Modifier,
    icon: Int? = null,
    kind: BlockButtonKind = BlockButtonKind.Primary,
    expand: Boolean = false,
    height: Dp = 48.dp,
) {
    val s = LocalStyle.current
    val (fill, color) = when (kind) {
        BlockButtonKind.Primary -> s.accent to s.onAccent
        BlockButtonKind.Secondary -> s.soft to s.fg
        BlockButtonKind.Plain -> Color.Transparent to s.accent
    }
    Pressable(onPressed, if (expand) modifier.fillMaxWidth() else modifier) {
        Row(
            Modifier.height(height).background(fill, CircleShape).padding(horizontal = s.s5),
            horizontalArrangement = Arrangement.spacedBy(s.s2, Alignment.CenterHorizontally),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            if (icon != null) Image(painterResource(icon), null, Modifier.size(20.dp), colorFilter = ColorFilter.tint(color))
            BasicText(label, style = s.label.copy(color = color, fontSize = 16.sp), overflow = TextOverflow.Ellipsis, maxLines = 1)
        }
    }
}
