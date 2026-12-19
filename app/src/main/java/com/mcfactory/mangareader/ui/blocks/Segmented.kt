// BLOCK · Segmented
// Segmented control: pick one option among a few (2–4).

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

class SegmentOption<T>(val value: T, val label: String)

/** `track` is the soft background behind the options. Turn it off inside a panel. */
@Composable
fun <T> Segmented(
    options: List<SegmentOption<T>>,
    value: T,
    onChanged: (T) -> Unit,
    modifier: Modifier = Modifier,
    height: Dp = 44.dp,
    track: Boolean = true,
) {
    val s = LocalStyle.current
    Row(
        modifier
            .fillMaxWidth()
            .then(if (track) Modifier.background(s.soft, CircleShape).padding(3.dp) else Modifier),
    ) {
        for (option in options) {
            val active = option.value == value
            val fill by animateColorAsState(if (active) s.accent else s.accent.copy(alpha = 0f), tween(180), label = "fill")
            Pressable(onPressed = { onChanged(option.value) }, modifier = Modifier.weight(1f), selected = active) {
                Box(
                    Modifier.fillMaxWidth().height(height).background(fill, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    BasicText(
                        text = option.label,
                        style = s.label.copy(color = if (active) s.onAccent else s.fg),
                        overflow = TextOverflow.Ellipsis,
                        maxLines = 1,
                    )
                }
            }
        }
    }
}
