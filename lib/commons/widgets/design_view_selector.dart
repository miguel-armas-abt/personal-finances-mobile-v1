import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

class DesignViewSelector<T> extends StatelessWidget {
  const DesignViewSelector({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T>? onSelected;

  static const _trackInset = 4.0;
  static const _itemGap = 4.0;
  static const _itemPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final locale = Localizations.localeOf(context);
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final duration = reduceMotion
        ? Duration.zero
        : AppTheme.viewSelectorTransitionDuration;
    final track = theme.brightness == Brightness.dark
        ? AppTheme.viewSelectorTrackDark
        : AppTheme.viewSelectorTrackLight;
    final labelStyle =
        (theme.textTheme.labelLarge ?? const TextStyle(fontSize: 14)).copyWith(
          fontWeight: FontWeight.w700,
        );
    final textWidths = options.values.map(
      (label) => TextPainter.computeWidth(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: direction,
        textScaler: textScaler,
        locale: locale,
      ),
    );
    final longest = textWidths.fold(
      0.0,
      (longest, width) => width > longest ? width : longest,
    );
    final horizontalWidth =
        (longest + _itemPadding.horizontal) * options.length +
        (_itemGap * (options.length - 1)) +
        (2 * _trackInset);

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth >= horizontalWidth;
        final select = onSelected;
        final segments = [
          for (final MapEntry(key: value, value: label) in options.entries)
            _segment(
              label: label,
              labelStyle: labelStyle,
              colors: colors,
              duration: duration,
              active: value == selected,
              select: select == null
                  ? null
                  : () {
                      if (value != selected) select(value);
                    },
            ),
        ];
        return DecoratedBox(
          decoration: BoxDecoration(
            color: track,
            borderRadius: AppTheme.viewSelectorTrackRadius,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_trackInset),
            child: horizontal
                ? Row(
                    spacing: _itemGap,
                    children: [
                      for (final segment in segments) Expanded(child: segment),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: _itemGap,
                    children: segments,
                  ),
          ),
        );
      },
    );
  }

  Widget _segment({
    required String label,
    required TextStyle labelStyle,
    required ColorScheme colors,
    required Duration duration,
    required bool active,
    required VoidCallback? select,
  }) {
    final foreground = active ? Colors.white : colors.onSurface;
    return MergeSemantics(
      child: Semantics(
        selected: active,
        inMutuallyExclusiveGroup: true,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: AnimatedPadding(
                duration: duration,
                curve: Curves.easeOut,
                padding: active ? EdgeInsets.zero : const EdgeInsets.all(2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: active ? AppTheme.viewSelectorSelection : null,
                    borderRadius: AppTheme.viewSelectorItemRadius,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: select,
              style: ButtonStyle(
                animationDuration: Duration.zero,
                minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
                padding: const WidgetStatePropertyAll(_itemPadding),
                visualDensity: VisualDensity.standard,
                tapTargetSize: MaterialTapTargetSize.padded,
                splashFactory: NoSplash.splashFactory,
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? foreground.withValues(alpha: .65)
                      : foreground,
                ),
                side: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.focused)
                      ? BorderSide(color: foreground, width: 2)
                      : BorderSide.none,
                ),
                overlayColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.pressed)) {
                    return (active ? Colors.black : foreground).withValues(
                      alpha: .10,
                    );
                  }
                  if (states.contains(WidgetState.hovered)) {
                    return (active ? Colors.black : foreground).withValues(
                      alpha: .06,
                    );
                  }
                  return Colors.transparent;
                }),
                shape: const WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: AppTheme.viewSelectorItemRadius,
                  ),
                ),
                textStyle: WidgetStatePropertyAll(
                  labelStyle.copyWith(
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              child: Text(label, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
