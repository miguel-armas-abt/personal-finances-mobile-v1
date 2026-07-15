//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_category_icon.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ExpenseCategoryIcon {
  /// Returns a new [ExpenseCategoryIcon] instance.
  ExpenseCategoryIcon({this.name, this.color});

  /// Si se omite, se muestran las iniciales.
  @JsonKey(name: r'name', required: false, includeIfNull: false)
  final String? name;

  /// Si se omite, se usa el color automático.
  @JsonKey(name: r'color', required: false, includeIfNull: false)
  final String? color;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseCategoryIcon &&
          other.name == name &&
          other.color == color;

  @override
  int get hashCode => name.hashCode + color.hashCode;

  factory ExpenseCategoryIcon.fromJson(Map<String, dynamic> json) =>
      _$ExpenseCategoryIconFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseCategoryIconToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
