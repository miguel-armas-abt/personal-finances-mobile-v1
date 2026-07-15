import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

typedef HomeBottomDestination = ({
  String label,
  IconData icon,
  Color selectedBackground,
  Color selectedIconColor,
});

class HomeBottomNavigation extends StatelessWidget {
  const HomeBottomNavigation({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<HomeBottomDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: const BoxDecoration(
          gradient: AppTheme.glassNavigationGradient,
          border: Border(top: BorderSide(color: AppTheme.glassBorder)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppTheme.financeItemSpacing,
              children: [
                for (final (index, destination) in destinations.indexed)
                  Expanded(
                    child: _HomeBottomTab(
                      destination: destination,
                      selected: selectedIndex == index,
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeBottomTab extends StatelessWidget {
  const _HomeBottomTab({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final HomeBottomDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final foreground = selected
        ? AppTheme.calendarArtText
        : AppTheme.nightMuted;
    final iconColor = selected ? destination.selectedIconColor : foreground;
    final background = selected
        ? destination.selectedBackground
        : foreground.withValues(
            alpha: AppTheme.bottomNavigationInactiveFillOpacity,
          );

    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : AppTheme.bottomNavigationSelectionDuration,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppTheme.controlRadius,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: AppTheme.controlRadius,
              splashFactory: NoSplash.splashFactory,
              overlayColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.focused)) {
                  return foreground.withValues(alpha: .16);
                }
                if (states.contains(WidgetState.pressed)) {
                  return foreground.withValues(alpha: .08);
                }
                if (states.contains(WidgetState.hovered)) {
                  return foreground.withValues(alpha: .06);
                }
                return null;
              }),
              onTap: onTap,
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(destination.icon, size: 24, color: iconColor),
                        const SizedBox(height: 3),
                        Text(
                          destination.label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: foreground,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
