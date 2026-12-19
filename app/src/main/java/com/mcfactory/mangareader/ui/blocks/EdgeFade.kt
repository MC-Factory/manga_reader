// BLOCK · EdgeFade
// Fades the content that passes under the top and bottom bars (edge effect
// while scrolling). Wraps any list.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.layout.Box
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawWithCache
import androidx.compose.ui.graphics.BlendMode
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.CompositingStrategy
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

@Composable
fun EdgeFade(modifier: Modifier = Modifier, top: Dp = 100.dp, bottom: Dp = 110.dp, content: @Composable () -> Unit) {
    Box(
        modifier
            // Its own layer, so only the content fades and not what is behind.
            .graphicsLayer { compositingStrategy = CompositingStrategy.Offscreen }
            .drawWithCache {
                val height = size.height.coerceAtLeast(1f)
                val mask = Brush.verticalGradient(
                    0f to Color.Black.copy(alpha = 0.25f),
                    (top.toPx() / height).coerceIn(0f, 0.5f) to Color.Black,
                    1f - (bottom.toPx() / height).coerceIn(0f, 0.5f) to Color.Black,
                    1f to Color.Black.copy(alpha = 0.3f),
                )
                onDrawWithContent {
                    drawContent()
                    drawRect(mask, blendMode = BlendMode.DstIn)
                }
            },
    ) { content() }
}
