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
  final _scroll = ScrollController();
  bool _savingCurrency = false;
  bool _signingOut = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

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
      leadingAccessory: ProfileButton(
        onPressed: () {
          if (!_scroll.hasClients) return;
          if (MediaQuery.disableAnimationsOf(context)) {
            _scroll.jumpTo(0);
          } else {
            _scroll.animateTo(
              0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
            );
          }
        },
      ),
      title: context.tr('Perfil'),
      child: CustomScrollView(
        controller: _scroll,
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
                    style: theme.textTheme.headlineSmall,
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
                  icon: Icons.currency_exchange_outlined,
                  title: context.tr('Moneda'),
                  subtitle: currency == null
                      ? preferredCode
                      : _currencyLabel(currency),
                  onTap: _savingCurrency ? null : _chooseCurrency,
                ),
                const SizedBox(height: 10),
                _ProfileRow(
                  icon: Icons.swap_vert_rounded,
                  title: context.tr('Exportar/Importar datos'),
                  subtitle: context.tr('Gastos en CSV'),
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
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _CurrencySheet(),
    );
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
      message: context.tr('Podrás volver con tu cuenta de Google.'),
      action: context.tr('Cerrar sesión'),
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
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .66,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text(
                context.tr('Moneda principal'),
                style: theme.textTheme.titleLarge,
              ),
            ),
            Flexible(
              child: catalog.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
                error: (_, _) => ListTile(
                  title: Text(context.tr('No se pudieron cargar las monedas.')),
                  trailing: TextButton(
                    onPressed: () => ref.invalidate(currenciesProvider),
                    child: Text(context.tr('Reintentar')),
                  ),
                ),
                data: (currencies) => currencies.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(context.tr('No hay monedas disponibles.')),
                      )
                    : RadioGroup<String>(
                        groupValue: selected,
                        onChanged: (value) {
                          if (value != null) Navigator.pop(context, value);
                        },
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.only(bottom: 12),
                          itemCount: currencies.length,
                          itemBuilder: (context, index) {
                            final currency = currencies[index];
                            return RadioListTile<String>(
                              title: Text(_currencyLabel(currency)),
                              subtitle: Text(currency.name),
                              value: currency.code,
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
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
      leadingAccessory: ProfileButton(
        onPressed: () => Navigator.maybePop(context),
      ),
      title: context.tr('Configuración'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          _ProfileRow(
            icon: Icons.language_outlined,
            title: context.tr('Idioma'),
            subtitle: language == 'en' ? 'English' : 'Español',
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
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.tr('Idioma')),
        children: [
          RadioGroup<String>(
            groupValue: current,
            onChanged: (value) {
              if (value != null) Navigator.pop(context, value);
            },
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile(value: 'es', title: Text('Español')),
                RadioListTile(value: 'en', title: Text('English')),
              ],
            ),
          ),
        ],
      ),
    );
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
    this.subtitle,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: CircleAvatar(
          radius: 19,
          backgroundColor: destructive
              ? colors.errorContainer
              : colors.primaryContainer,
          foregroundColor: destructive
              ? colors.onErrorContainer
              : colors.onPrimaryContainer,
          child: Icon(icon, size: 20),
        ),
        title: Text(
          title,
          style: destructive ? TextStyle(color: colors.error) : null,
        ),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing: Icon(
          Icons.chevron_right,
          color: destructive ? colors.error : colors.onSurfaceVariant,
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
