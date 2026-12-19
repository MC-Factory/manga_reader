// BLOCK · FieldRow
// A panel with a label on the left and a text field on the right,
// for example "Name   Title of the manga".

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle

/** `numeric` shows the number keyboard. */
@Composable
fun FieldRow(
    label: String,
    value: String,
    onChanged: (String) -> Unit,
    modifier: Modifier = Modifier,
    placeholder: String = "",
    numeric: Boolean = false,
) {
    val s = LocalStyle.current
    val shape = RoundedCornerShape(s.rLarge)
    Row(
        modifier
            .fillMaxWidth()
            .background(s.surface, shape)
            .border(1.dp, s.line, shape)
            .heightIn(min = 56.dp)
            .padding(horizontal = s.s4),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        BasicText(label, Modifier.clearAndSetSemantics {}, style = s.body)
        BasicTextField(
            value = value,
            onValueChange = onChanged,
            modifier = Modifier.weight(1f).padding(start = s.s3).semantics { contentDescription = label },
            textStyle = s.body.copy(textAlign = TextAlign.End),
            keyboardOptions = KeyboardOptions(
                capitalization = KeyboardCapitalization.Sentences,
                keyboardType = if (numeric) KeyboardType.Number else KeyboardType.Text,
                imeAction = ImeAction.Done,
            ),
            singleLine = true,
            cursorBrush = SolidColor(s.accent),
            decorationBox = { field ->
                // As tall as the row, so a touch anywhere in it opens the keyboard.
                Box(Modifier.heightIn(min = 56.dp), Alignment.CenterEnd) {
                    if (value.isEmpty()) {
                        BasicText(
                            placeholder,
                            Modifier.fillMaxWidth(),
                            style = s.body.copy(color = s.muted, textAlign = TextAlign.End),
                            overflow = TextOverflow.Ellipsis,
                            maxLines = 1,
                        )
                    }
                    field()
                }
            },
        )
    }
}
