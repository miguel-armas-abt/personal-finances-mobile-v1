import 'package:file_saver/file_saver.dart';
import 'package:file_selector/file_selector.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/csv/model/expense_csv_file.dart';

class ExpenseCsvFiles {
  const ExpenseCsvFiles();

  Future<ExpenseCsvFile?> choose() async {
    final picked = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'CSV',
          extensions: ['csv'],
          uniformTypeIdentifiers: ['public.comma-separated-values-text'],
          mimeTypes: ['text/csv', 'text/comma-separated-values'],
        ),
      ],
    );
    if (picked == null) return null;
    if (!picked.name.toLowerCase().endsWith('.csv')) {
      throw const ValidationFailure('Selecciona un archivo CSV.');
    }
    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) {
      throw const ValidationFailure('El archivo CSV está vacío.');
    }
    return ExpenseCsvFile(name: picked.name, bytes: bytes);
  }

  Future<bool> save(ExpenseCsvFile file) async {
    final location = await FileSaver.instance.saveAs(
      name: file.name.substring(0, file.name.length - '.csv'.length),
      bytes: file.bytes,
      fileExtension: 'csv',
      mimeType: MimeType.csv,
    );
    return location != null;
  }
}
