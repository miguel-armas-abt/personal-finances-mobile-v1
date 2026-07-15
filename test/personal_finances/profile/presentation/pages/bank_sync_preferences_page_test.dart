import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/model/bank_sync_preferences.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/controllers/bank_sync_preferences_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/pages/bank_sync_preferences_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/repository/bank_sync_preferences_repository.dart';

void main() {
  testWidgets(
    'given default banks, save and reload an explicit empty selection',
    (tester) async {
      final repository = _BankRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            bankSyncPreferencesRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const BankSyncPreferencesPage(),
                    ),
                  ),
                  child: const Text('Open settings'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(find.text('Selected (2)'), findsOneWidget);
      final search = find.byType(TextField);
      await tester.enterText(search, 'bank one');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('TWO')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('ONE')));
      await tester.enterText(search, '');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Selected (1)'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ONE')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('TWO')));
      await tester.pumpAndSettle();
      expect(repository.saves, isEmpty);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes'), findsWidgets);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repository.saves, isEmpty);

      await tester.tap(find.byTooltip('Save'));
      await tester.pumpAndSettle();
      expect(repository.saves, [<String>{}]);
      expect(find.byType(BankSyncPreferencesPage), findsNothing);

      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const ValueKey('ONE')))
            .value,
        isFalse,
      );
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(const ValueKey('TWO')))
            .value,
        isFalse,
      );
    },
  );
}

class _BankRepository implements BankSyncPreferencesRepository {
  static const _banks = [
    (code: 'ONE', name: 'Bank One'),
    (code: 'TWO', name: 'Bank Two'),
  ];

  final saves = <Set<String>>[];
  Set<String> _selection = {'ONE', 'TWO'};

  @override
  Future<BankSyncPreferences> load() async =>
      BankSyncPreferences(banks: _banks, selectedCodes: _selection);

  @override
  Future<BankSyncPreferences> save(Set<String> selection) {
    _selection = Set.of(selection);
    saves.add(_selection);
    return load();
  }
}
