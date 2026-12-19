// BLOCK · SectionLabel
// Small gray title above a group.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle

@Composable
fun SectionLabel(text: String, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    BasicText(text, modifier.padding(start = s.s4, bottom = s.s1 + 2.dp).semantics { heading() }, style = s.section)
}
