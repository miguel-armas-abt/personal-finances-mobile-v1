// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan_response.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoanResponseCWProxy {
  LoanResponse id(String id);

  LoanResponse direction(LoanDirection direction);

  LoanResponse counterparty(String counterparty);

  LoanResponse currency(String currency);

  LoanResponse principal(String principal);

  LoanResponse interest(String interest);

  LoanResponse dueDate(String dueDate);

  LoanResponse date(String date);

  LoanResponse comments(String? comments);

  LoanResponse principalTransactionId(String principalTransactionId);

  LoanResponse paid(String paid);

  LoanResponse remaining(String remaining);

  LoanResponse overdue(bool overdue);

  LoanResponse status(LoanStatus status);

  LoanResponse payments(List<LoanPaymentResponse> payments);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanResponse call({
    String id,
    LoanDirection direction,
    String counterparty,
    String currency,
    String principal,
    String interest,
    String dueDate,
    String date,
    String? comments,
    String principalTransactionId,
    String paid,
    String remaining,
    bool overdue,
    LoanStatus status,
    List<LoanPaymentResponse> payments,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfLoanResponse.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfLoanResponse.copyWith.fieldName(...)`
class _$LoanResponseCWProxyImpl implements _$LoanResponseCWProxy {
  const _$LoanResponseCWProxyImpl(this._value);

  final LoanResponse _value;

  @override
  LoanResponse id(String id) => this(id: id);

  @override
  LoanResponse direction(LoanDirection direction) => this(direction: direction);

  @override
  LoanResponse counterparty(String counterparty) =>
      this(counterparty: counterparty);

  @override
  LoanResponse currency(String currency) => this(currency: currency);

  @override
  LoanResponse principal(String principal) => this(principal: principal);

  @override
  LoanResponse interest(String interest) => this(interest: interest);

  @override
  LoanResponse dueDate(String dueDate) => this(dueDate: dueDate);

  @override
  LoanResponse date(String date) => this(date: date);

  @override
  LoanResponse comments(String? comments) => this(comments: comments);

  @override
  LoanResponse principalTransactionId(String principalTransactionId) =>
      this(principalTransactionId: principalTransactionId);

  @override
  LoanResponse paid(String paid) => this(paid: paid);

  @override
  LoanResponse remaining(String remaining) => this(remaining: remaining);

  @override
  LoanResponse overdue(bool overdue) => this(overdue: overdue);

  @override
  LoanResponse status(LoanStatus status) => this(status: status);

  @override
  LoanResponse payments(List<LoanPaymentResponse> payments) =>
      this(payments: payments);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `LoanResponse(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// LoanResponse(...).copyWith(id: 12, name: "My name")
  /// ````
  LoanResponse call({
    Object? id = const $CopyWithPlaceholder(),
    Object? direction = const $CopyWithPlaceholder(),
    Object? counterparty = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? principal = const $CopyWithPlaceholder(),
    Object? interest = const $CopyWithPlaceholder(),
    Object? dueDate = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? comments = const $CopyWithPlaceholder(),
    Object? principalTransactionId = const $CopyWithPlaceholder(),
    Object? paid = const $CopyWithPlaceholder(),
    Object? remaining = const $CopyWithPlaceholder(),
    Object? overdue = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? payments = const $CopyWithPlaceholder(),
  }) {
    return LoanResponse(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      direction: direction == const $CopyWithPlaceholder()
          ? _value.direction
          // ignore: cast_nullable_to_non_nullable
          : direction as LoanDirection,
      counterparty: counterparty == const $CopyWithPlaceholder()
          ? _value.counterparty
          // ignore: cast_nullable_to_non_nullable
          : counterparty as String,
      currency: currency == const $CopyWithPlaceholder()
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as String,
      principal: principal == const $CopyWithPlaceholder()
          ? _value.principal
          // ignore: cast_nullable_to_non_nullable
          : principal as String,
      interest: interest == const $CopyWithPlaceholder()
          ? _value.interest
          // ignore: cast_nullable_to_non_nullable
          : interest as String,
      dueDate: dueDate == const $CopyWithPlaceholder()
          ? _value.dueDate
          // ignore: cast_nullable_to_non_nullable
          : dueDate as String,
      date: date == const $CopyWithPlaceholder()
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as String,
      comments: comments == const $CopyWithPlaceholder()
          ? _value.comments
          // ignore: cast_nullable_to_non_nullable
          : comments as String?,
      principalTransactionId:
          principalTransactionId == const $CopyWithPlaceholder()
          ? _value.principalTransactionId
          // ignore: cast_nullable_to_non_nullable
          : principalTransactionId as String,
      paid: paid == const $CopyWithPlaceholder()
          ? _value.paid
          // ignore: cast_nullable_to_non_nullable
          : paid as String,
      remaining: remaining == const $CopyWithPlaceholder()
          ? _value.remaining
          // ignore: cast_nullable_to_non_nullable
          : remaining as String,
      overdue: overdue == const $CopyWithPlaceholder()
          ? _value.overdue
          // ignore: cast_nullable_to_non_nullable
          : overdue as bool,
      status: status == const $CopyWithPlaceholder()
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as LoanStatus,
      payments: payments == const $CopyWithPlaceholder()
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as List<LoanPaymentResponse>,
    );
  }
}

extension $LoanResponseCopyWith on LoanResponse {
  /// Returns a callable class that can be used as follows: `instanceOfLoanResponse.copyWith(...)` or like so:`instanceOfLoanResponse.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoanResponseCWProxy get copyWith => _$LoanResponseCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoanResponse _$LoanResponseFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LoanResponse', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'direction',
          'counterparty',
          'currency',
          'principal',
          'interest',
          'dueDate',
          'date',
          'principalTransactionId',
          'paid',
          'remaining',
          'overdue',
          'status',
          'payments',
        ],
      );
      final val = LoanResponse(
        id: $checkedConvert('id', (v) => v as String),
        direction: $checkedConvert(
          'direction',
          (v) => $enumDecode(_$LoanDirectionEnumMap, v),
        ),
        counterparty: $checkedConvert('counterparty', (v) => v as String),
        currency: $checkedConvert('currency', (v) => v as String),
        principal: $checkedConvert('principal', (v) => v as String),
        interest: $checkedConvert('interest', (v) => v as String),
        dueDate: $checkedConvert('dueDate', (v) => v as String),
        date: $checkedConvert('date', (v) => v as String),
        comments: $checkedConvert('comments', (v) => v as String?),
        principalTransactionId: $checkedConvert(
          'principalTransactionId',
          (v) => v as String,
        ),
        paid: $checkedConvert('paid', (v) => v as String),
        remaining: $checkedConvert('remaining', (v) => v as String),
        overdue: $checkedConvert('overdue', (v) => v as bool),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(_$LoanStatusEnumMap, v),
        ),
        payments: $checkedConvert(
          'payments',
          (v) => (v as List<dynamic>)
              .map(
                (e) => LoanPaymentResponse.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$LoanResponseToJson(LoanResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'direction': _$LoanDirectionEnumMap[instance.direction]!,
      'counterparty': instance.counterparty,
      'currency': instance.currency,
      'principal': instance.principal,
      'interest': instance.interest,
      'dueDate': instance.dueDate,
      'date': instance.date,
      'comments': ?instance.comments,
      'principalTransactionId': instance.principalTransactionId,
      'paid': instance.paid,
      'remaining': instance.remaining,
      'overdue': instance.overdue,
      'status': _$LoanStatusEnumMap[instance.status]!,
      'payments': instance.payments.map((e) => e.toJson()).toList(),
    };

const _$LoanDirectionEnumMap = {
  LoanDirection.RECEIVABLE: 'RECEIVABLE',
  LoanDirection.PAYABLE: 'PAYABLE',
};

const _$LoanStatusEnumMap = {LoanStatus.OPEN: 'OPEN', LoanStatus.PAID: 'PAID'};
