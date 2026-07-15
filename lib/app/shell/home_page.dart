import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:personal_finances_mobile_v1/app/shell/home_bottom_navigation.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/currencies/currency_catalog.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_state.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/pages/categories_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/controllers/period_expenses_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/crud/presentation/pages/calendar_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  static const _calendarIndex = 1;
  final _calendarMenuBackdrop = LayerLink();

  int _selected = 0;
  bool _signingOut = false;
  bool _savingPreference = false;
  bool _connectingGmail = false;
  DateTime? _lastAutoSyncAt;
  Future<void>? _autoSyncFuture;

  static const _icons = [
    Icons.flag_outlined,
    Icons.calendar_month_outlined,
    Icons.more_horiz,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scheduleAutoSync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _scheduleAutoSync();
  }

  @override
  Widget build(BuildContext context) {
    final labels = [
      context.tr('Meta'),
      context.tr('Calendario'),
      context.tr('Más'),
    ];
    final colors = Theme.of(context).colorScheme;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final calendarSelected = _selected == _calendarIndex;
    final selectionBackground = calendarSelected
        ? AppTheme.calendarSelectionBackground
        : colors.primary;
    final selectedIconColor = calendarSelected
        ? AppTheme.calendarSelectionIcon
        : colors.onPrimary;

    return Scaffold(
      appBar: calendarSelected ? null : AppBar(title: Text(labels[_selected])),
      body: CompositedTransformTarget(
        link: _calendarMenuBackdrop,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: _selected,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.selected,
                  indicatorColor: selectionBackground,
                  selectedIconTheme: IconThemeData(color: selectedIconColor),
                  destinations: [
                    for (final (index, label) in labels.indexed)
                      NavigationRailDestination(
                        icon: Icon(_icons[index]),
                        label: Text(label),
                      ),
                  ],
                ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: IndexedStack(
                      index: _selected,
                      sizing: StackFit.expand,
                      children: [
                        const CategoriesPage(),
                        CalendarPage(createMenuBackdrop: _calendarMenuBackdrop),
                        _more(context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : HomeBottomNavigation(
              destinations: [
                for (final (index, label) in labels.indexed)
                  (
                    label: label,
                    icon: _icons[index],
                    selectedBackground: index == _calendarIndex
                        ? AppTheme.calendarSelectionBackground
                        : colors.primary,
                    selectedIconColor: index == _calendarIndex
                        ? AppTheme.calendarSelectionIcon
                        : colors.onPrimary,
                  ),
              ],
              selectedIndex: _selected,
              onSelected: _select,
            ),
    );
  }

  void _select(int index) => setState(() => _selected = index);

  void _scheduleAutoSync() {
    if (!mounted ||
        ref.read(authControllerProvider).status != AuthStatus.authenticated) {
      return;
    }
    final now = DateTime.now();
    if (_autoSyncFuture != null) return;
    if (_lastAutoSyncAt != null &&
        now.difference(_lastAutoSyncAt!) < const Duration(seconds: 4)) {
      return;
    }
    _lastAutoSyncAt = now;
    final future = _syncIfAuthorized();
    _autoSyncFuture = future;
    unawaited(
      future.whenComplete(() {
        if (identical(_autoSyncFuture, future)) _autoSyncFuture = null;
      }),
    );
  }

  Future<void> _syncIfAuthorized() async {
    try {
      final ids = await ref
          .read(expenseSyncServiceProvider)
          .syncIfGmailAuthorized(
            isActive: () =>
                mounted &&
                ref.read(authControllerProvider).status ==
                    AuthStatus.authenticated,
          );
      if (!mounted || ids == null || ids.isEmpty) return;
      ref.read(expenseDataRevisionProvider.notifier).increment();
      ref.invalidate(categoriesControllerProvider);
    } on AppFailure catch (failure) {
      if (mounted) _showMessage(context.tr(failure.message));
    } on Exception {
      if (mounted) {
        _showMessage(
          context.tr(
            'No se pudo completar la sincronización automática de Gmail.',
          ),
        );
      }
    }
  }

  Widget _more(BuildContext context) {
    final session = ref.watch(authControllerProvider).session;
    final preferences = ref.watch(preferencesProvider);
    final catalog = ref.watch(currenciesProvider);
    final currencies = catalog.value ?? [];
    final notifier = ref.read(preferencesProvider.notifier);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      children: [
        Text(context.tr('Preferencias')),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          key: ValueKey(preferences.language),
          initialValue: preferences.language,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.tr('Idioma')),
          items: const [
            DropdownMenuItem(value: 'es', child: Text('Español')),
            DropdownMenuItem(value: 'en', child: Text('English')),
          ],
          onChanged: _savingPreference
              ? null
              : (value) {
                  if (value != null) {
                    _savePreference(() => notifier.setLanguage(value));
                  }
                },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey((preferences.currency, currencies.isNotEmpty)),
          initialValue:
              currencies.any((item) => item.code == preferences.currency)
              ? preferences.currency
              : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.tr('Moneda')),
          hint: Text(preferences.currency),
          items: [
            for (final currency in currencies)
              DropdownMenuItem(
                value: currency.code,
                child: Text(
                  '${currency.code} · ${currency.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: _savingPreference || currencies.isEmpty
              ? null
              : (value) {
                  if (value != null) {
                    _savePreference(() => notifier.setCurrency(value));
                  }
                },
        ),
        if (catalog.isLoading)
          Text(context.tr('Cargando monedas…'))
        else if (catalog.hasError)
          ListTile(
            title: Text(context.tr('No se pudieron cargar las monedas.')),
            trailing: TextButton(
              onPressed: () => ref.invalidate(currenciesProvider),
              child: Text(context.tr('Reintentar')),
            ),
          )
        else if (currencies.isEmpty)
          Text(context.tr('No hay monedas disponibles.')),
        const SizedBox(height: 24),
        Text(context.tr('Cuenta y sincronización')),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(context.tr('Conectar Gmail')),
            subtitle: Text(
              context.tr(
                'Sincronización automática al abrir la app. Gestiona el permiso de Gmail aquí.',
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _connectingGmail ? null : _connectGmail,
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: const DesignBadge(label: 'PF', index: 1),
            title: Text(context.tr('Sesión de Google')),
            subtitle: Text(
              session?.user.email ?? context.tr('Cuenta conectada'),
            ),
          ),
        ),
        const SizedBox(height: 30),
        OutlinedButton(
          onPressed: _signingOut ? null : _signOut,
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: Text(context.tr('Cerrar sesión')),
        ),
      ],
    );
  }

  Future<void> _savePreference(Future<void> Function() save) async {
    if (_savingPreference) return;
    setState(() => _savingPreference = true);
    try {
      await save();
    } on Exception {
      if (mounted) {
        _showMessage(context.tr('No se pudo guardar la preferencia.'));
      }
    } finally {
      if (mounted) setState(() => _savingPreference = false);
    }
  }

  Future<void> _connectGmail() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('Conectar Gmail')),
        content: Text(
          context.tr(
            'Google solicitará permiso para leer los correos compatibles. La app no sincroniza si el permiso no está disponible.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Ahora no')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Continuar')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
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
        ids.isEmpty
            ? context.tr('No se encontraron gastos nuevos.')
            : context.tr('Se sincronizaron {count} gastos.', {
                'count': ids.length,
              }),
      );
    } on AppFailure catch (failure) {
      if (mounted) _showMessage(context.tr(failure.message));
    } on Exception {
      if (mounted) {
        _showMessage(context.tr('No se pudo sincronizar con Gmail.'));
      }
    } finally {
      if (mounted) setState(() => _connectingGmail = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
