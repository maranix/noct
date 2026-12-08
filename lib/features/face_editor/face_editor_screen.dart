import 'package:circuitry_flutter/circuitry_flutter.dart';
import 'package:flutter_layout_grid/flutter_layout_grid.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noct/core/di/di.dart';
import 'package:noct/core/theme/noct_theme.dart';
import 'package:noct/features/clock/clock_controller.dart';
import 'package:noct/features/display/display_controller.dart';
import 'package:noct/features/display/display_surface.dart';
import 'package:noct/features/display/nightstand_grid.dart';
import 'package:noct/features/face_editor/face_editor_controller.dart';

/// Route-scoped editor for creating and customizing a [NightstandFace].
final class const FaceEditorScreen({
  super.key,
  final NightstandFace? initialFace,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CircuitProvider(
      tag: CircuitScope.faceEditor,
      wires: [
        Wire<FaceEditorController>(
          () => FaceEditorController(initialFace: initialFace),
          onDispose: (editor) => editor.dispose(),
        ),
      ],
      builder: (context, state) => switch (state) {
        CircuitReady() => const _FaceEditorView(),
        CircuitBuilding() => const Scaffold(),
        CircuitFailure(:final error) => Scaffold(
          body: Center(child: Text('Failed to open editor: $error')),
        ),
      },
    );
  }
}

final class const _FaceEditorView() extends StatelessWidget {
  static Future<void> _renameFace(
    BuildContext context,
    FaceEditorController editor,
  ) async {
    final controller = TextEditingController(text: editor.face.name);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: NoctColors.surface,
        title: const Text('Face Name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Bedside Split'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      editor.setName(result);
    }
  }

