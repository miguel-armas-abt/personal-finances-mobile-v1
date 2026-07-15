import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_analysis.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';

final expenseAnalysisProvider = FutureProvider.autoDispose
    .family<List<ExpenseAnalysisCurrency>, (DateTime from, DateTime to)>((
      ref,
      range,
    ) {
      ref.watch(movementRevisionProvider);
      final now = DateTime.now().toUtc();
      return ref
          .watch(expenseAnalysisReaderProvider)
          .read(from: range.$1, to: range.$2.isAfter(now) ? now : range.$2);
    });
