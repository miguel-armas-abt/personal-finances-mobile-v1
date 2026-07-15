import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/widgets/design_widgets.dart';

class UnsavedChangesGuard<T> extends StatefulWidget {
  const UnsavedChangesGuard({
    required this.hasChanges,
    required this.saving,
    required this.child,
    super.key,
  });

  final bool hasChanges;
  final bool saving;
  final Widget child;

  @override
  State<UnsavedChangesGuard<T>> createState() => _UnsavedChangesGuardState<T>();
}

class _UnsavedChangesGuardState<T> extends State<UnsavedChangesGuard<T>> {
  bool _confirming = false;

  Future<void> _onPop(bool didPop, T? result) async {
    if (didPop || widget.saving || _confirming || !widget.hasChanges) return;

    final route = ModalRoute.of(context);
    _confirming = true;
    FocusScope.of(context).unfocus();
    final discard = await confirmDesignAction(
      context,
      title: context.tr('Descartar cambios'),
      message: context.tr('Se perderán los datos que aún no guardaste.'),
      action: context.tr('Descartar cambios'),
    );
    if (!mounted) return;
    _confirming = false;
    if (discard && !widget.saving && route?.isCurrent == true) {
      Navigator.of(context).pop<T>(result);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<T>(
    canPop: !widget.saving && !widget.hasChanges,
    onPopInvokedWithResult: _onPop,
    child: widget.child,
  );
}
