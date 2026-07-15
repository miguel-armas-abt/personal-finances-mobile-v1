import 'package:finances_api/finances_api.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_write_request.dart';
import 'package:personal_finances_mobile_v1/personal_finances/income/model/income_frequency.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/mapper/movement_fields_mapper.dart';
import 'package:personal_finances_mobile_v1/commons/network/api_client.dart';
import 'package:personal_finances_mobile_v1/commons/utils/backend_date_time_format.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';

Income mapIncome(MovementResponseDto row) {
  final fields = readMovementFields(row);
  return Income(
    id: fields.id,
    date: fields.date,
    money: fields.money,
    gmailMessageId: fields.gmailMessageId,
    source: fields.source,
    sourceShortDescription: fields.sourceShortDescription,
    loanId: fields.loanId,
    loanMovement: fields.loanMovement,
    comments: fields.comments,
    recipient: fields.recipient,
    type: row.incomeType,
    frequency: switch (row.incomeCadence) {
      IncomeCadence.ONE_TIME => IncomeFrequency.oneTime,
      IncomeCadence.WEEKLY => IncomeFrequency.weekly,
      IncomeCadence.FORTNIGHTLY => IncomeFrequency.biweekly,
      IncomeCadence.MONTHLY => IncomeFrequency.monthly,
      IncomeCadence.ANNUAL => IncomeFrequency.yearly,
      null => null,
    },
  );
}

IncomeSaveRequest toSaveIncome(IncomeWriteRequest request) => IncomeSaveRequest(
  date: formatBackendUtcDateTime(
    requireValue(request.date, 'income creation date'),
  ),
  currency: request.currency.code,
  amount: formatMinorUnits(
    request.amount,
    precision: request.currency.decimalPrecision,
  ),
  incomeType: request.type,
  incomeCadence: _cadence(request.frequency),
  detail: IncomeSaveDetail(
    source_: request.source.trim(),
    comments: request.comments.trim().isEmpty ? null : request.comments.trim(),
  ),
);

IncomeUpdateRequest toUpdateIncome(IncomeWriteRequest request) =>
    IncomeUpdateRequest(
      date: request.date == null
          ? null
          : formatBackendUtcDateTime(request.date!),
      currency: request.currency.code,
      amount: formatMinorUnits(
        request.amount,
        precision: request.currency.decimalPrecision,
      ),
      incomeType: request.type,
      incomeCadence: _cadence(request.frequency),
      detail: IncomeUpdateDetail(comments: request.comments.trim()),
    );

IncomeCadence _cadence(IncomeFrequency frequency) => switch (frequency) {
  IncomeFrequency.oneTime => IncomeCadence.ONE_TIME,
  IncomeFrequency.weekly => IncomeCadence.WEEKLY,
  IncomeFrequency.biweekly => IncomeCadence.FORTNIGHTLY,
  IncomeFrequency.monthly => IncomeCadence.MONTHLY,
  IncomeFrequency.yearly => IncomeCadence.ANNUAL,
};
