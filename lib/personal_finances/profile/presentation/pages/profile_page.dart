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
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/period_expenses_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/money.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/widgets/profile_avatar.dart';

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
  bool _connectingGmail = false;

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(preferencesProvider).language;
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
            icon: Icons.mail_outline,
            title: context.tr('Conectar Gmail'),
            onTap: _connectingGmail ? null : _connectGmail,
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
    } on Exception {
      if (mounted) {
        _showMessage(context, context.tr('No se pudo guardar la preferencia.'));
      }
    } finally {
      if (mounted) setState(() => _savingLanguage = false);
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
    try {
      final ids = await ref
          .read(expenseSyncServiceProvider)
          .syncFromGmail(
            isActive: () =>
                mounted &&
                ref.read(authControllerProvider).status ==
                    AuthStatus.authenticated,
          );
      if (!mounted) return;
      if (ids.isNotEmpty) {
        ref.read(expenseDataRevisionProvider.notifier).increment();
        ref.invalidate(categoriesControllerProvider);
      }
      _showMessage(
        context,
        ids.isEmpty
            ? context.tr('No se encontraron gastos nuevos.')
            : context.tr('Se sincronizaron {count} gastos.', {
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
