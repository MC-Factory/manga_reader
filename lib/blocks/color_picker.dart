// BLOCK · ColorPicker
// Free color picker: saturation/brightness square, hue bar and hex field.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../base/style.dart';

class ColorPicker extends StatefulWidget {
  const ColorPicker({super.key, required this.color, required this.onChanged, this.height = 160});

  final Color color;
  final ValueChanged<Color> onChanged;

  /// Height of the saturation/brightness square.
  final double height;

  @override
  State<ColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<ColorPicker> {
  late HSVColor _hsv = HSVColor.fromColor(widget.color);
  late final _hex = TextEditingController(text: _toHex(widget.color));

  @override
  void didUpdateWidget(ColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the hue while the color is our own: gray and black have none.
    if (_toHex(widget.color) == _toHex(_hsv.toColor())) return;
    _hsv = HSVColor.fromColor(widget.color);
    _hex.text = _toHex(widget.color);
  }

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _pick(HSVColor v) {
    setState(() => _hsv = v);
    _hex.text = _toHex(v.toColor());
    widget.onChanged(v.toColor());
  }

  void _type(String text) {
    final digits = text.replaceAll('#', '');
    if (digits.length != 6) return;
    final color = Color(0xFF000000 | int.parse(digits, radix: 16));
    setState(() => _hsv = HSVColor.fromColor(color));
    widget.onChanged(color);
  }

  static String _toHex(Color c) =>
      '#${[c.r, c.g, c.b].map((v) => (v * 255).round().toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

  static String _degrees(double hue) => '${hue.round()}°';

  @override
  Widget build(BuildContext context) {
    final s = Style.of(context);
    final up = (_hsv.hue + 10).clamp(0.0, 360.0);
    final down = (_hsv.hue - 10).clamp(0.0, 360.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Saturation and brightness',
          value: '${(_hsv.saturation * 100).round()}%, ${(_hsv.value * 100).round()}%',
          child: _DragArea(
            height: widget.height,
            painter: _SquarePainter(_hsv, s.rSmall),
            onDrag: (p) => _pick(_hsv.withSaturation(p.dx).withValue(1 - p.dy)),
          ),
        ),
        SizedBox(height: s.s1),
        Semantics(
          slider: true,
          label: 'Hue',
          value: _degrees(_hsv.hue),
          increasedValue: _degrees(up),
          decreasedValue: _degrees(down),
          onIncrease: () => _pick(_hsv.withHue(up)),
          onDecrease: () => _pick(_hsv.withHue(down)),
          child: _DragArea(
            height: s.tap,
            painter: _HuePainter(_hsv.hue),
            onDrag: (p) => _pick(_hsv.withHue(p.dx * 360)),
          ),
        ),
        SizedBox(
          height: s.tap,
          child: Row(
            children: [
              Expanded(child: Text('Hex', style: s.body)),
              SizedBox(
                width: 120,
                child: Semantics(
                  label: 'Hex color',
                  child: TextField(
                    controller: _hex,
                    onChanged: _type,
                    textAlign: TextAlign.end,
                    cursorColor: s.fg,
                    style: s.body,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
                      LengthLimitingTextInputFormatter(7),
                    ],
                    decoration: const InputDecoration(isCollapsed: true, border: InputBorder.none),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Reports the touched position as fractions (0 to 1) of its size. It claims
/// the gesture at once so a list around it does not scroll while dragging.
class _DragArea extends StatelessWidget {
  const _DragArea({required this.height, required this.painter, required this.onDrag});

  final double height;
  final CustomPainter painter;
  final ValueChanged<Offset> onDrag;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        void report(PointerEvent e) => onDrag(Offset(
              (e.localPosition.dx / box.maxWidth).clamp(0.0, 1.0),
              (e.localPosition.dy / height).clamp(0.0, 1.0),
            ));
        return RawGestureDetector(
          gestures: {
            EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(EagerGestureRecognizer.new, (_) {}),
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: report,
            onPointerMove: report,
            child: CustomPaint(size: Size(box.maxWidth, height), painter: painter),
          ),
        );
      },
    );
  }
}

void _paintThumb(Canvas canvas, Offset center, Color color) {
  canvas.drawCircle(center, 12, Paint()..color = const Color(0xFF111113));
  canvas.drawCircle(center, 11, Paint()..color = const Color(0xFFFFFFFF));
  canvas.drawCircle(center, 8, Paint()..color = color);
}

Offset _keepInside(Offset p, Size size) =>
    Offset(p.dx.clamp(12.0, size.width - 12), p.dy.clamp(12.0, size.height - 12));

class _SquarePainter extends CustomPainter {
  const _SquarePainter(this.hsv, this.radius);

  final HSVColor hsv;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final hue = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor();
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas.drawRect(rect, Paint()..shader = LinearGradient(colors: [const Color(0xFFFFFFFF), hue]).createShader(rect));
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xFF000000)],
        ).createShader(rect),
    );
    canvas.restore();
    _paintThumb(canvas, _keepInside(Offset(hsv.saturation * size.width, (1 - hsv.value) * size.height), size), hsv.toColor());
  }

  @override
  bool shouldRepaint(_SquarePainter old) => old.hsv != hsv || old.radius != radius;
}

class _HuePainter extends CustomPainter {
  const _HuePainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, size.height / 2 - 8, size.width, 16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()
        ..shader = LinearGradient(
          colors: [for (var h = 0; h <= 360; h += 60) HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor()],
        ).createShader(rect),
    );
    _paintThumb(canvas, _keepInside(Offset(hue / 360 * size.width, size.height / 2), size), HSVColor.fromAHSV(1, hue, 1, 1).toColor());
  }

  @override
  bool shouldRepaint(_HuePainter old) => old.hue != hue;
}
