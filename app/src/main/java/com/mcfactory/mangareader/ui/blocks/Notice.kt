// BLOCK · Notice
// Short notice in the accent color (for example, "Changes saved").

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.semantics.LiveRegionMode
import androidx.compose.ui.semantics.liveRegion
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle

@Composable
fun Notice(text: String, modifier: Modifier = Modifier) {
    val s = LocalStyle.current
    BasicText(
        text,
        modifier
            .fillMaxWidth()
            .background(s.accent, RoundedCornerShape(s.rMedium - 2.dp))
            .padding(horizontal = s.s4, vertical = s.s3)
            .semantics { liveRegion = LiveRegionMode.Polite },
        style = s.label.copy(color = s.onAccent),
    )
}
