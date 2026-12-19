// BLOCK · FloatingTabBar
// Floating icon-only bottom bar. The active tab is filled with the accent color.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.animation.animateColorAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

/** `icon` is a drawable. The label is not displayed; screen readers read it. */
class TabItem(val icon: Int, val label: String)

@Composable
fun FloatingTabBar(items: List<TabItem>, index: Int, onChanged: (Int) -> Unit, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    Row(
        modifier = modifier
            .height(64.dp)
            .background(s.surface, CircleShape)
            .border(1.dp, s.line, CircleShape)
            .padding(horizontal = 6.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        items.forEachIndexed { i, item ->
            val active = i == index
            val fill by animateColorAsState(if (active) s.accent else s.accent.copy(alpha = 0f), tween(200), label = "fill")
            Pressable(onPressed = { onChanged(i) }, label = item.label, selected = active) {
                Box(
                    Modifier.padding(horizontal = 2.dp).size(64.dp, 48.dp).background(fill, CircleShape),
                    contentAlignment = Alignment.Center,
                ) {
                    Image(
                        painter = painterResource(item.icon),
                        contentDescription = null,
                        modifier = Modifier.size(22.dp),
                        colorFilter = ColorFilter.tint(if (active) s.onAccent else s.fg),
                    )
                }
            }
        }
    }
}
