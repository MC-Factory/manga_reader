// BLOCK · GroupedList
// List grouped in a panel (settings / chapters style).

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle

/** `value` is the text on the right. */
class GroupRow(val title: String, val value: String? = null)

@Composable
fun GroupedList(rows: List<GroupRow>, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    val shape = RoundedCornerShape(s.rLarge)
    Column(modifier.fillMaxWidth().background(s.surface, shape).border(1.dp, s.line, shape).padding(horizontal = s.s4)) {
        rows.forEachIndexed { i, row ->
            if (i > 0) Box(Modifier.fillMaxWidth().height(0.5.dp).background(s.track))
            Row(
                Modifier
                    .fillMaxWidth()
                    .heightIn(min = 56.dp)
                    .padding(vertical = s.s2)
                    .semantics(mergeDescendants = true) {},
                verticalAlignment = Alignment.CenterVertically,
            ) {
                BasicText(row.title, Modifier.weight(1f), style = s.bodyStrong)
                if (row.value != null) BasicText(row.value, Modifier.padding(start = s.s2), style = s.caption)
            }
        }
    }
}
