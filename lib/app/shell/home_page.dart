import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/controllers/movement_revision.dart';
import 'package:personal_finances_mobile_v1/personal_finances/loans/presentation/pages/loans_page.dart';
import 'package:personal_finances_mobile_v1/app/shell/home_bottom_navigation.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/widgets/profile_avatar.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/commons/errors/app_failure.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/app/dependencies.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_state.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/controllers/categories_controller.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/presentation/pages/categories_page.dart';
import 'package:personal_finances_mobile_v1/personal_finances/movements/presentation/pages/calendar_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with WidgetsBindingObserver {
  final _createMenuBackdrop = LayerLink();
  int _selected = 1;
  bool _loansVisited = false;
  DateTime? _lastAutoSyncAt;
  Future<void>? _autoSyncFuture;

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
    if (state == AppLifecycleState.resumed) {
      ref.read(categoriesControllerProvider.notifier).refreshExpiredBudgets();
      _scheduleAutoSync();
    }
  }

  @override
  Widget build(BuildContext context) {
    final destinations = [
      (
        label: context.tr('Presupuesto'),
        icon: Icons.account_balance_wallet_outlined,
        page: CategoriesPage(
          createMenuBackdrop: _createMenuBackdrop,
          headerLeading: const ProfileButton(),
        ),
      ),
      (
        label: context.tr('Calendario'),
        icon: Icons.calendar_month_outlined,
        page: CalendarPage(
          key: ValueKey(
            ref.watch(preferencesProvider.select((p) => p.timeZone)),
          ),
          createMenuBackdrop: _createMenuBackdrop,
          headerLeading: const ProfileButton(),
        ),
      ),
      (
        label: context.tr('Préstamos'),
        icon: Icons.handshake_outlined,
        page: _loansVisited
            ? const LoansPage(headerLeading: ProfileButton())
            : const SizedBox.shrink(),
      ),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 720;

    return Scaffold(
      body: CompositedTransformTarget(
        link: _createMenuBackdrop,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              if (wide)
                NavigationRail(
                  selectedIndex: _selected,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.selected,
                  indicatorColor: AppTheme.calendarSelectionBackground,
                  selectedIconTheme: const IconThemeData(
                    color: AppTheme.calendarSelectionIcon,
                  ),
                  destinations: [
                    for (final destination in destinations)
                      NavigationRailDestination(
                        icon: Icon(destination.icon),
                        label: Text(destination.label),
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
                        for (final destination in destinations)
                          destination.page,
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
                for (final destination in destinations)
                  (
                    label: destination.label,
                    icon: destination.icon,
                    selectedBackground: AppTheme.calendarSelectionBackground,
                    selectedIconColor: AppTheme.calendarSelectionIcon,
                  ),
              ],
              selectedIndex: _selected,
              onSelected: _select,
            ),
    );
  }

  void _select(int index) => setState(() {
    _selected = index;
    if (index == 2) _loansVisited = true;
  });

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
    final owner = ref.read(authControllerProvider).session?.user.id;
    bool isActive() =>
        mounted &&
        ref.read(authControllerProvider).session?.user.id == owner &&
        ref.read(authControllerProvider).status == AuthStatus.authenticated;
    try {
      await ref
          .read(movementSyncServiceProvider)
          .syncIfGmailAuthorized(
            isActive: isActive,
            onImportFinished: () =>
                ref.read(movementRevisionProvider.notifier).increment(),
          );
    } on AppFailure catch (failure) {
      if (isActive()) _showMessage(failure.message);
    } on Exception {
      if (isActive()) {
        _showMessage(
          'No se pudo completar la sincronización automática de Gmail.',
        );
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr(message))));
  }
}
