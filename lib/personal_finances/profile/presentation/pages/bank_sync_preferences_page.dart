import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/unsaved_changes_guard.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/model/bank_sync_preferences.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/controllers/bank_sync_preferences_controller.dart';

class BankSyncPreferencesPage extends ConsumerStatefulWidget {
  const BankSyncPreferencesPage({super.key});

  @override
  ConsumerState<BankSyncPreferencesPage> createState() =>
      _BankSyncPreferencesPageState();
}

class _BankSyncPreferencesPageState
    extends ConsumerState<BankSyncPreferencesPage> {
  Set<String>? _draft;
  bool _saving = false;
  bool _selectedOnly = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(bankSyncPreferencesProvider);
    final saved = preferences.value;
    final selection = _draft ?? saved?.selectedCodes;
    final dirty = saved != null && !setEquals(selection, saved.selectedCodes);
    return UnsavedChangesGuard<void>(
      hasChanges: dirty,
      saving: _saving,
      child: DesignPage(
        title: context.tr('Bancos de Gmail'),
        child: preferences.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.tr('No se pudieron cargar los bancos.')),
                TextButton(
                  onPressed: () => ref.invalidate(bankSyncPreferencesProvider),
                  child: Text(context.tr('Reintentar')),
                ),
              ],
            ),
          ),
          data: (settings) =>
              _form(settings, selection ?? settings.selectedCodes, dirty),
        ),
      ),
    );
  }

  Widget _form(
    BankSyncPreferences settings,
    Set<String> selection,
    bool dirty,
  ) {
    if (settings.banks.isEmpty) {
      return Center(child: Text(context.tr('No hay bancos disponibles.')));
    }
    final selected = settings.banks.where(
      (bank) => selection.contains(bank.code),
    );
    final visible = settings.banks
        .where(
          (bank) =>
              (!_selectedOnly || selection.contains(bank.code)) &&
              (bank.name.toLowerCase().contains(_query) ||
                  bank.code.toLowerCase().contains(_query)),
        )
        .toList();
    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        textInputAction: TextInputAction.search,
                        onChanged: (value) =>
                            setState(() => _query = value.toLowerCase().trim()),
                        decoration: InputDecoration(
                          labelText: context.tr('Buscar banco'),
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilterChip(
                        label: Text(
                          context.tr('Seleccionados ({count})', {
                            'count': selection.length.toString(),
                          }),
                        ),
                        selected: _selectedOnly,
                        onSelected: (selected) =>
                            setState(() => _selectedOnly = selected),
                      ),
                      if (selected.isNotEmpty)
                        Text(
                          selected.map((bank) => bank.name).join(' · '),
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ),
              if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      context.tr(
                        _query.isEmpty
                            ? 'No hay bancos seleccionados.'
                            : 'No encontramos bancos con ese nombre.',
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  sliver: SliverList.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final bank = visible[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        clipBehavior: Clip.antiAlias,
                        child: CheckboxListTile(
                          key: ValueKey(bank.code),
                          secondary: _BankIcon(code: bank.code),
                          title: Text(bank.name),
                          value: selection.contains(bank.code),
                          onChanged: _saving
                              ? null
                              : (checked) => setState(() {
                                  _draft = {
                                    ...selection.where(
                                      (code) => code != bank.code,
                                    ),
                                    if (checked == true) bank.code,
                                  };
                                }),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        DesignConfirmButton(
          label: context.tr(_saving ? 'Guardando…' : 'Guardar'),
          onPressed: dirty && !_saving ? () => _save(selection) : null,
          inProgress: _saving,
        ),
      ],
    );
  }

  Future<void> _save(Set<String> selection) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(bankSyncPreferencesProvider.notifier).save(selection);
      if (!mounted) return;
      _message(context.tr('Bancos actualizados.'));
      Navigator.of(context).pop();
    } on AppFailure catch (failure) {
      if (mounted) _message(context.tr(failure.message));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _BankIcon extends StatelessWidget {
  const _BankIcon({required this.code});

  final String code;

  static const _assets = {
    'BBVA': 'bbva.svg',
    'BCP': 'bcp.svg',
    'EFECTIVA': 'efectibank.svg',
    'IBK': 'ibk.svg',
  };

  @override
  Widget build(BuildContext context) {
    final asset = _assets[code];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 36,
        child: asset == null
            ? const Icon(Icons.account_balance_outlined)
            : ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: SvgPicture.asset(
                  'assets/icons/bank-receipts/$asset',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.account_balance_outlined),
                ),
              ),
      ),
    );
  }
}
