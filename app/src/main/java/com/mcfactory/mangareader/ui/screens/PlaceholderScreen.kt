// SCREEN · Placeholder
// Stand-in for screens that are not built yet (Library, Home, Create).

package com.mcfactory.mangareader.ui.screens

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.blocks.LargeTitle

@Composable
fun PlaceholderScreen(title: String, note: String) {
    val s = LocalStyle.current
    Column(Modifier.fillMaxSize().safeDrawingPadding().padding(s.s4)) {
        LargeTitle(title)
        BasicText(note, style = s.caption.copy(fontSize = 15.sp))
    }
}
