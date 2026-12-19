// BASE · Pressable
// Shared touch behavior: shrinks slightly when pressed and exposes button
// semantics. It draws nothing; the block decides how it looks. Compose
// skips the animations when the system removes them.

package com.mcfactory.mangareader.ui.base

import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.defaultMinSize
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.selected
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

@Composable
fun Pressable(
    onPressed: (() -> Unit)?,
    modifier: Modifier = Modifier,
    label: String? = null,
    selected: Boolean? = null,
    minSize: Dp = 44.dp,
    content: @Composable () -> Unit,
) {
    val enabled = onPressed != null
    val touches = remember { MutableInteractionSource() }
    val down by touches.collectIsPressedAsState()
    val scale by animateFloatAsState(if (down) 0.95f else 1f, tween(160), label = "scale")
    val alpha by animateFloatAsState(if (enabled) 1f else 0.45f, tween(160), label = "alpha")
    Box(
        modifier = modifier
            .semantics {
                if (label != null) contentDescription = label
                if (selected != null) this.selected = selected
            }
            .clickable(touches, indication = null, enabled = enabled, role = Role.Button) { onPressed?.invoke() }
            .defaultMinSize(minSize, minSize)
            .graphicsLayer {
                scaleX = scale
                scaleY = scale
                this.alpha = alpha
            },
        contentAlignment = Alignment.Center,
        propagateMinConstraints = true,
    ) { content() }
}
