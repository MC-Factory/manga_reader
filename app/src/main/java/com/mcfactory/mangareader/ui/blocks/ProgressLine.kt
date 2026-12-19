// BLOCK · ProgressLine
// Thin progress bar. `reverse` fills it from right to left (manga-style
// reading).

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle

/** `value` goes from 0 to 1. */
@Composable
fun ProgressLine(value: Float, modifier: Modifier = Modifier, reverse: Boolean = false, height: Dp = 4.dp) {
    val s = LocalStyle.current
    val filled = value.coerceIn(0f, 1f)
    Box(
        modifier
            .semantics { progressBarRangeInfo = ProgressBarRangeInfo(filled, 0f..1f) }
            .fillMaxWidth()
            .height(height)
            .clip(CircleShape)
            .background(s.track),
        contentAlignment = if (reverse) Alignment.CenterEnd else Alignment.CenterStart,
    ) {
        Box(Modifier.fillMaxWidth(filled).fillMaxHeight().background(s.accent))
    }
}
