// BLOCK · SearchField
// Pill-shaped search field.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.ColorFilter
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.platform.LocalSoftwareKeyboardController
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.mcfactory.mangareader.R
import com.mcfactory.mangareader.ui.base.LocalStyle

/** `label` is what screen readers say. */
@Composable
fun SearchField(
    value: String,
    onChanged: (String) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = "Search",
    label: String = "Search",
) {
    val s = LocalStyle.current
    val keyboard = LocalSoftwareKeyboardController.current
    val style = s.body.copy(fontSize = 17.sp)
    Row(
        modifier.height(48.dp).background(s.surface, CircleShape).border(1.dp, s.line, CircleShape).padding(horizontal = s.s4),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Image(painterResource(R.drawable.ic_search), null, Modifier.size(20.dp), colorFilter = ColorFilter.tint(s.muted))
        BasicTextField(
            value = value,
            onValueChange = onChanged,
            modifier = Modifier.weight(1f).padding(start = s.s2).semantics { contentDescription = label },
            textStyle = style,
            keyboardOptions = KeyboardOptions(imeAction = ImeAction.Search),
            keyboardActions = KeyboardActions { keyboard?.hide() },
            singleLine = true,
            cursorBrush = SolidColor(s.accent),
            decorationBox = { field ->
                Box(Modifier.fillMaxHeight(), Alignment.CenterStart) {
                    if (value.isEmpty()) BasicText(placeholder, style = style.copy(color = s.muted), maxLines = 1)
                    field()
                }
            },
        )
    }
}
