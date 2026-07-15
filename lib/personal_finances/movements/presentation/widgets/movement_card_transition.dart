import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

class MovementCardTransition extends StatelessWidget {
  const MovementCardTransition({
    required this.closedColor,
    required this.closedBuilder,
    required this.pageBuilder,
    this.routeSettings,
    this.onOpenWithoutExpansion,
    super.key,
  });

  final Color closedColor;
  final CloseContainerBuilder closedBuilder;
  final WidgetBuilder pageBuilder;
  final RouteSettings? routeSettings;
  final VoidCallback? onOpenWithoutExpansion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shape =
        theme.cardTheme.shape ??
        const RoundedRectangleBorder(borderRadius: AppTheme.cardRadius);
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    if (reduceMotion) {
      return Material(
        color: closedColor,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: closedBuilder(
          context,
          onOpenWithoutExpansion ??
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: pageBuilder,
                  settings: routeSettings,
                ),
              ),
        ),
      );
    }

    return OpenContainer<void>(
      tappable: false,
      closedColor: closedColor,
      openColor: theme.scaffoldBackgroundColor,
      closedElevation: 0,
      openElevation: 0,
      closedShape: shape,
      routeSettings: routeSettings,
      closedBuilder: closedBuilder,
      openBuilder: (context, close) => pageBuilder(context),
    );
  }
}
