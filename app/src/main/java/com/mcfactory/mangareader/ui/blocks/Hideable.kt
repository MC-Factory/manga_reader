// BLOCK · Hideable
// Shows or hides floating controls with a smooth slide (like a video player).
// While hidden they receive no touches and screen readers skip them.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier

enum class HideFrom { Top, Bottom }

/** `from` is the edge of the screen it slides to. */
@Composable
fun Hideable(visible: Boolean, modifier: Modifier = Modifier, from: HideFrom = HideFrom.Bottom, content: @Composable () -> Unit) {
    val away = { height: Int -> (height * if (from == HideFrom.Top) -0.4f else 0.4f).toInt() }
    AnimatedVisibility(
        visible = visible,
        modifier = modifier,
        enter = slideInVertically(tween(280), away) + fadeIn(tween(200)),
        exit = slideOutVertically(tween(280), away) + fadeOut(tween(200)),
    ) { content() }
}
