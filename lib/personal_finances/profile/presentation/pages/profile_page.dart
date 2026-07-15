import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

import 'package:personal_finances_mobile_v1/commons/utils/expense_time_zone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/app/router/app_routes.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_state.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/commons/model/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/widgets/profile_avatar.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/pages/bank_sync_preferences_page.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool _savingCurrency = false;
  bool _signingOut = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).session?.user;
    final preferredCode = ref.watch(preferencesProvider).currency;
    final catalog = ref.watch(currenciesProvider).value ?? [];
    final currency = catalog
        .where((currency) => currency.code == preferredCode)
        .firstOrNull;
    final theme = Theme.of(context);

    return DesignPage(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            sliver: SliverList.list(
              children: [
                const Center(child: ProfileAvatar(radius: 42)),
                const SizedBox(height: 12),
                if (user != null) ...[
                  Text(
                    user.fullName.trim().isEmpty ? user.email : user.fullName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                  if (user.fullName.trim().isNotEmpty && user.email.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        user.email,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 24),
                _ProfileRow(
                  icon: Icons.payments_outlined,
                  title: context.tr('Moneda'),
                  value: currency == null
                      ? preferredCode
                      : _currencyLabel(currency),
                  onTap: _savingCurrency ? null : _chooseCurrency,
                ),
                const SizedBox(height: 10),
                _ProfileRow(
                  icon: Icons.compare_arrows_rounded,
                  title: context.tr('Exportar/Importar datos'),
                  onTap: () => context.push(AppRoutes.profileData),
                ),
                const SizedBox(height: 10),
                _ProfileRow(
                  icon: Icons.settings_outlined,
                  title: context.tr('Configuración'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _ProfileSettingsPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: _ProfileRow(
                  icon: Icons.logout_rounded,
                  title: context.tr('Cerrar sesión'),
                  destructive: true,
                  onTap: _signingOut ? null : _signOut,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseCurrency() async {
    final selection = await showModalBottomSheet<({String? value})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => const _CurrencySheet(),
    );
    final selected = selection?.value;
    if (!mounted ||
        selected == null ||
        selected == ref.read(preferencesProvider).currency) {
      return;
    }

    setState(() => _savingCurrency = true);
    try {
      await ref.read(preferencesProvider.notifier).setCurrency(selected);
    } on AppFailure catch (error) {
      if (mounted) _showMessage(context, context.tr(error.message));
    } on Exception {
      if (mounted) {
        _showMessage(context, context.tr('No se pudo guardar la preferencia.'));
      }
    } finally {
      if (mounted) setState(() => _savingCurrency = false);
    }
  }

  Future<void> _signOut() async {
    final confirmed = await confirmDesignAction(
      context,
      title: context.tr('Cerrar sesión'),
      action: context.tr('Aceptar'),
    );
    if (!confirmed || !mounted) return;
    setState(() => _signingOut = true);
    try {
      await ref.read(authControllerProvider.notifier).signOut();
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }
}

class _CurrencySheet extends ConsumerWidget {
  const _CurrencySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(currenciesProvider);
    final selected = ref.watch(preferencesProvider).currency;
    final currencies = catalog.value;
    return DesignOptionSheet<String>(
      title: context.tr('Moneda principal'),
      options: {
        for (final currency in currencies ?? const <CurrencyCode>[])
          currency.code: currency.name.isEmpty
              ? _currencyLabel(currency)
              : '${_currencyLabel(currency)} · ${currency.name}',
      },
      value: selected,
      footer: catalog.isLoading
          ? const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          : catalog.hasError
          ? ListTile(
              title: Text(context.tr('No se pudieron cargar las monedas.')),
              trailing: TextButton(
                onPressed: () => ref.invalidate(currenciesProvider),
                child: Text(context.tr('Reintentar')),
              ),
            )
          : currencies?.isEmpty == true
          ? ListTile(title: Text(context.tr('No hay monedas disponibles.')))
          : null,
    );
  }
}

class _ProfileSettingsPage extends ConsumerStatefulWidget {
  const _ProfileSettingsPage();

  @override
  ConsumerState<_ProfileSettingsPage> createState() =>
      _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends ConsumerState<_ProfileSettingsPage> {
  bool _savingLanguage = false;
  bool _savingTimeZone = false;
  bool _connectingGmail = false;

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(preferencesProvider);
    final language = preferences.language;
    return DesignPage(
      title: context.tr('Configuración'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          _ProfileRow(
            icon: Icons.language_outlined,
            title: context.tr('Idioma'),
            value: language == 'en' ? 'English' : 'Español',
            onTap: _savingLanguage ? null : _chooseLanguage,
          ),
          const SizedBox(height: 10),
          _ProfileRow(
            icon: Icons.schedule_outlined,
            title: context.tr('Zona horaria'),
            value: _zoneLabel(preferences.timeZone),
            onTap: _savingTimeZone ? null : _chooseTimeZone,
          ),
          const SizedBox(height: 10),
          _ProfileRow(
            icon: Icons.mail_outline,
            title: context.tr('Conectar Gmail'),
            onTap: _connectingGmail ? null : _connectGmail,
          ),
          const SizedBox(height: 10),
          _ProfileRow(
            icon: Icons.account_balance_outlined,
            title: context.tr('Bancos para sincronizar'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const BankSyncPreferencesPage(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseLanguage() async {
    final current = ref.read(preferencesProvider).language;
    final selection = await showDesignOptions<String>(
      context,
      title: context.tr('Idioma'),
      value: current,
      options: const {'es': 'Español', 'en': 'English'},
    );
    final selected = selection?.value;
    if (!mounted || selected == null || selected == current) return;
    setState(() => _savingLanguage = true);
    try {
      await ref.read(preferencesProvider.notifier).setLanguage(selected);
    } on AppFailure catch (error) {
      if (mounted) _showMessage(context, context.tr(error.message));
    } on Exception {
      if (mounted) {
        _showMessage(context, context.tr('No se pudo guardar la preferencia.'));
      }
    } finally {
      if (mounted) setState(() => _savingLanguage = false);
    }
  }

  Future<void> _chooseTimeZone() async {
    final current = ref.read(preferencesProvider).timeZone;
    final selected = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _TimeZoneSheet(current: current),
    );
    if (!mounted || selected == null || selected == current) return;
    setState(() => _savingTimeZone = true);
    try {
      await ref.read(preferencesProvider.notifier).setTimeZone(selected);
    } on AppFailure catch (error) {
      if (mounted) _showMessage(context, context.tr(error.message));
    } finally {
      if (mounted) setState(() => _savingTimeZone = false);
    }
  }

  Future<void> _connectGmail() async {
    final confirmed = await confirmDesignAction(
      context,
      title: context.tr('Conectar Gmail'),
      message: context.tr(
        'Google solicitará permiso para leer los correos compatibles. La app no sincroniza si el permiso no está disponible.',
      ),
      action: context.tr('Continuar'),
    );
    if (!confirmed || !mounted) return;
    setState(() => _connectingGmail = true);
    final owner = ref.read(authControllerProvider).session?.user.id;
    bool isActive() =>
        mounted &&
        ref.read(authControllerProvider).session?.user.id == owner &&
        ref.read(authControllerProvider).status == AuthStatus.authenticated;
    try {
      final ids = await ref
          .read(movementSyncServiceProvider)
          .syncFromGmail(
            isActive: isActive,
            onImportFinished: () =>
                ref.read(movementRevisionProvider.notifier).increment(),
          );
      if (!isActive() || !mounted) return;
      _showMessage(
        context,
        ids.isEmpty
            ? context.tr('No se encontraron movimientos nuevos.')
            : context.tr('Se sincronizaron {count} movimientos.', {
                'count': ids.length,
              }),
      );
    } on AppFailure catch (failure) {
      if (mounted) _showMessage(context, context.tr(failure.message));
    } on Exception {
      if (mounted) {
        _showMessage(context, context.tr('No se pudo sincronizar con Gmail.'));
      }
    } finally {
      if (mounted) setState(() => _connectingGmail = false);
    }
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Icon(
          icon,
          color: destructive ? colors.error : colors.onSurfaceVariant,
        ),
        title: Text(
          title,
          style: destructive ? TextStyle(color: colors.error) : null,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value case final label?) ...[
              Container(
                constraints: const BoxConstraints(maxWidth: 108),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.shadow.withValues(alpha: .32),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Icon(
              Icons.chevron_right,
              color: destructive ? colors.error : colors.onSurfaceVariant,
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String _currencyLabel(CurrencyCode currency) {
  return currency.symbol.isEmpty || currency.symbol == currency.code
      ? currency.code
      : '${currency.code} · ${currency.symbol}';
}

String _zoneLabel(String id) => id.replaceAll('_', ' ').replaceAll('/', ' · ');

class _TimeZoneSheet extends StatefulWidget {
  const _TimeZoneSheet({required this.current});

  final String current;

  @override
  State<_TimeZoneSheet> createState() => _TimeZoneSheetState();
}

class _TimeZoneSheetState extends State<_TimeZoneSheet> {
  static final _zones = ExpenseTimeZone.identifiers.toList()..sort();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final zones = _zones
        .where(
          (zone) =>
              _zoneLabel(zone).toLowerCase().contains(_query) ||
              zone.toLowerCase().contains(_query),
        )
        .toList(growable: false);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: FractionallySizedBox(
          heightFactor: .75,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  context.tr('Zona horaria'),
                  style: AppTheme.sheetTitleStyle(context),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    labelText: context.tr('Buscar ciudad o región'),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
              ),
              Expanded(
                child: zones.isEmpty
                    ? Center(
                        child: Text(
                          context.tr('No encontramos zonas horarias.'),
                        ),
                      )
                    : ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: zones.length,
                        itemBuilder: (context, index) {
                          final zone = zones[index];
                          return ListTile(
                            title: Text(_zoneLabel(zone)),
                            selected: zone == widget.current,
                            onTap: () => Navigator.pop(context, zone),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
