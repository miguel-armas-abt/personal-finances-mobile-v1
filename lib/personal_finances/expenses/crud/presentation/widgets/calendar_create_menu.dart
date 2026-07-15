import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

class CalendarCreateAction {
  const CalendarCreateAction({
    required this.label,
    required this.icon,
    required this.onSelected,
  });

  final String label;
  final Widget icon;
  final VoidCallback onSelected;
}

class CalendarCreateMenu extends StatefulWidget {
  const CalendarCreateMenu({
    required this.backdrop,
    required this.actions,
    super.key,
  });

  final LayerLink backdrop;
  final List<CalendarCreateAction> actions;

  @override
  State<CalendarCreateMenu> createState() => _CalendarCreateMenuState();
}

class _CalendarCreateMenuState extends State<CalendarCreateMenu> {
  final _anchor = LayerLink();
  final _triggerFocus = FocusNode();
  bool _isOpen = false;

  @override
  void dispose() {
    _triggerFocus.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_isOpen) return;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    final route = RawDialogRoute<CalendarCreateAction>(
      barrierColor: Colors.transparent,
      barrierLabel: context.tr('Cerrar menú de creación'),
      transitionDuration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 360),
      traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          child,
      pageBuilder: (context, animation, secondaryAnimation) =>
          _CalendarCreateOverlay(
            anchor: _anchor,
            backdrop: widget.backdrop,
            animation: animation,
            actions: widget.actions,
          ),
    );

    setState(() => _isOpen = true);
    final selection = await Navigator.of(
      context,
      rootNavigator: true,
    ).push(route);
    await route.completed;
    if (!mounted) return;

    setState(() => _isOpen = false);
    if (selection == null) {
      _triggerFocus.requestFocus();
    } else {
      selection.onSelected();
    }
  }

  @override
  Widget build(BuildContext context) => CompositedTransformTarget(
    link: _anchor,
    child: Opacity(
      opacity: _isOpen ? 0 : 1,
      child: _CalendarCreateToggle(
        label: context.tr('Abrir menú de creación'),
        expanded: false,
        focusNode: _triggerFocus,
        onPressed: _open,
        icon: const Icon(Icons.add),
      ),
    ),
  );
}

class _CalendarCreateOverlay extends StatelessWidget {
  const _CalendarCreateOverlay({
    required this.anchor,
    required this.backdrop,
    required this.animation,
    required this.actions,
  });

  final LayerLink anchor;
  final LayerLink backdrop;
  final Animation<double> animation;
  final List<CalendarCreateAction> actions;

  @override
  Widget build(BuildContext context) {
    final progress = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    const glyphChangeStart = .78;
    const actionShape = StadiumBorder();
    const actionHeight = 48.0;
    final spin = animation.drive(
      CurveTween(
        curve: const Interval(
          0,
          glyphChangeStart,
          curve: Curves.easeInOutCubic,
        ),
      ),
    );
    final glyph = animation.drive(
      CurveTween(
        curve: const Interval(glyphChangeStart, 1, curve: Curves.easeInOut),
      ),
    );
    void close([CalendarCreateAction? selection]) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop(selection);
      }
    }

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      label: context.tr('Acciones de calendario'),
      explicitChildNodes: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CompositedTransformFollower(
                link: backdrop,
                showWhenUnlinked: false,
                targetAnchor: Alignment.bottomLeft,
                followerAnchor: Alignment.bottomLeft,
                child: FadeTransition(
                  opacity: progress,
                  child: const ColoredBox(
                    color: AppTheme.calendarCreateMenuScrim,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: CompositedTransformFollower(
              link: anchor,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomRight,
              followerAnchor: Alignment.bottomRight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (index, action) in actions.indexed) ...[
                    FadeTransition(
                      opacity: progress,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, .2),
                          end: Offset.zero,
                        ).animate(progress),
                        child: FilledButton(
                          autofocus: index == 0,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(actionHeight, actionHeight),
                            padding: EdgeInsets.zero,
                            shape: actionShape,
                          ),
                          onPressed: () => close(action),
                          child: Ink(
                            height: actionHeight,
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            decoration: const ShapeDecoration(
                              color: AppTheme.calendarCreateActionBackground,
                              shape: actionShape,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                action.icon,
                                const SizedBox(width: 8),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    action.label,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  RotationTransition(
                    turns: spin,
                    child: _CalendarCreateToggle(
                      label: context.tr('Cerrar menú de creación'),
                      expanded: true,
                      onPressed: close,
                      icon: Stack(
                        alignment: Alignment.center,
                        children: [
                          FadeTransition(
                            opacity: ReverseAnimation(glyph),
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: 1,
                                end: .86,
                              ).animate(glyph),
                              child: const Icon(Icons.add),
                            ),
                          ),
                          FadeTransition(
                            opacity: glyph,
                            child: ScaleTransition(
                              scale: Tween<double>(
                                begin: .86,
                                end: 1,
                              ).animate(glyph),
                              child: const Icon(Icons.close),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarCreateToggle extends StatelessWidget {
  const _CalendarCreateToggle({
    required this.label,
    required this.expanded,
    required this.onPressed,
    required this.icon,
    this.focusNode,
  });

  final String label;
  final bool expanded;
  final VoidCallback onPressed;
  final Widget icon;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => Semantics(
    expanded: expanded,
    child: FloatingActionButton(
      heroTag: null,
      focusNode: focusNode,
      backgroundColor: AppTheme.expenseAddBackground,
      foregroundColor: Colors.white,
      tooltip: label,
      onPressed: onPressed,
      child: icon,
    ),
  );
}
