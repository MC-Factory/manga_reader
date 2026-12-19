// BLOCK · ChipBar
// Horizontal row of filters. One selected at a time.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.background
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

class ChipOption<T>(val value: T, val label: String)

@Composable
fun <T> ChipBar(options: List<ChipOption<T>>, value: T, onChanged: (T) -> Unit, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    Row(modifier.horizontalScroll(rememberScrollState())) {
        for (option in options) {
            val active = option.value == value
            Pressable(onPressed = { onChanged(option.value) }, selected = active) {
                // The box keeps the chip at 36 dp inside the 44 dp touch target.
                Box(contentAlignment = Alignment.Center) {
                    Box(
                        Modifier
                            .padding(end = s.s1)
                            .height(36.dp)
                            .background(if (active) s.accent else Color.Transparent, CircleShape)
                            .padding(horizontal = s.s4 - 2.dp),
                        contentAlignment = Alignment.Center,
                    ) {
                        BasicText(option.label, style = s.label.copy(color = if (active) s.onAccent else s.fg), maxLines = 1)
                    }
                }
            }
        }
    }
}
