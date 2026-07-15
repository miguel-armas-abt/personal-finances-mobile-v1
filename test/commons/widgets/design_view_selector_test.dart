import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_view_selector.dart';

void main() {
  test(
    'selector text meets contrast targets on both themes and purple stops',
    () {
      for (final background in AppTheme.viewSelectorSelection.colors) {
        expect(_contrast(Colors.white, background), greaterThanOrEqualTo(4.5));
      }
      expect(
        _contrast(
          AppTheme.light().colorScheme.onSurface,
          AppTheme.viewSelectorTrackLight,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(
          AppTheme.dark().colorScheme.onSurface,
          AppTheme.viewSelectorTrackDark,
        ),
        greaterThanOrEqualTo(4.5),
      );
    },
  );

  testWidgets(
    'compact large text preserves labels, keyboard selection and reduced motion',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(280, 440));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final semantics = tester.ensureSemantics();
      var value = 'monthly';
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2),
              disableAnimations: true,
            ),
            child: child!,
          ),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: StatefulBuilder(
                builder: (context, setState) => DesignViewSelector<String>(
                  options: const {'monthly': 'Mensual', 'annual': 'Anual'},
                  selected: value,
                  onSelected: (selected) => setState(() => value = selected),
                ),
              ),
            ),
          ),
        ),
      );

      final monthly = find.widgetWithText(TextButton, 'Mensual');
      final annual = find.widgetWithText(TextButton, 'Anual');
      expect(
        tester.getTopLeft(annual).dy,
        greaterThan(tester.getTopLeft(monthly).dy),
      );
      for (final button in [monthly, annual]) {
        expect(tester.getSize(button).shortestSide, greaterThanOrEqualTo(48));
        expect(
          tester.widget<TextButton>(button).style?.splashFactory,
          NoSplash.splashFactory,
        );
      }
      expect(
        tester.getSemantics(monthly),
        isSemantics(isSelected: true, isInMutuallyExclusiveGroup: true),
      );
      expect(
        tester.getSemantics(annual),
        isSemantics(isSelected: false, isInMutuallyExclusiveGroup: true),
      );
      expect(find.byIcon(Icons.check), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(tester.getSemantics(annual), isSemantics(isFocused: true));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(value, 'annual');
      expect(tester.getSemantics(annual), isSemantics(isSelected: true));
      expect(
        tester
            .widgetList<AnimatedPadding>(find.byType(AnimatedPadding))
            .every((animation) => animation.duration == Duration.zero),
        isTrue,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    },
  );
}

double _contrast(Color first, Color second) {
  final a = first.computeLuminance();
  final b = second.computeLuminance();
  return a >= b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
}
