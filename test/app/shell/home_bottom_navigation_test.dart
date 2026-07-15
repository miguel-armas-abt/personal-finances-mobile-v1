import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/app/shell/home_bottom_navigation.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

const _destinations = <HomeBottomDestination>[
  (
    label: 'Presupuesto',
    icon: Icons.account_balance_wallet_outlined,
    selectedBackground: Colors.blue,
    selectedIconColor: Colors.white,
  ),
  (
    label: 'Calendario',
    icon: Icons.calendar_month_outlined,
    selectedBackground: AppTheme.calendarSelectionBackground,
    selectedIconColor: AppTheme.calendarSelectionIcon,
  ),
  (
    label: 'Más',
    icon: Icons.more_horiz,
    selectedBackground: Colors.blue,
    selectedIconColor: Colors.white,
  ),
];

void main() {
  testWidgets('each pill reaches full width before the label fades in', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await _open(tester);

    double width(String label) => tester.getSize(_pill(label)).width;
    final targets = [
      for (final destination in _destinations)
        tester.getRect(_target(destination.label)),
    ];

    final expanded = width('Presupuesto');
    final collapsed = width('Calendario');
    final calendarTarget = targets[1];
    _expectCenteredPills(tester, targets);
    final fill =
        tester.widget<Ink>(_pill('Calendario')).decoration! as BoxDecoration;
    expect(fill.color!.a, greaterThan(0));
    expect(expanded, greaterThan(collapsed));
    expect(calendarTarget.height, 48);
    expect(calendarTarget.width, greaterThanOrEqualTo(48));

    await tester.tap(find.byTooltip('Calendario'));
    await tester.pump();
    await tester.pump(AppTheme.bottomNavigationLabelDuration ~/ 2);
    expect(width('Presupuesto'), closeTo(expanded, .01));
    expect(_labelOpacity(tester, 'Presupuesto'), inExclusiveRange(0, 1));
    expect(width('Calendario'), inExclusiveRange(collapsed, expanded));
    expect(find.text('Calendario'), findsNothing);
    _expectCenteredPills(tester, targets);

    await tester.pump(AppTheme.bottomNavigationLabelDuration ~/ 2);
    expect(width('Presupuesto'), closeTo(expanded, .01));
    expect(find.text('Presupuesto'), findsNothing);
    await tester.pump(
      AppTheme.bottomNavigationExpansionDuration -
          AppTheme.bottomNavigationLabelDuration,
    );
    expect(width('Presupuesto'), inExclusiveRange(collapsed, expanded));
    expect(width('Calendario'), closeTo(expanded, .01));
    expect(find.text('Calendario'), findsNothing);
    await tester.pump(AppTheme.bottomNavigationLabelDuration ~/ 2);
    expect(width('Calendario'), closeTo(expanded, .01));
    expect(_labelOpacity(tester, 'Calendario'), inExclusiveRange(0, 1));
    _expectCenteredPills(tester, targets);
    expect(tester.getSize(_pill('Calendario')).height, 30);
    expect(find.bySemanticsLabel('Presupuesto'), findsOneWidget);
    expect(find.bySemanticsLabel('Calendario'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Calendario'))
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Calendario'))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Presupuesto'))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );

    await tester.tap(find.byTooltip('Más'));
    await tester.pump();
    await tester.pump(AppTheme.bottomNavigationLabelDuration ~/ 2);
    expect(width('Más'), inExclusiveRange(collapsed, expanded));
    expect(width('Calendario'), closeTo(expanded, .01));
    expect(find.text('Calendario'), findsNothing);
    expect(find.text('Más'), findsNothing);
    await tester.pump(AppTheme.bottomNavigationExpansionDuration ~/ 2);
    expect(width('Calendario'), inExclusiveRange(collapsed, expanded));
    _expectCenteredPills(tester, targets);
    await tester.pumpAndSettle();
    expect(width('Presupuesto'), closeTo(collapsed, .01));
    expect(width('Calendario'), closeTo(collapsed, .01));
    expect(width('Más'), closeTo(expanded, .01));
    _expectCenteredPills(tester, targets);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('the selected pill fits the label and centers its contents', (
    tester,
  ) async {
    await _open(tester, width: 420, textScale: 1);
    final widths = <double>[];

    for (final destination in _destinations) {
      final label = destination.label;
      await tester.tap(find.byTooltip(label));
      await tester.pumpAndSettle();

      final pill = tester.getRect(_pill(label));
      final target = tester.getRect(_target(label));
      final icon = tester.getRect(find.byIcon(destination.icon));
      final text = tester.getRect(find.text(label));
      expect(pill.width, lessThanOrEqualTo(target.width + .01));
      expect(pill.center.dx, closeTo(target.center.dx, .01));
      expect(text.left - icon.right, closeTo(5, .01));
      expect((icon.left + text.right) / 2, closeTo(pill.center.dx, .01));
      widths.add(pill.width);
    }

    expect(widths[2], lessThan(widths[0]));
    expect(
      widths[0],
      closeTo(tester.getSize(_target('Presupuesto')).width, .01),
    );
    expect(
      widths[1],
      closeTo(tester.getSize(_target('Calendario')).width, .01),
    );
  });

  testWidgets('reduced motion applies the selection in the next frame', (
    tester,
  ) async {
    await _open(tester, disableAnimations: true);
    final targets = [
      for (final destination in _destinations)
        tester.getRect(_target(destination.label)),
    ];
    _expectCenteredPills(tester, targets);
    final expanded = tester.getSize(_pill('Presupuesto')).width;
    final collapsed = tester.getSize(_pill('Calendario')).width;

    await tester.tap(find.byTooltip('Calendario'));
    await tester.pump();

    expect(tester.getSize(_pill('Presupuesto')).width, closeTo(collapsed, .01));
    expect(tester.getSize(_pill('Calendario')).width, closeTo(expanded, .01));
    expect(_labelOpacity(tester, 'Calendario'), 1);
    _expectCenteredPills(tester, targets);
    expect(find.text('Presupuesto'), findsNothing);
  });
}

