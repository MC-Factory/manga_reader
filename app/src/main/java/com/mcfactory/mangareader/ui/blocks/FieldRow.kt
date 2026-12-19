// BLOCK · FieldRow
// A panel with a label on the left and a text field on the right,
// for example "Name   Title of the manga".

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsFocusedAsState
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
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle

/**
 * `numeric` shows the number keyboard and selects the number when touched, so
 * typing replaces it.
 */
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
    val touches = remember { MutableInteractionSource() }
    val focused by touches.collectIsFocusedAsState()
    // What is selected lives here; the text itself always comes from `value`.
    var field by remember { mutableStateOf(TextFieldValue(value)) }
    if (field.text != value) field = field.copy(text = value)
    LaunchedEffect(focused) {
        if (focused && numeric) {
            // After the touch has placed the cursor.
            withFrameNanos {}
            field = field.copy(selection = TextRange(0, field.text.length))
        }
    }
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
            value = field,
            onValueChange = {
                field = it
                if (it.text != value) onChanged(it.text)
            },
            interactionSource = touches,
            modifier = Modifier.weight(1f).padding(start = s.s3).semantics { contentDescription = label },
            textStyle = s.body.copy(textAlign = TextAlign.End),
            keyboardOptions = KeyboardOptions(
                capitalization = KeyboardCapitalization.Sentences,
                keyboardType = if (numeric) KeyboardType.Number else KeyboardType.Text,
                imeAction = ImeAction.Done,
            ),
            singleLine = true,
            cursorBrush = SolidColor(s.accent),
            decorationBox = { input ->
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
                    input()
                }
            },
        )
    }
}
