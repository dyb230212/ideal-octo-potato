import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/app_settings_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = AppSettingsService.instance;
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settings)),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              _SectionHeader(l10n.general),
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(l10n.themeMode),
                trailing: DropdownButton<AppThemeMode>(
                  value: settings.themeMode,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                        value: AppThemeMode.light, child: Text(l10n.lightMode)),
                    DropdownMenuItem(
                        value: AppThemeMode.dark, child: Text(l10n.darkMode)),
                    DropdownMenuItem(
                        value: AppThemeMode.system, child: Text(l10n.systemMode)),
                  ],
                  onChanged: (v) {
                    if (v != null) settings.setThemeMode(v);
                  },
                ),
              ),
              ListTile(
                leading: const Icon(Icons.language_outlined),
                title: Text(l10n.language),
                trailing: DropdownButton<String>(
                  value: settings.locale,
                  underline: const SizedBox.shrink(),
                  items: const [
                    DropdownMenuItem(value: 'zh', child: Text('中文')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                  ],
                  onChanged: (v) {
                    if (v != null) settings.setLocale(v);
                  },
                ),
              ),
              const Divider(),
              _SectionHeader(l10n.readingSettings),
              _SliderTile(
                icon: Icons.format_size,
                title: l10n.fontSize,
                value: settings.readerSettings.fontSize,
                min: 12,
                max: 32,
                divisions: 20,
                display: '${settings.readerSettings.fontSize.round()}',
                onChanged: (v) => settings.updateReaderSettings(
                    settings.readerSettings.copyWith(fontSize: v)),
              ),
              _SliderTile(
                icon: Icons.format_line_spacing,
                title: l10n.lineHeight,
                value: settings.readerSettings.lineHeight,
                min: 1.0,
                max: 2.5,
                divisions: 15,
                display:
                    settings.readerSettings.lineHeight.toStringAsFixed(1),
                onChanged: (v) => settings.updateReaderSettings(
                    settings.readerSettings.copyWith(lineHeight: v)),
              ),
              _SliderTile(
                icon: Icons.space_bar,
                title: l10n.paragraphSpacing,
                value: settings.readerSettings.paragraphSpacing,
                min: 0,
                max: 48,
                divisions: 24,
                display:
                    '${settings.readerSettings.paragraphSpacing.round()}',
                onChanged: (v) => settings.updateReaderSettings(
                    settings.readerSettings.copyWith(paragraphSpacing: v)),
              ),
              _SliderTile(
                icon: Icons.space_bar,
                title: l10n.letterSpacing,
                value: settings.readerSettings.letterSpacing,
                min: 0,
                max: 3,
                divisions: 30,
                display:
                    settings.readerSettings.letterSpacing.toStringAsFixed(1),
                onChanged: (v) => settings.updateReaderSettings(
                    settings.readerSettings.copyWith(letterSpacing: v)),
              ),
              _SliderTile(
                icon: Icons.margin,
                title: l10n.pageMargin,
                value: settings.readerSettings.marginH,
                min: 0,
                max: 80,
                divisions: 40,
                display: '${settings.readerSettings.marginH.round()}',
                onChanged: (v) => settings.updateReaderSettings(
                    settings.readerSettings.copyWith(marginH: v)),
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(l10n.background),
                trailing: _BgColorRow(
                  selected: settings.readerSettings.backgroundColor,
                  onSelected: (color) => settings.updateReaderSettings(
                      settings.readerSettings.copyWith(backgroundColor: color)),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(l10n.customColor),
                trailing: IconButton(
                  icon: const Icon(Icons.colorize),
                  onPressed: () => _pickCustomColor(context),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.font_download_outlined),
                title: Text(l10n.fontFamily),
                trailing: DropdownButton<String>(
                  value: settings.readerSettings.fontFamily,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                        value: 'system', child: Text(l10n.systemFont)),
                    const DropdownMenuItem(
                        value: 'serif', child: Text('Serif')),
                    const DropdownMenuItem(
                        value: 'monospace', child: Text('Monospace')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      settings.updateReaderSettings(settings.readerSettings
                          .copyWith(fontFamily: v));
                    }
                  },
                ),
              ),
              const Divider(),
              _SectionHeader(l10n.pageTurnMode),
              ListTile(
                leading: const Icon(Icons.auto_stories_outlined),
                title: Text(l10n.pageTurnMode),
                trailing: SegmentedButton<PageTurnMode>(
                  segments: [
                    ButtonSegment(
                        value: PageTurnMode.page, label: Text(l10n.pageMode)),
                    ButtonSegment(
                        value: PageTurnMode.scroll,
                        label: Text(l10n.scrollMode)),
                  ],
                  selected: {settings.turnMode},
                  onSelectionChanged: (s) => settings.setTurnMode(s.first),
                ),
              ),
              const Divider(),
              _SectionHeader(l10n.about),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('YueDu v1.0.0'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  l10n.aboutText,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickCustomColor(BuildContext context) async {
    final settings = AppSettingsService.instance;
    final color = await showDialog<Color>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context)!.customColor),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: _CustomColorPicker(
              initial: Color(settings.readerSettings.backgroundColor),
              onPick: (c) => Navigator.pop(context, c),
            ),
          ),
        ],
      ),
    );
    if (color != null) {
      await settings.updateReaderSettings(
          settings.readerSettings.copyWith(backgroundColor: color.toARGB32()));
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: scheme.primary,
        ),
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final String display;
  final ValueChanged<double> onChanged;

  const _SliderTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.display,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
      trailing: Text(display,
          style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class _BgColorRow extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;

  const _BgColorRow({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: ReaderSettings.presetColors.entries.map((entry) {
          final active = selected == entry.key;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: () => onSelected(entry.key),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: Color(entry.key),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade400,
                    width: active ? 3 : 1,
                  ),
                ),
                child: active
                    ? Icon(Icons.check,
                        size: 14,
                        color: entry.key == 0xFF111111
                            ? Colors.white
                            : Colors.black54)
                    : null,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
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
