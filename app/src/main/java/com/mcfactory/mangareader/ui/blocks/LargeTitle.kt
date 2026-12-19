// BLOCK · LargeTitle
// Large screen title with optional subtitle.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.heading
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.ui.base.LocalStyle

@Composable
fun LargeTitle(text: String, modifier: Modifier = Modifier, subtitle: String? = null) {
    val s = LocalStyle.current
    Column(modifier.padding(bottom = s.s5)) {
        BasicText(text, Modifier.semantics { heading() }, style = s.largeTitle)
        if (subtitle != null) BasicText(subtitle, Modifier.padding(top = s.s1), style = s.caption.copy(fontSize = 15.sp))
    }
}
