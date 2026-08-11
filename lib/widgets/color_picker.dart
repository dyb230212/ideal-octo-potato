import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// 可复用的自定义阅读背景取色对话框。
Future<Color?> showCustomColorPicker(
  BuildContext context, {
  required Color initial,
}) {
  return showDialog<Color>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(AppLocalizations.of(context)!.customColor),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: _CustomColorPicker(
            initial: initial,
            onPick: (c) => Navigator.pop(context, c),
          ),
        ),
      ],
    ),
  );
}

class _CustomColorPicker extends StatefulWidget {
  final Color initial;
  final ValueChanged<Color> onPick;

  const _CustomColorPicker({required this.initial, required this.onPick});

  @override
  State<_CustomColorPicker> createState() => _CustomColorPickerState();
}

class _CustomColorPickerState extends State<_CustomColorPicker> {
  late Color _color = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHueSlider(),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildSlider(
                  label: 'R', value: _color.r.toDouble(), min: 0, max: 255,
                  onChanged: (v) => setState(() {
                        _color = _color.withRed(v.round());
                      })),
            ),
            Expanded(
              child: _buildSlider(
                  label: 'G', value: _color.g.toDouble(), min: 0, max: 255,
                  onChanged: (v) => setState(() {
                        _color = _color.withGreen(v.round());
                      })),
            ),
            Expanded(
              child: _buildSlider(
                  label: 'B', value: _color.b.toDouble(), min: 0, max: 255,
                  onChanged: (v) => setState(() {
                        _color = _color.withBlue(v.round());
                      })),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 48,
              height: 32,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.grey.shade400),
              ),
            ),
            TextButton(
              onPressed: () => widget.onPick(_color),
              child: Text(AppLocalizations.of(context)!.ok),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHueSlider() {
    final hue = HSVColor.fromColor(_color).hue;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Slider(
          value: hue,
          min: 0,
          max: 360,
          onChanged: (h) => setState(() {
            _color = HSVColor.fromAHSV(_color.a, h, 0.7, 0.9).toColor();
          }),
        ),
        Container(
          height: 12,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFF0000),
                Color(0xFFFFFF00),
                Color(0xFF00FF00),
                Color(0xFF00FFFF),
                Color(0xFF0000FF),
                Color(0xFFFF00FF),
                Color(0xFFFF0000),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        Expanded(
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }
}
