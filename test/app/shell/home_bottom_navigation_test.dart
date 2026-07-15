import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/app/shell/home_bottom_navigation.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

const _destinations = <HomeBottomDestination>[
  (
    label: 'Presupuesto',
    icon: Icons.account_balance_wallet_outlined,
    selectedBackground: AppTheme.calendarSelectionBackground,
    selectedIconColor: AppTheme.calendarSelectionIcon,
  ),
  (
    label: 'Calendario',
    icon: Icons.calendar_month_outlined,
    selectedBackground: AppTheme.calendarSelectionBackground,
    selectedIconColor: AppTheme.calendarSelectionIcon,
  ),
];

void main() {
  for (final disableAnimations in [false, true]) {
    testWidgets('navigation retains its labels and layout with large text '
        'and disableAnimations=$disableAnimations', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: disableAnimations,
              textScaler: const TextScaler.linear(2),
            ),
            child: child!,
          ),
          home: _NavigationExample(),
        ),
      );
      final budget = _target('Presupuesto');
      final calendar = _target('Calendario');
      final target = tester.getRect(calendar);
      expect(target.width, greaterThanOrEqualTo(48));
      expect(target.height, greaterThanOrEqualTo(56));
      expect(tester.getRect(budget).overlaps(target), isFalse);
      expect(tester.getSize(budget).height, target.height);
      expect(find.text('Presupuesto'), findsOneWidget);
      expect(find.text('Calendario'), findsOneWidget);

      final control = tester.widget<InkWell>(calendar);
      expect(control.splashFactory, NoSplash.splashFactory);
      expect(
        control.overlayColor!.resolve({WidgetState.focused})!.a,
        greaterThan(control.overlayColor!.resolve({WidgetState.pressed})!.a),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Calendario'))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );

      await tester.tapAt(target.topLeft + const Offset(8, 8));
      await tester.pump();
      if (!disableAnimations) await tester.pumpAndSettle();

      expect(tester.getRect(calendar), target);
      expect(find.text('Presupuesto'), findsOneWidget);
      expect(find.text('Calendario'), findsOneWidget);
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
      final animation = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byTooltip('Calendario'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect(
        animation.decoration,
        isA<BoxDecoration>().having(
          (decoration) => decoration.color,
          'color',
          AppTheme.calendarSelectionBackground,
        ),
      );
      expect(
        animation.duration,
        disableAnimations
            ? Duration.zero
            : AppTheme.bottomNavigationSelectionDuration,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }
}

Finder _target(String label) =>
    find.descendant(of: find.byTooltip(label), matching: find.byType(InkWell));

class _NavigationExample extends StatefulWidget {
  @override
  State<_NavigationExample> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<_NavigationExample> {
  var _selected = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: HomeBottomNavigation(
      destinations: _destinations,
      selectedIndex: _selected,
      onSelected: (index) => setState(() => _selected = index),
    ),
  );
}
