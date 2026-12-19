// BLOCK · Surface
// Flat panel with the surface color and a thin line.
// Use: bars, panels, cards.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle

@Composable
fun Surface(modifier: Modifier = Modifier, padding: PaddingValues = PaddingValues(), content: @Composable () -> Unit) {
    val s = LocalStyle.current
    val shape = RoundedCornerShape(s.rLarge)
    Box(modifier.background(s.surface, shape).border(1.dp, s.line, shape).padding(padding)) { content() }
}
