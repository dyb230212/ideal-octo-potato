import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/app_settings_service.dart';
import '../widgets/color_picker.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  String _turnModeLabel(AppLocalizations l10n, PageTurnMode m) => switch (m) {
        PageTurnMode.curl => l10n.curlMode,
        PageTurnMode.cover => l10n.coverMode,
        PageTurnMode.slide => l10n.slideMode,
        PageTurnMode.vertical => l10n.verticalMode,
        PageTurnMode.scroll => l10n.scrollMode,
        PageTurnMode.none => l10n.noneMode,
      };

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
                trailing: DropdownButton<PageTurnMode>(
                  value: settings.turnMode,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final m in PageTurnMode.values)
                      DropdownMenuItem(
                        value: m,
                        child: Text(_turnModeLabel(l10n, m)),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) settings.setTurnMode(v);
                  },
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
    final color = await showCustomColorPicker(
      context,
      initial: Color(settings.readerSettings.backgroundColor),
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
