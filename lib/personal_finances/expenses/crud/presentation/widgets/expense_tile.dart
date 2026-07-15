import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:personal_finances_mobile_v1/commons/utils/decimal_amount.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/expense_amount_format.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/model/expense.dart';

const _receiptIconDirectory = 'assets/icons/bank-receipts';
const _receiptAvatarSize = 42.0;
const _receiptAvatarRadius = 13.0;

final _reportedReceiptIconErrors = <String>{};
Future<Map<String, String>>? _receiptIconMapFuture;

Future<Map<String, String>> _loadReceiptIconMap() =>
    _receiptIconMapFuture ??= rootBundle
        .loadString('$_receiptIconDirectory/icon_map.json')
        .then((raw) {
          final decoded = jsonDecode(raw);
          if (decoded is! Map<String, dynamic>) {
            throw const FormatException(
              'Expected a JSON object for receipt icons',
            );
          }
          return Map<String, String>.unmodifiable({
            for (final entry in decoded.entries)
              if (entry.value is String) entry.key: entry.value as String,
          });
        })
        .catchError((Object error) {
          if (kDebugMode && _reportedReceiptIconErrors.add('icon_map.json')) {
            debugPrint('Unable to load receipt icon map: $error');
          }
          return const <String, String>{};
        });

Future<String> _receiptIconPath(String receiptType) async {
  final iconMap = await _loadReceiptIconMap();
  return '$_receiptIconDirectory/${iconMap[receiptType] ?? iconMap['DEFAULT'] ?? 'default.svg'}';
}

Widget _receiptIcon({
  required String path,
  required IconData fallbackIcon,
  required Color fallbackColor,
  required Color fallbackBackground,
}) {
  final defaultPath = '$_receiptIconDirectory/default.svg';

  Widget materialFallback() => ColoredBox(
    color: fallbackBackground,
    child: Center(child: Icon(fallbackIcon, color: fallbackColor, size: 21)),
  );

  void reportAssetError(String assetPath, Object error) {
    if (kDebugMode && _reportedReceiptIconErrors.add(assetPath)) {
      debugPrint('Unable to load receipt icon "$assetPath": $error');
    }
  }

  Widget defaultIcon() => SvgPicture.asset(
    defaultPath,
    width: _receiptAvatarSize,
    height: _receiptAvatarSize,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      reportAssetError(defaultPath, error);
      return materialFallback();
    },
  );

  return SvgPicture.asset(
    path,
    width: _receiptAvatarSize,
    height: _receiptAvatarSize,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      reportAssetError(path, error);
      return path == defaultPath ? materialFallback() : defaultIcon();
    },
  );
}

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    required this.expense,
    this.index = 0,
    required this.onOpen,
    super.key,
  });

  final Expense expense;
  final int index;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = expenseTitle(expense);
    final source = expense.source.trim().toUpperCase();
    final sourceStyle = switch (source) {
      'BBVA_DEBIT_CARD' || 'BBVA_SERVICE_PAYMENT' => (
        icon: Icons.account_balance,
        color: const Color(0xFF1973E8),
        label: context.tr('Origen del gasto'),
      ),
      'BBVA_PLIN' || 'BBVA_PLIN_MERCHANT_QR' => (
        icon: Icons.qr_code_2,
        color: const Color(0xFF1973E8),
        label: context.tr('Origen del gasto'),
      ),
      'IBK_PLIN' => (
        icon: Icons.qr_code_2,
        color: const Color(0xFF7D3C98),
        label: context.tr('Origen del gasto'),
      ),
      'BCP_DEBIT_CARD' => (
        icon: Icons.credit_card,
        color: const Color(0xFFF5C400),
        label: context.tr('Origen del gasto'),
      ),
      Expense.cashSourceCode => (
        icon: Icons.payments_outlined,
        color: const Color(0xFFC59AFF),
        label: expenseSourceLabel(context, expense),
      ),
      _ when source == 'MANUAL' || source.startsWith('MANUAL_') => (
        icon: Icons.edit_note,
        color: const Color(0xFFC59AFF),
        label: context.tr('Origen del gasto'),
      ),
      _ when source.contains('GMAIL') || expense.gmailMessageId != null => (
        icon: Icons.mail_outline,
        color: const Color(0xFFA6A4BA),
        label: context.tr('Origen del gasto'),
      ),
      _ => (
        icon: Icons.account_balance,
        color: const Color(0xFFA6A4BA),
        label: context.tr('Origen del gasto'),
      ),
    };
    final category = expense.category?.trim();
    final amountLabel = expense.money.currency.isKnown
        ? expenseAmount(
            expense,
            Localizations.localeOf(context).toLanguageTag(),
          )
        : context.tr('Sin definir');
    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(
            children: [
              Semantics(
                label: sourceStyle.label,
                child: ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_receiptAvatarRadius),
                    child: SizedBox(
                      width: _receiptAvatarSize,
                      height: _receiptAvatarSize,
                      child: FutureBuilder<String>(
                        future: _receiptIconPath(source),
                        builder: (context, snapshot) => _receiptIcon(
                          path:
                              snapshot.data ??
                              '$_receiptIconDirectory/default.svg',
                          fallbackIcon: sourceStyle.icon,
                          fallbackColor: sourceStyle.color,
                          fallbackBackground: sourceStyle.color.withValues(
                            alpha: .16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (category != null && category.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        category,
                        style: text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                amountLabel,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String expenseSourceLabel(BuildContext context, Expense expense) {
  if (expense.source.trim().toUpperCase() == Expense.cashSourceCode) {
    return context.tr('Efectivo');
  }
  final description = expense.sourceShortDescription?.trim();
  return description == null || description.isEmpty
      ? expense.source
      : description;
}

String expenseTitle(Expense expense) {
  final comment = expense.comments?.trim();
  if (comment != null && comment.isNotEmpty) return comment;

  final recipient = expense.recipient?.trim();
  return recipient == null || recipient.isEmpty ? 'Gasto' : recipient;
}

String expenseAmount(Expense expense, [String locale = 'es_PE']) =>
    formatExpenseOutflow(
      formatMinorUnits(expense.money.amount.abs()),
      expense.money.currency.symbol,
      locale,
    );
