// BLOCK · LargeTitle
// Large screen title.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import com.mcfactory.mangareader.ui.base.LocalStyle

@Composable
fun LargeTitle(text: String, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    BasicText(text, modifier.padding(bottom = s.s5).semantics { heading() }, style = s.largeTitle)
}
