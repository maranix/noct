import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

export 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';

/// [CompositeAnnotation] for marking `class` to override `==`, `hashCode` and `toString`.
const equatable = CompositeAnnotation([
  OverrideEquality(),
  OverrideToString(),
]);

/// [CompositeAnnotation] for data classes with equality, `toString`,
/// `copyWith`, and map serialization.
const dataClass = CompositeAnnotation([
  OverrideEquality(),
  OverrideToString(),
  CopyWith(),
  Serialize(),
  Deserialize(),
]);

/// [CompositeAnnotation] like [dataClass], with nullable `copyWith` callbacks.
const nullableDataClass = CompositeAnnotation([
  OverrideEquality(),
  OverrideToString(),
  CopyWith(nullable: true),
  Serialize(),
  Deserialize(),
]);
