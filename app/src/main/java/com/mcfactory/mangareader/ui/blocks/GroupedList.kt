// BLOCK · GroupedList
// List grouped in a panel (settings / chapters style).

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.ui.base.LocalStyle
import com.mcfactory.mangareader.ui.base.Pressable

/**
 * `value` is the text on the right and `trailing` anything else there (icon,
 * action); `leading` goes on the left. `dimmed` puts the title in gray. A row
 * with `onPressed` shows a chevron.
 */
class GroupRow(
    val title: String,
    val value: String? = null,
    val subtitle: String? = null,
    val leading: (@Composable () -> Unit)? = null,
    val trailing: (@Composable () -> Unit)? = null,
    val dimmed: Boolean = false,
    val onPressed: (() -> Unit)? = null,
)

@Composable
fun GroupedList(rows: List<GroupRow>, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    val shape = RoundedCornerShape(s.rLarge)
    Column(modifier.fillMaxWidth().background(s.surface, shape).border(1.dp, s.line, shape)) {
        rows.forEachIndexed { i, row ->
            if (i > 0) Box(Modifier.padding(horizontal = s.s4).fillMaxWidth().height(0.5.dp).background(s.track))
            if (row.onPressed != null) {
                Pressable(row.onPressed, Modifier.fillMaxWidth()) { RowContent(row) }
            } else {
                RowContent(row, Modifier.semantics(mergeDescendants = true) {})
            }
        }
    }
}

@Composable
private fun RowContent(row: GroupRow, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    Row(
        modifier.fillMaxWidth().heightIn(min = 56.dp).padding(horizontal = s.s4, vertical = s.s2),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (row.leading != null) Box(Modifier.padding(end = s.s3)) { row.leading() }
        Column(Modifier.weight(1f)) {
            BasicText(row.title, style = if (row.dimmed) s.bodyStrong.copy(color = s.muted) else s.bodyStrong)
            if (row.subtitle != null) BasicText(row.subtitle, style = s.caption)
        }
        if (row.value != null) BasicText(row.value, Modifier.padding(start = s.s2), style = s.caption)
        if (row.trailing != null) Box(Modifier.padding(start = s.s2)) { row.trailing() }
        if (row.onPressed != null) {
            Image(
                painterResource(R.drawable.ic_chevron_right),
                contentDescription = null,
                modifier = Modifier.padding(start = s.s2).size(20.dp),
                colorFilter = ColorFilter.tint(s.muted),
            )
        }
    }
}
