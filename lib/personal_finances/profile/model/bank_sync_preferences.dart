typedef SyncBankOption = ({String code, String name});

class BankSyncPreferences {
  BankSyncPreferences({
    required Iterable<SyncBankOption> banks,
    required Iterable<String> selectedCodes,
  }) : banks = List.unmodifiable(banks),
       selectedCodes = Set.unmodifiable(selectedCodes);

  final List<SyncBankOption> banks;
  final Set<String> selectedCodes;
}
