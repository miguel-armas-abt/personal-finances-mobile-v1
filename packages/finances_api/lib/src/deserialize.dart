import 'package:finances_api/src/model/access_token_response_dto.dart';
import 'package:finances_api/src/model/access_token_response_dto_user.dart';
import 'package:finances_api/src/model/currency_dto.dart';
import 'package:finances_api/src/model/daily_movement_total_dto.dart';
import 'package:finances_api/src/model/error_dto.dart';
import 'package:finances_api/src/model/expense_analysis.dart';
import 'package:finances_api/src/model/expense_analysis_category.dart';
import 'package:finances_api/src/model/expense_analysis_currency.dart';
import 'package:finances_api/src/model/expense_budget_summary.dart';
import 'package:finances_api/src/model/expense_budget_total.dart';
import 'package:finances_api/src/model/expense_category_amount_match.dart';
import 'package:finances_api/src/model/expense_category_assignment_request_dto.dart';
import 'package:finances_api/src/model/expense_category_create.dart';
import 'package:finances_api/src/model/expense_category_currency.dart';
import 'package:finances_api/src/model/expense_category_icon.dart';
import 'package:finances_api/src/model/expense_category_limit.dart';
import 'package:finances_api/src/model/expense_category_match.dart';
import 'package:finances_api/src/model/expense_category_recipient_pattern_request.dart';
import 'package:finances_api/src/model/expense_category_recipient_pattern_response.dart';
import 'package:finances_api/src/model/expense_category_response.dart';
import 'package:finances_api/src/model/expense_category_settings.dart';
import 'package:finances_api/src/model/expense_category_time_match.dart';
import 'package:finances_api/src/model/expense_category_update.dart';
import 'package:finances_api/src/model/expense_save_detail.dart';
import 'package:finances_api/src/model/expense_save_request_dto.dart';
import 'package:finances_api/src/model/expense_save_response_dto.dart';
import 'package:finances_api/src/model/expense_settings.dart';
import 'package:finances_api/src/model/expense_sync_settings.dart';
import 'package:finances_api/src/model/expense_update_detail.dart';
import 'package:finances_api/src/model/expense_update_request_dto.dart';
import 'package:finances_api/src/model/expense_updated_response_dto.dart';
import 'package:finances_api/src/model/income_save_detail.dart';
import 'package:finances_api/src/model/income_save_request.dart';
import 'package:finances_api/src/model/income_save_response.dart';
import 'package:finances_api/src/model/income_update_detail.dart';
import 'package:finances_api/src/model/income_update_request.dart';
import 'package:finances_api/src/model/loan_create.dart';
import 'package:finances_api/src/model/loan_payment_create.dart';
import 'package:finances_api/src/model/loan_payment_response.dart';
import 'package:finances_api/src/model/loan_payment_update.dart';
import 'package:finances_api/src/model/loan_response.dart';
import 'package:finances_api/src/model/loan_update.dart';
import 'package:finances_api/src/model/movement_direction_summary.dart';
import 'package:finances_api/src/model/movement_response_currency.dart';
import 'package:finances_api/src/model/movement_response_detail.dart';
import 'package:finances_api/src/model/movement_response_dto.dart';
import 'package:finances_api/src/model/movement_response_source.dart';
import 'package:finances_api/src/model/movement_search_response_dto.dart';
import 'package:finances_api/src/model/movement_summary.dart';
import 'package:finances_api/src/model/movement_sync_response_dto.dart';
import 'package:finances_api/src/model/personal_finances_settings.dart';
import 'package:finances_api/src/model/refresh_token_request_dto.dart';
import 'package:finances_api/src/model/sign_in_request_dto.dart';
import 'package:finances_api/src/model/sync_bank.dart';
import 'package:finances_api/src/model/sync_bank_selection.dart';
import 'package:finances_api/src/model/sync_bank_settings.dart';
import 'package:finances_api/src/model/user_preferences.dart';
import 'package:finances_api/src/model/user_preferences_update.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'AccessTokenResponseDto':
      return AccessTokenResponseDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AccessTokenResponseDtoUser':
      return AccessTokenResponseDtoUser.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CurrencyDto':
      return CurrencyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DailyMovementTotalDto':
      return DailyMovementTotalDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ErrorDto':
      return ErrorDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ErrorOrigin':
    case 'ExpenseAnalysis':
      return ExpenseAnalysis.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseAnalysisCategory':
      return ExpenseAnalysisCategory.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseAnalysisCurrency':
      return ExpenseAnalysisCurrency.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseBudgetSummary':
      return ExpenseBudgetSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseBudgetTotal':
      return ExpenseBudgetTotal.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryAmountMatch':
      return ExpenseCategoryAmountMatch.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryAssignmentRequestDto':
      return ExpenseCategoryAssignmentRequestDto.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ExpenseCategoryBudgetPeriod':
    case 'ExpenseCategoryCreate':
      return ExpenseCategoryCreate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryCurrency':
      return ExpenseCategoryCurrency.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryIcon':
      return ExpenseCategoryIcon.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryLimit':
      return ExpenseCategoryLimit.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryMatch':
      return ExpenseCategoryMatch.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryRecipientPatternRequest':
      return ExpenseCategoryRecipientPatternRequest.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ExpenseCategoryRecipientPatternResponse':
      return ExpenseCategoryRecipientPatternResponse.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ExpenseCategoryResponse':
      return ExpenseCategoryResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategorySettings':
      return ExpenseCategorySettings.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryTimeMatch':
      return ExpenseCategoryTimeMatch.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseCategoryUpdate':
      return ExpenseCategoryUpdate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseSaveDetail':
      return ExpenseSaveDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseSaveRequestDto':
      return ExpenseSaveRequestDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseSaveResponseDto':
      return ExpenseSaveResponseDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseSettings':
      return ExpenseSettings.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseSyncSettings':
      return ExpenseSyncSettings.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseUpdateDetail':
      return ExpenseUpdateDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseUpdateRequestDto':
      return ExpenseUpdateRequestDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExpenseUpdatedResponseDto':
      return ExpenseUpdatedResponseDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IncomeCadence':
    case 'IncomeSaveDetail':
      return IncomeSaveDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IncomeSaveRequest':
      return IncomeSaveRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IncomeSaveResponse':
      return IncomeSaveResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IncomeUpdateDetail':
      return IncomeUpdateDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IncomeUpdateRequest':
      return IncomeUpdateRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoanCreate':
      return LoanCreate.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LoanDirection':
    case 'LoanMovement':
    case 'LoanPaymentCreate':
      return LoanPaymentCreate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoanPaymentResponse':
      return LoanPaymentResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoanPaymentUpdate':
      return LoanPaymentUpdate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoanResponse':
      return LoanResponse.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LoanStatus':
    case 'LoanUpdate':
      return LoanUpdate.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MovementDirectionSummary':
      return MovementDirectionSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MovementResponseCurrency':
      return MovementResponseCurrency.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MovementResponseDetail':
      return MovementResponseDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MovementResponseDto':
      return MovementResponseDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MovementResponseSource':
      return MovementResponseSource.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MovementSearchResponseDto':
      return MovementSearchResponseDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MovementSummary':
      return MovementSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MovementSyncResponseDto':
      return MovementSyncResponseDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PersonalFinancesSettings':
      return PersonalFinancesSettings.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RefreshTokenRequestDto':
      return RefreshTokenRequestDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SignInRequestDto':
      return SignInRequestDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SyncBank':
      return SyncBank.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SyncBankSelection':
      return SyncBankSelection.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SyncBankSettings':
      return SyncBankSettings.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TransactionDirection':
    case 'TransactionScope':
    case 'UserPreferences':
      return UserPreferences.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserPreferencesUpdate':
      return UserPreferencesUpdate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map(
                (dynamic v) => deserialize<BaseType, BaseType>(
                  v,
                  targetType,
                  growable: growable,
                ),
              ),
            )
            as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}
