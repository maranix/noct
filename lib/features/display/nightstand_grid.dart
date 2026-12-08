import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

/// Orientation mode for the NightStand display surface.
enum DisplayOrientation {
  auto,
  portrait,
  landscape,
}

/// Atomic widget types that can be placed into any cell or span on the grid.
enum NightstandWidgetType {
  clockTime(minCols: 1, minRows: 1, label: 'Time (HH:MM)'),
  clockPeriod(minCols: 1, minRows: 1, label: 'AM / PM'),
  clockDate(minCols: 1, minRows: 1, label: 'Date'),
  clockMonth(minCols: 1, minRows: 1, label: 'Month'),
  clockDay(minCols: 1, minRows: 1, label: 'Day'),
  clockWeekday(minCols: 1, minRows: 1, label: 'Weekday'),
  clockYear(minCols: 1, minRows: 1, label: 'Year'),
  divider(minCols: 1, minRows: 1, label: 'Divider');

  const NightstandWidgetType({
    required this.minCols,
    required this.minRows,
    required this.label,
  });

  final int minCols;
  final int minRows;
  final String label;
}

/// A single widget placement on the NightStand grid matrix.
@overrideEquality
final class const GridSlot({
  required final NightstandWidgetType widgetType,
  required final int columnStart,
  required final int columnSpan,
  required final int rowStart,
  required final int rowSpan,
}) {
  bool fits(int totalColumns, int totalRows) {
    return columnStart >= 0 &&
        rowStart >= 0 &&
        columnSpan >= widgetType.minCols &&
        rowSpan >= widgetType.minRows &&
        columnStart + columnSpan <= totalColumns &&
        rowStart + rowSpan <= totalRows;
  }

  Map<String, Object?> toJson() => {
        'widgetType': widgetType.name,
        'columnStart': columnStart,
        'columnSpan': columnSpan,
        'rowStart': rowStart,
        'rowSpan': rowSpan,
      };

  static GridSlot? fromJson(Map<String, Object?> json) {
    final typeName = json['widgetType'];
    final colStart = json['columnStart'];
    final colSpan = json['columnSpan'];
    final rowStart = json['rowStart'];
    final rowSpan = json['rowSpan'];

    if (typeName is! String ||
        colStart is! int ||
        colSpan is! int ||
        rowStart is! int ||
        rowSpan is! int) {
      return null;
    }

    final type = NightstandWidgetType.values.where((t) => t.name == typeName).firstOrNull;
    if (type == null) return null;

    return GridSlot(
      widgetType: type,
      columnStart: colStart,
      columnSpan: colSpan,
      rowStart: rowStart,
      rowSpan: rowSpan,
    );
  }

  @override
  int get hashCode => Object.hash(
        widgetType,
        columnStart,
        columnSpan,
        rowStart,
        rowSpan,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GridSlot &&
        other.widgetType == widgetType &&
        other.columnStart == columnStart &&
        other.columnSpan == columnSpan &&
        other.rowStart == rowStart &&
        other.rowSpan == rowSpan;
  }
}

/// Grid track proportions and placed widgets for a single orientation.
final class const GridLayoutSpec({
  required final List<double> columnFractions,
  required final List<double> rowFractions,
  required final List<GridSlot> slots,
  final double columnGap = 16,
  final double rowGap = 16,
}) {
  int get columns => columnFractions.length;
  int get rows => rowFractions.length;

  GridLayoutSpec copyWith({
    List<double>? columnFractions,
    List<double>? rowFractions,
    List<GridSlot>? slots,
    double? columnGap,
    double? rowGap,
  }) {
    return GridLayoutSpec(
      columnFractions: columnFractions ?? this.columnFractions,
      rowFractions: rowFractions ?? this.rowFractions,
      slots: slots ?? this.slots,
      columnGap: columnGap ?? this.columnGap,
      rowGap: rowGap ?? this.rowGap,
    );
  }

  Map<String, Object?> toJson() => {
        'columnFractions': columnFractions,
        'rowFractions': rowFractions,
        'columnGap': columnGap,
        'rowGap': rowGap,
        'slots': slots.map((s) => s.toJson()).toList(),
      };

  static GridLayoutSpec? fromJson(Map<String, Object?> json) {
    final rawCols = json['columnFractions'];
    final rawRows = json['rowFractions'];
    final rawSlots = json['slots'];
    if (rawCols is! List || rawRows is! List || rawSlots is! List) return null;

    final cols = rawCols.whereType<num>().map((n) => n.toDouble()).toList();
    final rows = rawRows.whereType<num>().map((n) => n.toDouble()).toList();
    if (cols.isEmpty || rows.isEmpty) return null;

    final slots = <GridSlot>[];
    for (final item in rawSlots) {
      if (item is Map<String, Object?>) {
        final slot = GridSlot.fromJson(item);
        if (slot != null && slot.fits(cols.length, rows.length)) {
          slots.add(slot);
        }
      }
    }

    return GridLayoutSpec(
      columnFractions: cols,
      rowFractions: rows,
      slots: slots,
      columnGap: (json['columnGap'] as num?)?.toDouble() ?? 16,
      rowGap: (json['rowGap'] as num?)?.toDouble() ?? 16,
    );
  }
}

