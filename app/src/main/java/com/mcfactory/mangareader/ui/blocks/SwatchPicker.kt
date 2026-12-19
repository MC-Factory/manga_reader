// BLOCK · SwatchPicker
// Row of color circles; the selected one has a ring. Selects by position.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

/**
 * `brush` is painted instead of the color while not selected (for a free
 * color), with `icon`, a drawable, over it.
 */
class Swatch(val color: Color, val label: String, val brush: Brush? = null, val icon: Int? = null)

@Composable
fun SwatchPicker(swatches: List<Swatch>, selected: Int, onChanged: (Int) -> Unit, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    FlowRow(
        modifier.widthIn(max = 52.dp * swatches.size).fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
    ) {
        swatches.forEachIndexed { i, swatch ->
            val active = i == selected
            Pressable(onPressed = { onChanged(i) }, label = swatch.label, selected = active) {
                Box(Modifier.size(s.tap), contentAlignment = Alignment.Center) {
                    if (active) {
                        Box(Modifier.size(32.dp).border(2.dp, swatch.color, CircleShape))
                        Box(Modifier.size(24.dp).background(swatch.color, CircleShape))
                    } else {
                        val fill = swatch.brush?.let { Modifier.background(it, CircleShape) }
                            ?: Modifier.background(swatch.color, CircleShape)
                        Box(Modifier.size(28.dp).then(fill), contentAlignment = Alignment.Center) {
                            if (swatch.icon != null) {
                                Image(
                                    painter = painterResource(swatch.icon),
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp),
                                    colorFilter = ColorFilter.tint(Color.White),
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}
