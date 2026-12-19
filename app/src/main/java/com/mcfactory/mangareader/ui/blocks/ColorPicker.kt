// BLOCK · ColorPicker
// Free color picker: saturation/brightness square, hue bar and hex field.

package com.mcfactory.mangareader.ui.blocks

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.drag
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.toArgb
import androidx.compose.ui.input.pointer.PointerInputChange
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.semantics.ProgressBarRangeInfo
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.progressBarRangeInfo
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.setProgress
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.input.KeyboardCapitalization
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.mcfactory.mangareader.ui.base.LocalStyle
import kotlin.math.roundToInt

/** `height` is that of the saturation/brightness square. */
@Composable
fun ColorPicker(color: Color, onChanged: (Color) -> Unit, modifier: Modifier = Modifier, height: Dp = 160.dp) {
    val s = LocalStyle.current
    var hsv by remember { mutableStateOf(Hsv.of(color)) }
    var hex by remember { mutableStateOf(toHex(color)) }

    LaunchedEffect(color) {
        // Keep the hue while the color is our own: gray and black have none.
        if (toHex(color) != toHex(hsv.color)) {
            hsv = Hsv.of(color)
            hex = toHex(color)
        }
    }

    fun pick(value: Hsv) {
        hsv = value
        hex = toHex(value.color)
        onChanged(value.color)
    }

    fun type(text: String) {
        hex = text.filter { it == '#' || it in '0'..'9' || it in 'a'..'f' || it in 'A'..'F' }.take(7)
        val digits = hex.replace("#", "")
        if (digits.length != 6) return
        val typed = Color(0xFF000000 or digits.toLong(16))
        hsv = Hsv.of(typed)
        onChanged(typed)
    }

    Column(modifier) {
        Canvas(
            Modifier
                .fillMaxWidth()
                .height(height)
                .semantics {
                    contentDescription = "Saturation and brightness"
                    stateDescription = "${(hsv.saturation * 100).roundToInt()}%, ${(hsv.value * 100).roundToInt()}%"
                }
                .onTouch { x, y -> pick(hsv.copy(saturation = x, value = 1 - y)) },
        ) {
            val corner = CornerRadius(s.rSmall.toPx())
            drawRoundRect(Brush.horizontalGradient(listOf(Color.White, Color.hsv(hsv.hue, 1f, 1f))), cornerRadius = corner)
            drawRoundRect(Brush.verticalGradient(listOf(Color.Black.copy(alpha = 0f), Color.Black)), cornerRadius = corner)
            thumb(Offset(hsv.saturation * size.width, (1 - hsv.value) * size.height), hsv.color)
        }
        Spacer(Modifier.height(s.s1))
        Canvas(
            Modifier
                .fillMaxWidth()
                .height(s.tap)
                .semantics {
                    contentDescription = "Hue"
                    stateDescription = "${hsv.hue.roundToInt()}°"
                    progressBarRangeInfo = ProgressBarRangeInfo(hsv.hue, 0f..360f, steps = 35)
                    setProgress { hue ->
                        pick(hsv.copy(hue = hue.coerceIn(0f, 360f)))
                        true
                    }
                }
                .onTouch { x, _ -> pick(hsv.copy(hue = x * 360)) },
        ) {
            val bar = 16.dp.toPx()
            drawRoundRect(
                brush = Brush.horizontalGradient((0..360 step 60).map { Color.hsv(it.toFloat(), 1f, 1f) }),
                topLeft = Offset(0f, (size.height - bar) / 2),
                size = Size(size.width, bar),
                cornerRadius = CornerRadius(bar / 2),
            )
            thumb(Offset(hsv.hue / 360 * size.width, size.height / 2), Color.hsv(hsv.hue, 1f, 1f))
        }
        Row(Modifier.fillMaxWidth().height(s.tap), verticalAlignment = Alignment.CenterVertically) {
            BasicText("Hex", Modifier.weight(1f), style = s.body)
            BasicTextField(
                value = hex,
                onValueChange = ::type,
                modifier = Modifier.width(120.dp).semantics { contentDescription = "Hex color" },
                textStyle = s.body.copy(textAlign = TextAlign.End),
                keyboardOptions = KeyboardOptions(
                    capitalization = KeyboardCapitalization.Characters,
                    autoCorrectEnabled = false,
                    keyboardType = KeyboardType.Ascii,
                ),
                singleLine = true,
                cursorBrush = SolidColor(s.fg),
            )
        }
    }
}

/** `hue` from 0 to 360, the others from 0 to 1. */
private data class Hsv(val hue: Float, val saturation: Float, val value: Float) {
    val color: Color get() = Color.hsv(hue, saturation, value)

    companion object {
        fun of(color: Color): Hsv {
            val (r, g, b) = color
            val max = maxOf(r, g, b)
            val range = max - minOf(r, g, b)
            val hue = when {
                range == 0f -> 0f
                max == r -> 60 * ((g - b) / range)
                max == g -> 60 * ((b - r) / range + 2)
                else -> 60 * ((r - g) / range + 4)
            }
            return Hsv(if (hue < 0) hue + 360 else hue, if (max == 0f) 0f else range / max, max)
        }
    }
}

private fun toHex(color: Color) = "#%06X".format(color.toArgb() and 0xFFFFFF)

/**
 * Reports the touched position as fractions (0 to 1) of its size. It claims
 * the gesture at once so a list around it does not scroll while dragging.
 */
@Composable
private fun Modifier.onTouch(report: (x: Float, y: Float) -> Unit): Modifier {
    val current by rememberUpdatedState(report)
    return pointerInput(Unit) {
        fun send(change: PointerInputChange) {
            change.consume()
            current(
                (change.position.x / size.width).coerceIn(0f, 1f),
                (change.position.y / size.height).coerceIn(0f, 1f),
            )
        }
        awaitEachGesture {
            val down = awaitFirstDown()
            send(down)
            drag(down.id, ::send)
        }
    }
}

/** Draggable circle, kept whole inside the canvas. */
private fun DrawScope.thumb(center: Offset, color: Color) {
    val radius = 12.dp.toPx()
    val inside = Offset(
        center.x.coerceIn(radius, size.width - radius),
        center.y.coerceIn(radius, size.height - radius),
    )
    drawCircle(Color(0xFF111113), radius, inside)
    drawCircle(Color.White, 11.dp.toPx(), inside)
    drawCircle(color, 8.dp.toPx(), inside)
}