void _expectCenteredPills(WidgetTester tester, List<Rect> targets) {
  for (final (index, destination) in _destinations.indexed) {
    final pill = tester.getRect(_pill(destination.label));
    final icon = tester.getRect(find.byIcon(destination.icon));
    final target = targets[index];
    expect(tester.getRect(_target(destination.label)), target);
    expect(pill.center.dx, closeTo(target.center.dx, .01));
    expect(pill.center.dy, closeTo(target.center.dy, .01));
    expect(icon.left - pill.left, closeTo(6, .01));
    expect(icon.center.dy, closeTo(pill.center.dy, .01));
  }
}

Finder _target(String label) =>
    find.descendant(of: find.byTooltip(label), matching: find.byType(InkWell));

double _labelOpacity(WidgetTester tester, String label) => tester
    .widget<Opacity>(
      find.descendant(of: _pill(label), matching: find.byType(Opacity)),
    )
    .opacity;

Finder _pill(String label) =>
    find.descendant(of: find.byTooltip(label), matching: find.byType(Ink));

Future<void> _open(
  WidgetTester tester, {
  bool disableAnimations = false,
  double width = 320,
  double textScale = 1.6,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Center(
        child: MediaQuery(
          data: MediaQueryData(
            disableAnimations: disableAnimations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: SizedBox(
            width: width,
            height: 650,
            child: _NavigationExample(),
          ),
        ),
      ),
    ),
  );
}

class _NavigationExample extends StatefulWidget {
  @override
  State<_NavigationExample> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<_NavigationExample> {
  var _selected = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: HomeBottomNavigation(
        destinations: _destinations,
        selectedIndex: _selected,
        onSelected: (index) => setState(() => _selected = index),
      ),
    );
  }
}
