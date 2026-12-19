// BLOCK · ActionCard
// A panel that leads somewhere: accent icon tile, title, subtitle and a
// chevron. For example, "Create manga" on the Create tab.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

/** `icon` is a drawable. Disabled when `onPressed` is null. */
@Composable
fun ActionCard(icon: Int, title: String, onPressed: (() -> Unit)?, modifier: Modifier = Modifier, subtitle: String? = null) {
    val s = LocalStyle.current
    val shape = RoundedCornerShape(s.rLarge)
    Pressable(onPressed, modifier.fillMaxWidth(), label = if (subtitle == null) title else "$title. $subtitle") {
        Row(
            Modifier.background(s.surface, shape).border(1.dp, s.line, shape).padding(s.s4),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(Modifier.size(48.dp).background(s.accent, RoundedCornerShape(s.rSmall + 4.dp)), Alignment.Center) {
                Image(painterResource(icon), null, Modifier.size(22.dp), colorFilter = ColorFilter.tint(s.onAccent))
            }
            Column(Modifier.weight(1f).padding(start = s.s3 + 2.dp, end = s.s2)) {
                BasicText(title, style = s.bodyStrong.copy(fontSize = 17.sp))
                if (subtitle != null) BasicText(subtitle, style = s.caption)
            }
            Image(painterResource(R.drawable.ic_chevron_right), null, Modifier.size(20.dp), colorFilter = ColorFilter.tint(s.muted))
        }
    }
}
