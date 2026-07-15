import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:personal_finances_mobile_v1/app/preferences/preferences.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finances_mobile_v1/app/router/app_router.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';
import 'package:personal_finances_mobile_v1/personal_finances/profile/presentation/widgets/profile_avatar.dart';

class PersonalFinancesApp extends ConsumerWidget {
  const PersonalFinancesApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) =>
          Localizations.localeOf(context).languageCode == 'en'
          ? 'Personal Finances'
          : 'Finanzas Personales',
      locale: Locale(ref.watch(preferencesProvider.select((p) => p.language))),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      routerConfig: router,
      builder: (context, child) => DesignHeaderAction(
        action: const ProfileButton(),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
