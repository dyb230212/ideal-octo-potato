import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/app_settings_service.dart';
import '../widgets/color_picker.dart';

class ReaderSettingsSheet extends StatelessWidget {
  const ReaderSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = AppSettingsService.instance;
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final rs = settings.readerSettings;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.readingSettings,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                _AdjustRow(
                  icon: Icons.format_size,
                  label: l10n.fontSize,
                  display: '${rs.fontSize.round()}',
                  child: Slider(
                    value: rs.fontSize,
                    min: 12,
                    max: 32,
                    divisions: 20,
                    onChanged: (v) => settings.updateReaderSettings(
                        rs.copyWith(fontSize: v)),
                  ),
                ),
                _AdjustRow(
                  icon: Icons.format_line_spacing,
                  label: l10n.lineHeight,
                  display: rs.lineHeight.toStringAsFixed(1),
                  child: Slider(
                    value: rs.lineHeight,
                    min: 1.0,
                    max: 2.5,
                    divisions: 15,
                    onChanged: (v) => settings.updateReaderSettings(
                        rs.copyWith(lineHeight: v)),
                  ),
                ),
                _AdjustRow(
                  icon: Icons.space_bar,
                  label: l10n.paragraphSpacing,
                  display: '${rs.paragraphSpacing.round()}',
                  child: Slider(
                    value: rs.paragraphSpacing,
                    min: 0,
                    max: 48,
                    divisions: 24,
                    onChanged: (v) => settings.updateReaderSettings(
                        rs.copyWith(paragraphSpacing: v)),
                  ),
                ),
                _AdjustRow(
                  icon: Icons.text_fields,
                  label: l10n.letterSpacing,
                  display: rs.letterSpacing.toStringAsFixed(1),
                  child: Slider(
                    value: rs.letterSpacing,
                    min: 0,
                    max: 3,
                    divisions: 30,
                    onChanged: (v) => settings.updateReaderSettings(
                        rs.copyWith(letterSpacing: v)),
                  ),
                ),
                _AdjustRow(
                  icon: Icons.margin,
                  label: l10n.pageMargin,
                  display: '${rs.marginH.round()}',
                  child: Slider(
                    value: rs.marginH,
                    min: 0,
                    max: 80,
                    divisions: 40,
                    onChanged: (v) => settings.updateReaderSettings(
                        rs.copyWith(marginH: v)),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(l10n.statusBar,
                      style: const TextStyle(fontSize: 13)),
                  subtitle: Text(l10n.statusBarHint,
                      style: Theme.of(context).textTheme.bodySmall),
                  value: rs.statusBarEnabled,
                  onChanged: (v) => settings.updateReaderSettings(
                      rs.copyWith(statusBarEnabled: v)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.palette_outlined, size: 20),
                    const SizedBox(width: 12),
                    Text(l10n.background),
                    const Spacer(),
                    ...ReaderSettings.presetColors.entries.map((entry) {
                      final active = rs.backgroundColor == entry.key;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: GestureDetector(
                          onTap: () => settings.updateReaderSettings(
                              rs.copyWith(backgroundColor: entry.key)),
                          child: Container(
                            width: 30,
                            height: 30,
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
                          ),
                        ),
                      );
                    }),
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Tooltip(
                        message: l10n.customColor,
                        child: IconButton(
                          icon: const Icon(Icons.colorize),
                          visualDensity: VisualDensity.compact,
                          onPressed: () async {
                            final color = await showCustomColorPicker(
                              context,
                              initial: Color(rs.backgroundColor),
                            );
                            if (color != null) {
                              settings.updateReaderSettings(
                                  rs.copyWith(backgroundColor: color.toARGB32()));
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.font_download_outlined, size: 20),
                    const SizedBox(width: 12),
                    Text(l10n.fontFamily),
                    const Spacer(),
                    DropdownButton<String>(
                      value: rs.fontFamily,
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
                          settings.updateReaderSettings(
                              rs.copyWith(fontFamily: v));
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AdjustRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String display;
  final Widget child;

  const _AdjustRow({
    required this.icon,
    required this.label,
    required this.display,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        SizedBox(width: 64, child: Text(label, style: const TextStyle(fontSize: 13))),
        Expanded(child: child),
        SizedBox(
          width: 28,
          child: Text(display,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
