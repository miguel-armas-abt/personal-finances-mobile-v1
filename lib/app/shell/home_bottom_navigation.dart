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
          minimum: const EdgeInsets.fromLTRB(24, 10, 24, 12),
          child: Row(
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
    );
  }
}

class _HomeBottomTab extends StatefulWidget {
  const _HomeBottomTab({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final HomeBottomDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_HomeBottomTab> createState() => _HomeBottomTabState();
}

class _HomeBottomTabState extends State<_HomeBottomTab>
    with SingleTickerProviderStateMixin {
  static const _iconSize = 22.0;
  static const _padding = 6.0;
  static const _labelGap = 5.0;
  static const _collapsedWidth = _iconSize + 2 * _padding;
  static final _duration =
      AppTheme.bottomNavigationExpansionDuration +
      AppTheme.bottomNavigationLabelDuration;
  static final _expansionEnd =
      AppTheme.bottomNavigationExpansionDuration.inMilliseconds /
      _duration.inMilliseconds;
  static final _expansion = Interval(
    0,
    _expansionEnd,
    curve: Curves.easeInOutCubic,
  );
  static final _labelFade = Interval(_expansionEnd, 1, curve: Curves.easeInOut);

  late final AnimationController _selection;
  var _reduceMotion = false;
  double get _end => widget.selected ? 1 : 0;

  @override
  void initState() {
    super.initState();
    _selection = AnimationController(
      vsync: this,
      duration: _duration,
      value: _end,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) _selection.value = _end;
  }

  @override
  void didUpdateWidget(covariant _HomeBottomTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected == oldWidget.selected) return;
    if (_reduceMotion) {
      _selection.value = _end;
    } else if (widget.selected) {
      _selection.forward();
    } else {
      _selection.reverse();
    }
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final destination = widget.destination;
    final labelStyle = DefaultTextStyle.of(context).style.copyWith(
      inherit: false,
      color:
          destination.selectedBackground == AppTheme.calendarSelectionBackground
          ? AppTheme.calendarArtText
          : colors.onPrimary,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    );
    final labelMetrics = TextPainter(
      text: TextSpan(text: destination.label, style: labelStyle),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final preferredWidth = _collapsedWidth + _labelGap + labelMetrics.width;
    labelMetrics.dispose();

    return Semantics(
      selected: widget.selected,
      button: true,
      label: destination.label,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: InkWell(
          borderRadius: AppTheme.controlRadius,
          onTap: widget.onTap,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 48,
              child: Center(
                child: LayoutBuilder(
                  builder: (context, constraints) => AnimatedBuilder(
                    animation: _selection,
                    builder: (context, child) => _buildPill(
                      colors,
                      constraints.constrainWidth(preferredWidth),
                      child!,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: _labelGap,
                      ),
                      child: Text(
                        destination.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: labelStyle,
                      ),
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

  Widget _buildPill(ColorScheme colors, double expandedWidth, Widget label) {
    final destination = widget.destination;
    final progress = _expansion.transform(_selection.value);
    final opacity = _labelFade.transform(_selection.value);
    return Ink(
      width: _collapsedWidth + (expandedWidth - _collapsedWidth) * progress,
      height: AppTheme.calendarPillHeight,
      padding: const EdgeInsets.symmetric(horizontal: _padding),
      decoration: BoxDecoration(
        color: Color.lerp(
          colors.onSurfaceVariant.withValues(
            alpha: AppTheme.bottomNavigationInactiveFillOpacity,
          ),
          destination.selectedBackground,
          progress,
        ),
        borderRadius: AppTheme.controlRadius,
      ),
      child: Row(
        children: [
          Icon(
            destination.icon,
            size: _iconSize,
            color: Color.lerp(
              colors.onSurfaceVariant,
              destination.selectedIconColor,
              progress,
            ),
          ),
          if (opacity > 0 && expandedWidth > _collapsedWidth + _labelGap)
            Expanded(
              child: Opacity(opacity: opacity, child: label),
            ),
        ],
      ),
    );
  }
}
