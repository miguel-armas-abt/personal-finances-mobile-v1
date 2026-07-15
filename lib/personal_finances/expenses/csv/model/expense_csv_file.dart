import 'dart:typed_data';

class ExpenseCsvFile {
  const ExpenseCsvFile({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}