/// A customizable NightStand face with landscape and portrait grid layouts.
final class const NightstandFace({
  required final String id,
  required final String name,
  required final GridLayoutSpec landscape,
  required final GridLayoutSpec portrait,
}) {
  static final List<NightstandFace> presets = [
    NightstandFace.classicBedside(),
    NightstandFace.splitDate(),
  ];

  NightstandFace copyWith({
    String? id,
    String? name,
    GridLayoutSpec? landscape,
    GridLayoutSpec? portrait,
  }) {
    return NightstandFace(
      id: id ?? this.id,
      name: name ?? this.name,
      landscape: landscape ?? this.landscape,
      portrait: portrait ?? this.portrait,
    );
  }
  /// Default minimal bedside clock face.
  factory NightstandFace.classicBedside() => const NightstandFace(
        id: 'classic_bedside',
        name: 'Classic Bedside',
        landscape: GridLayoutSpec(
          columnFractions: [1],
          rowFractions: [75, 25],
          slots: [
            GridSlot(
              widgetType: .clockTime,
              columnStart: 0,
              columnSpan: 1,
              rowStart: 0,
              rowSpan: 1,
            ),
            GridSlot(
              widgetType: .clockDate,
              columnStart: 0,
              columnSpan: 1,
              rowStart: 1,
              rowSpan: 1,
            ),
          ],
        ),
        portrait: GridLayoutSpec(
          columnFractions: [1],
          rowFractions: [65, 35],
          slots: [
            GridSlot(
              widgetType: .clockTime,
              columnStart: 0,
              columnSpan: 1,
              rowStart: 0,
              rowSpan: 1,
            ),
            GridSlot(
              widgetType: .clockDate,
              columnStart: 0,
              columnSpan: 1,
              rowStart: 1,
              rowSpan: 1,
            ),
          ],
        ),
      );

  /// Split layout: 60% time column + 40% stacked Month / Divider / Day.
  factory NightstandFace.splitDate() => const NightstandFace(
        id: 'split_date',
        name: 'Split Date',
        landscape: GridLayoutSpec(
          columnFractions: [60, 40],
          rowFractions: [30, 10, 60],
          slots: [
            GridSlot(
              widgetType: .clockTime,
              columnStart: 0,
              columnSpan: 1,
              rowStart: 0,
              rowSpan: 3,
            ),
            GridSlot(
              widgetType: .clockMonth,
              columnStart: 1,
              columnSpan: 1,
              rowStart: 0,
              rowSpan: 1,
            ),
            GridSlot(
              widgetType: .divider,
              columnStart: 1,
              columnSpan: 1,
              rowStart: 1,
              rowSpan: 1,
            ),
            GridSlot(
              widgetType: .clockDay,
              columnStart: 1,
              columnSpan: 1,
              rowStart: 2,
              rowSpan: 1,
            ),
          ],
        ),
        portrait: GridLayoutSpec(
          columnFractions: [50, 50],
          rowFractions: [60, 10, 30],
          slots: [
            GridSlot(
              widgetType: .clockTime,
              columnStart: 0,
              columnSpan: 2,
              rowStart: 0,
              rowSpan: 1,
            ),
            GridSlot(
              widgetType: .divider,
              columnStart: 0,
              columnSpan: 2,
              rowStart: 1,
              rowSpan: 1,
            ),
            GridSlot(
              widgetType: .clockMonth,
              columnStart: 0,
              columnSpan: 1,
              rowStart: 2,
              rowSpan: 1,
            ),
            GridSlot(
              widgetType: .clockDay,
              columnStart: 1,
              columnSpan: 1,
              rowStart: 2,
              rowSpan: 1,
            ),
          ],
        ),
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'landscape': landscape.toJson(),
        'portrait': portrait.toJson(),
      };

  static NightstandFace? fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    final rawLandscape = json['landscape'];
    final rawPortrait = json['portrait'];
    if (id is! String ||
        name is! String ||
        rawLandscape is! Map<String, Object?> ||
        rawPortrait is! Map<String, Object?>) {
      return null;
    }

    final landscape = GridLayoutSpec.fromJson(rawLandscape);
    final portrait = GridLayoutSpec.fromJson(rawPortrait);
    if (landscape == null || portrait == null) return null;

    return NightstandFace(
      id: id,
      name: name,
      landscape: landscape,
      portrait: portrait,
    );
  }
}
