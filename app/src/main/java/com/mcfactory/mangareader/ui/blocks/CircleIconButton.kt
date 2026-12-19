// BLOCK · CircleIconButton
// Round icon-only button. `label` is required so screen readers know what it
// does.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

/**
 * `icon` is a drawable. `active` fills it with the accent color; null when the
 * button has no such state. `filled` gives it the surface color and a thin line.
 */
@Composable
fun CircleIconButton(
    icon: Int,
    label: String,
    onPressed: (() -> Unit)?,
    modifier: Modifier = Modifier,
    active: Boolean? = null,
    filled: Boolean = false,
    size: Dp = 44.dp,
) {
    val s = LocalStyle.current
    val on = active == true
    val fill = if (on) s.accent else if (filled) s.surface else Color.Transparent
    Pressable(onPressed, modifier, label = label, selected = active) {
        Box(
            Modifier
                .size(size)
                .background(fill, CircleShape)
                .then(if (filled && !on) Modifier.border(1.dp, s.line, CircleShape) else Modifier),
            contentAlignment = Alignment.Center,
        ) {
            Image(painterResource(icon), null, Modifier.size(size * 0.45f), colorFilter = ColorFilter.tint(if (on) s.onAccent else s.fg))
        }
    }
}
