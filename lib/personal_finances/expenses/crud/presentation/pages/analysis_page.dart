import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/expense_analysis_controller.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'dart:math' as math;
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/movement_amount_format.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';

class AnalysisPage extends ConsumerStatefulWidget {
  const AnalysisPage({required this.initialMonth, super.key});

  final DateTime initialMonth;

  @override
  ConsumerState<AnalysisPage> createState() => _AnalysisPageState();
}

class _AnalysisPageState extends ConsumerState<AnalysisPage> {
  late DateTimeRange _range = _monthRange(
    widget.initialMonth,
    ref.read(expenseTimeZoneProvider),
  );
  String? _currency;

  @override
  Widget build(BuildContext context) {
    final zone = ref.watch(expenseTimeZoneProvider);
    final today = DateUtils.dateOnly(zone.wallTime(DateTime.now()));
    final endOfDay = zone.endOfDay(_range.end);
    final request = expenseAnalysisProvider((
      zone.instantFromWallTime(DateUtils.dateOnly(_range.start)),
      endOfDay,
    ));
    final state = ref.watch(request);
    final summaries = state.value ?? const [];
    final currencies = summaries.map((entry) => entry.currency).toList();
    final preferred = ref.watch(preferencesProvider).currency;
    final selectedCurrency = currencies.contains(_currency)
        ? _currency
        : currencies.contains(preferred)
        ? preferred
        : currencies.firstOrNull;
    final currency = selectedCurrency ?? preferred;
    final symbol =
        (ref.watch(currenciesProvider).asData?.value ?? const [])
            .where((item) => item.code == currency)
            .firstOrNull
            ?.symbol ??
        currency;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final summary = summaries
        .where((entry) => entry.currency == currency)
        .firstOrNull;
    final total = summary?.totalAmount;
    final categories = summary?.categories ?? const [];
    final colors = [
      AppTheme.nightAccent,
      AppTheme.categoryMint,
      AppTheme.nightBlue,
      AppTheme.categoryGold,
      AppTheme.expenseAccent,
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: context.tr('Volver al calendario'),
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('Análisis'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        _rangeLabel(context, _range),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: context.tr('Filtrar fechas'),
                  onPressed: () => _chooseRange(today),
                  icon: const Icon(Icons.calendar_month_outlined),
                ),
              ],
            ),
            const SizedBox(height: 26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('TOTAL DE GASTOS'),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppTheme.nightMuted,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        total == null
                            ? '…'
                            : formatMovementAmount(total, symbol, locale),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                if (currencies.length > 1)
                  SizedBox(
                    width: 110,
                    child: DesignOptionPicker<String>(
                      title: context.tr('Moneda'),
                      value: selectedCurrency,
                      options: {for (final code in currencies) code: code},
                      onSelected: (value) => setState(() => _currency = value),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            if (state.isLoading && summaries.isEmpty)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (state.hasError && summaries.isEmpty)
              _AnalysisMessage(
                title: context.tr('No se pudo cargar el análisis'),
                detail: context.tr(
                  state.error is AppFailure
                      ? (state.error as AppFailure).message
                      : 'No se pudo cargar el análisis',
                ),
                action: TextButton.icon(
                  onPressed: () => ref.invalidate(request),
                  icon: const Icon(Icons.refresh),
                  label: Text(context.tr('Reintentar')),
                ),
              )
            else if (categories.isEmpty)
              _AnalysisMessage(
                title: context.tr('Sin gastos en este periodo'),
                detail: context.tr('Prueba con otro rango de fechas.'),
              )
            else ...[
              SizedBox(
                height: 248,
                child: CustomPaint(
                  painter: _DonutPainter(
                    values: categories.map((entry) => entry.ratio).toList(),
                    colors: colors,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'GASTOS',
                          style: TextStyle(
                            color: AppTheme.nightMuted,
                            fontSize: 11,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          total == null
                              ? '…'
                              : formatMovementAmount(total, symbol, locale),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (final (index, entry) in categories.indexed)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors[index % colors.length].withValues(
                        alpha: .18,
                      ),
                      child: Icon(
                        Icons.category_outlined,
                        color: colors[index % colors.length],
                        size: 19,
                      ),
                    ),
                    title: Text(entry.name ?? context.tr('Sin categoría')),
                    subtitle: Text('${entry.percentage}%'),
                    trailing: Text(
                      formatMovementAmount(entry.amount, symbol, locale),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _chooseRange(DateTime today) async {
    final initial = DateTimeRange(
      start: _range.start.isAfter(today) ? today : _range.start,
      end: _range.end.isAfter(today) ? today : _range.end,
    );
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: today,
      initialDateRange: initial,
      helpText: context.tr('Filtrar gastos por fechas'),
    );
    if (selected == null || !mounted) return;
    setState(() => _range = selected);
  }
}

DateTimeRange _monthRange(DateTime month, ExpenseTimeZone zone) {
  final now = DateUtils.dateOnly(zone.wallTime(DateTime.now()));
  final start = DateTime(month.year, month.month);
  final last = DateTime(month.year, month.month + 1, 0);
  return DateTimeRange(start: start, end: last.isAfter(now) ? now : last);
}

String _rangeLabel(BuildContext context, DateTimeRange range) =>
    '${DateFormat('d MMM yyyy', Localizations.localeOf(context).toLanguageTag()).format(range.start)} – ${DateFormat('d MMM yyyy', Localizations.localeOf(context).toLanguageTag()).format(range.end)}';

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.values, required this.colors});

  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 174,
      height: 174,
    );
    var start = -math.pi / 2;
    for (final (index, value) in values.indexed) {
      final sweep = value * math.pi * 2;
      final paint = Paint()
        ..color = colors[index % colors.length]
        ..style = PaintingStyle.stroke
        ..strokeWidth = 27
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class _AnalysisMessage extends StatelessWidget {
  const _AnalysisMessage({
    required this.title,
    required this.detail,
    this.action,
  });

  final String title;
  final String detail;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Icon(Icons.pie_chart_outline, color: AppTheme.nightMuted),
          const SizedBox(height: 10),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(detail, textAlign: TextAlign.center),
          ?action,
        ],
      ),
    ),
  );
}