  static Future<void> _editCell(
    BuildContext context,
    FaceEditorController editor,
    int col,
    int row,
  ) async {
    final spec = editor.activeSpec;
    final existing = editor.slotAt(col, row);
    final anchorCol = existing?.columnStart ?? col;
    final anchorRow = existing?.rowStart ?? row;

    var selectedType = existing?.widgetType ?? NightstandWidgetType.clockTime;
    var colSpan = existing?.columnSpan ?? 1;
    var rowSpan = existing?.rowSpan ?? 1;

    final maxCols = spec.columns - anchorCol;
    final maxRows = spec.rows - anchorRow;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: NoctColors.surface,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final minCols = selectedType.minCols;
          final minRows = selectedType.minRows;
          if (colSpan < minCols) colSpan = minCols;
          if (rowSpan < minRows) rowSpan = minRows;
          if (colSpan > maxCols) colSpan = maxCols;
          if (rowSpan > maxRows) rowSpan = maxRows;

          final canFit = minCols <= maxCols && minRows <= maxRows;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cell (${anchorCol + 1}, ${anchorRow + 1})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (existing != null)
                        TextButton(
                          onPressed: () {
                            editor.removeSlotAt(col, row);
                            Navigator.of(sheetContext).pop();
                          },
                          child: const Text('Remove'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final type in NightstandWidgetType.values)
                        ChoiceChip(
                          label: Text(type.label),
                          selected: selectedType == type,
                          onSelected: (_) => setSheetState(() {
                            selectedType = type;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _SpanRow(
                    label: 'Column Span',
                    value: colSpan,
                    min: minCols,
                    max: maxCols,
                    onChanged: (v) => setSheetState(() => colSpan = v),
                  ),
                  const SizedBox(height: 8),
                  _SpanRow(
                    label: 'Row Span',
                    value: rowSpan,
                    min: minRows,
                    max: maxRows,
                    onChanged: (v) => setSheetState(() => rowSpan = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: canFit
                          ? () {
                              editor.placeWidget(
                                GridSlot(
                                  widgetType: selectedType,
                                  columnStart: anchorCol,
                                  columnSpan: colSpan,
                                  rowStart: anchorRow,
                                  rowSpan: rowSpan,
                                ),
                              );
                              Navigator.of(sheetContext).pop();
                            }
                          : null,
                      child: Text(
                        canFit
                            ? 'Place Widget'
                            : 'Requires ${minCols}x$minRows space',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CircuitBuilder<FaceEditorController>(
      circuitTag: CircuitScope.faceEditor,
      builder: (context, editor) => CircuitBuilder<DisplayController>(
        circuitTag: CircuitScope.root,
        builder: (context, display) => CircuitBuilder<ClockController>(
          circuitTag: CircuitScope.root,
          builder: (context, clock) => ListenableBuilder(
            listenable: Listenable.merge([editor, clock]),
            builder: (context, _) {
              final spec = editor.activeSpec;
              final isLandscape = editor.editingLandscape;

              return Scaffold(
                appBar: AppBar(
                  backgroundColor: NoctColors.background,
                  surfaceTintColor: Colors.transparent,
                  title: InkWell(
                    onTap: () => _renameFace(context, editor),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(editor.face.name)),
                        const SizedBox(width: 6),
                        const Icon(Icons.edit_outlined, size: 18),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () async {
                        await display.saveCustomFace(editor.face);
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
                body: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: true, label: Text('Landscape')),
                        ButtonSegment(value: false, label: Text('Portrait')),
                      ],
                      selected: {isLandscape},
                      onSelectionChanged: (s) =>
                          editor.setEditingLandscape(s.first),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 280),
                        child: AspectRatio(
                          aspectRatio: isLandscape ? 16 / 9 : 9 / 16,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: NoctColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: NoctColors.mutedText.withValues(
                                  alpha: 0.5,
                                ),
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Stack(
                                children: [
                                  DisplaySurface(
                                    face: editor.face,
                                    orientation: isLandscape
                                        ? .landscape
                                        : .portrait,
                                    clockState: clock.state,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isLandscape ? 48.0 : 24.0,
                                      vertical: isLandscape ? 32.0 : 24.0,
                                    ),
                                    child: LayoutGrid(
                                      columnSizes: [
                                        for (final f in spec.columnFractions)
                                          f.fr,
                                      ],
                                      rowSizes: [
                                        for (final f in spec.rowFractions) f.fr,
                                      ],
                                      columnGap: spec.columnGap,
                                      rowGap: spec.rowGap,
                                      children: [
                                        for (var r = 0; r < spec.rows; r++)
                                          for (var c = 0; c < spec.columns; c++)
                                            Material(
                                              color: Colors.transparent,
                                              child: InkWell(
                                                onTap: () => _editCell(
                                                  context,
                                                  editor,
                                                  c,
                                                  r,
                                                ),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: NoctColors.mutedText
                                                          .withValues(
                                                            alpha: 0.35,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ).withGridPlacement(
                                              columnStart: c,
                                              rowStart: r,
                                            ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Tap any grid cell to assign or resize a widget',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: NoctColors.secondaryText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    _EditorCard(
                      child: Column(
                        children: [
                          _SpanRow(
                            label: 'Columns',
                            value: spec.columns,
                            min: FaceEditorController.minTracks,
                            max: FaceEditorController.maxTracks,
                            onChanged: (v) => v > spec.columns
                                ? editor.addColumn()
                                : editor.removeColumn(),
                          ),
                          const SizedBox(height: 8),
                          _SpanRow(
                            label: 'Rows',
                            value: spec.rows,
                            min: FaceEditorController.minTracks,
                            max: FaceEditorController.maxTracks,
                            onChanged: (v) => v > spec.rows
                                ? editor.addRow()
                                : editor.removeRow(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _EditorCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Column Weights',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          for (var i = 0; i < spec.columns; i++)
                            _FractionSlider(
                              label: 'Col ${i + 1}',
                              value: spec.columnFractions[i],
                              onChanged: (v) => editor.setColumnFraction(i, v),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            'Row Weights',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          for (var i = 0; i < spec.rows; i++)
                            _FractionSlider(
                              label: 'Row ${i + 1}',
                              value: spec.rowFractions[i],
                              onChanged: (v) => editor.setRowFraction(i, v),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

final class const _EditorCard({required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: NoctColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}

final class const _SpanRow({
  required final String label,
  required final int value,
  required final int min,
  required final int max,
  required final ValueChanged<int> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Row(
          children: [
            IconButton(
              onPressed: value > min ? () => onChanged(value - 1) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$value'),
            IconButton(
              onPressed: value < max ? () => onChanged(value + 1) : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }
}

final class const _FractionSlider({
  required final String label,
  required final double value,
  required final ValueChanged<double> onChanged,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 52, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.clamp(10, 100),
            min: 10,
            max: 100,
            divisions: 18,
            label: '${value.round()}',
            onChanged: onChanged,
          ),
        ),
        SizedBox(
          width: 34,
          child: Text('${value.round()}', textAlign: TextAlign.end),
        ),
      ],
    );
  }
}
