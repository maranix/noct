import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

export 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

/// [CompositeAnnotation] for marking `class` to override `==`, `hashCode` and `toString`.
const equatable = CompositeAnnotation([
  OverrideEquality(),
  OverrideToString(),
]);
