enum MovementSearchScope { all, expense, income }

class MovementFilterPreset {
  const MovementFilterPreset({this.month, this.categoryId, this.categoryName});

  final DateTime? month;
  final String? categoryId;
  final String? categoryName;
}

typedef MovementFilter = ({
  MovementSearchScope scope,
  DateTime? from,
  DateTime? to,
  String? text,
  String? categoryId,
  String? currency,
});
