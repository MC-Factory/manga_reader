// BLOCK · TagText
// A short bold label in the accent color, for example "Reading".

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.ui.base.LocalStyle

@Composable
fun TagText(text: String, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    BasicText(text, modifier, style = s.caption.copy(color = s.accent, fontSize = 12.sp, fontWeight = FontWeight.Bold))
}
