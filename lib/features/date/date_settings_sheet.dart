import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/features/date/date_settings.dart';

/// Bottom sheet for selecting date presets or entering custom `intl`
/// [DateFormat] patterns with a live preview.
final class const DateSettingsSheet({
  super.key,
  required final DateSettings initialSettings,
  required final DateTime previewDate,
  required final ValueChanged<DateSettings> onChanged,
}) extends StatefulWidget {
  @override
  State<DateSettingsSheet> createState() => _DateSettingsSheetState();
}

class _DateSettingsSheetState extends State<DateSettingsSheet> {
  static const _commonTokens = <(String token, String description)>[
    ('EEEE', 'Full weekday'),
    ('EEE', 'Short weekday'),
    ('MMMM', 'Full month'),
    ('MMM', 'Short month'),
    ('MM', '2-digit month'),
    ('d', 'Day of month'),
    ('dd', '2-digit day'),
    ('y', 'Year'),
    ('yy', '2-digit year'),
    ('QQQ', 'Quarter'),
    ('D', 'Day of year'),
  ];

  late DateSettings _settings;
  late final TextEditingController _primaryController;
  late final TextEditingController _secondaryController;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
    _primaryController = TextEditingController(text: _settings.primaryPattern);
    _secondaryController = TextEditingController(
      text: _settings.secondaryPattern ?? '',
    );
  }

  @override
  void dispose() {
    _primaryController.dispose();
    _secondaryController.dispose();
    super.dispose();
  }

  void _apply(DateSettings next, {bool syncControllers = false}) {
    if (syncControllers) {
      _primaryController.text = next.primaryPattern;
      _secondaryController.text = next.secondaryPattern ?? '';
    }
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  Future<void> _copyDocsUrl() async {
    await Clipboard.setData(
      const ClipboardData(text: DateSettings.intlDocsUrl),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied intl DateFormat docs link')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final previewPrimary = _settings.formatPrimary(widget.previewDate);
    final previewSecondary = _settings.formatSecondary(widget.previewDate);
    final hasSecondary =
        _settings.secondaryPattern != null &&
        _settings.secondaryPattern!.trim().isNotEmpty;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          spacing: 12,
          children: [
            Text('Date Settings', style: textTheme.titleLarge),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: .min,
                children: [
                  if (previewSecondary != null)
                    Text(previewSecondary, style: textTheme.labelLarge),
                  Text(
                    previewPrimary ?? 'Invalid format',
                    style: previewPrimary != null
                        ? textTheme.headlineMedium
                        : textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                  ),
                ],
              ),
            ),
            Text('Presets', style: textTheme.labelLarge),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in DateSettings.presets)
                  ChoiceChip(
                    label: Text(preset.label),
                    selected: _settings == preset.settings,
                    onSelected: (_) => _apply(
                      preset.settings,
                      syncControllers: true,
                    ),
                  ),
              ],
            ),
            TextField(
              controller: _primaryController,
              decoration: InputDecoration(
                labelText: 'Primary format',
                hintText: 'e.g. d, EEEE, MMMM d',
                border: const OutlineInputBorder(),
                errorText: previewPrimary == null ? 'Invalid pattern' : null,
              ),
              onChanged: (value) => _apply(
                _settings.copyWith(primaryPattern: value),
              ),
            ),
            TextField(
              controller: _secondaryController,
              decoration: InputDecoration(
                labelText: 'Secondary format (optional)',
                hintText: 'e.g. MMMM, EEE, y',
                border: const OutlineInputBorder(),
                errorText: hasSecondary && previewSecondary == null
                    ? 'Invalid pattern'
                    : null,
              ),
              onChanged: (value) => _apply(
                _settings.copyWith(
                  secondaryPattern: () => value.trim().isEmpty ? null : value,
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: .zero,
              title: const Text('Uppercase secondary line'),
              value: _settings.uppercaseSecondary,
              onChanged: hasSecondary
                  ? (value) => _apply(
                      _settings.copyWith(uppercaseSecondary: value),
                    )
                  : null,
            ),
            ExpansionTile(
              tilePadding: .zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              title: const Text('Format pattern reference'),
              children: [
                for (final (token, description) in _commonTokens)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 64,
                          child: Text(
                            token,
                            style: textTheme.labelLarge?.copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '$description '
                            '(${DateSettings.tryFormat(token, widget.previewDate) ?? ''})',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            ListTile(
              contentPadding: .zero,
              leading: const Icon(Icons.menu_book_rounded),
              title: const Text('intl DateFormat documentation'),
              subtitle: const Text(
                DateSettings.intlDocsUrl,
                maxLines: 1,
                overflow: .ellipsis,
              ),
              trailing: const Icon(Icons.copy_rounded),
              onTap: _copyDocsUrl,
            ),
          ],
        ),
      ),
    );
  }
}
