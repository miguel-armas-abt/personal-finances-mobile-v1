import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/unsaved_changes_guard.dart';

void main() {
  testWidgets('unchanged forms exit without confirming', (tester) async {
    await _openForm(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Open form'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('both back actions confirm and cancellation preserves input', (
    tester,
  ) async {
    await _openForm(tester);
    await tester.enterText(find.byType(TextField), 'pending');
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    final cancel = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextButton),
    );
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    expect(find.text('pending'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Open form'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });
}

Future<void> _openForm(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(
              context,
            ).push<void>(MaterialPageRoute(builder: (_) => const _DraftForm())),
            child: const Text('Open form'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open form'));
  await tester.pumpAndSettle();
}

class _DraftForm extends StatefulWidget {
  const _DraftForm();

  @override
  State<_DraftForm> createState() => _DraftFormState();
}

class _DraftFormState extends State<_DraftForm> {
  bool _changed = false;

  @override
  Widget build(BuildContext context) => UnsavedChangesGuard<void>(
    hasChanges: _changed,
    saving: false,
    child: DesignPage(
      title: 'Form',
      child: TextField(
        onChanged: (value) => setState(() => _changed = value.isNotEmpty),
      ),
    ),
  );
}
