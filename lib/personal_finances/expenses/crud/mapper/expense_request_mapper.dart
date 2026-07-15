import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/utils/backend_date_time_format.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense_write_request.dart';

ExpenseSaveRequestDto toSaveExpenseDto(ExpenseWriteRequest request) =>
    ExpenseSaveRequestDto(
      gmailMessageId: request.gmailMessageId,
      date: formatBackendUtcDateTime(
        requireValue(request.date, 'expense creation date'),
      ),
      currency: request.currency.code,
      amount: formatMinorUnits(request.amount),
      detail: ExpenseSaveDetail(
        source_: request.source.trim(),
        categoryId: request.categoryId,
        comments: optionalText(request.comments),
        recipient: optionalText(request.recipient),
      ),
    );

ExpenseUpdateRequestDto toUpdateExpenseDto(ExpenseWriteRequest request) =>
    ExpenseUpdateRequestDto(
      date: request.date == null
          ? null
          : formatBackendUtcDateTime(request.date!),
      currency: request.currency.code,
      amount: formatMinorUnits(request.amount),
      detail: ExpenseUpdateDetail(
        categoryId: request.categoryId,
        comments: request.comments.trim(),
        recipient: optionalText(request.recipient),
      ),
    );

String? optionalText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
