import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

class DesignDropdownPlaceholder extends StatelessWidget {
  const DesignDropdownPlaceholder(this.label, {this.maxLines, super.key});

  final String label;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(fontWeight: FontWeight.normal),
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );
}

class DesignOptionPicker<T> extends StatelessWidget {
  const DesignOptionPicker({
    required this.title,
    required this.options,
    required this.value,
    required this.onSelected,
    this.fallback,
    this.enabled = true,
    this.displayAsDefault = false,
    super.key,
  });

  final String title;
  final Map<T?, String> options;
  final T? value;
  final ValueChanged<T?> onSelected;
  final String? fallback;
  final bool enabled;
  final bool displayAsDefault;

  @override
  Widget build(BuildContext context) {
    final fallback = this.fallback ?? context.tr('Sin definir');
    final colors = Theme.of(context).colorScheme;
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        foregroundColor: colors.onSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppTheme.controlRadius,
        ),
      ),
      onPressed: !enabled
          ? null
          : () async {
              FocusScope.of(context).unfocus();
              final choice = await showModalBottomSheet<({T? value})>(
                context: context,
                useSafeArea: true,
                isScrollControlled: true,
                showDragHandle: true,
                sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
                    ? AnimationStyle.noAnimation
                    : null,
                builder: (context) => SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                          child: Text(
                            title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        for (final option in options.entries)
                          ListTile(
                            selected:
                                option.key == value ||
                                (value == null && option.value == fallback),
                            title: Text(option.value),
                            trailing:
                                option.key == value ||
                                    (value == null && option.value == fallback)
                                ? const Icon(Icons.check)
                                : null,
                            onTap: () =>
                                Navigator.pop(context, (value: option.key)),
                          ),
                      ],
                    ),
                  ),
                ),
              );
              if (context.mounted && choice != null) onSelected(choice.value);
            },
      child: Row(
        children: [
          Expanded(
            child: Text(
              options[value] ?? fallback,
              style:
                  displayAsDefault ||
                      (value == null &&
                          (options[value] == null ||
                              options[value] == fallback))
                  ? const TextStyle(fontWeight: FontWeight.normal)
                  : null,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.keyboard_arrow_down, size: 18),
        ],
      ),
    );
  }
}

class DesignGradientHeader extends StatelessWidget {
  const DesignGradientHeader({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: ClipRRect(
      borderRadius: AppTheme.calendarHeaderBorderRadius,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppTheme.calendarHeaderGradient,
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: AppTheme.calendarHeaderFade,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(bottom: false, child: child),
          ),
        ),
      ),
    ),
  );
}

class DesignHeaderAction extends InheritedWidget {
  const DesignHeaderAction({
    required this.action,
    required super.child,
    super.key,
  });

  final Widget action;

  static Widget? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DesignHeaderAction>()?.action;

  @override
  bool updateShouldNotify(DesignHeaderAction oldWidget) =>
      action != oldWidget.action;
}

class DesignPage extends StatelessWidget {
  const DesignPage({
    required this.title,
    required this.child,
    this.actions = const [],
    this.leadingAccessory,
    super.key,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? leadingAccessory;

  @override
  Widget build(BuildContext context) {
    final accessory = leadingAccessory ?? DesignHeaderAction.maybeOf(context);
    final back = IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.maybePop(context),
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      icon: const Icon(Icons.chevron_left),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
        leadingWidth: accessory == null ? 56 : 104,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: Row(
            children: [
              if (accessory != null)
                SizedBox.square(dimension: 48, child: accessory),
              Expanded(child: back),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: child,
          ),
        ),
      ),
    );
  }
}

class DesignNotice extends StatelessWidget {
  const DesignNotice({
    required this.title,
    required this.message,
    this.color = AppTheme.sky,
    this.ink = AppTheme.blue,
    super.key,
  });

  final String title;
  final String message;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: color, borderRadius: AppTheme.cardRadius),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: ink),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ink),
          ),
        ],
      ),
    ),
  );
}

class DesignBadge extends StatelessWidget {
  const DesignBadge({required this.label, this.index = 0, super.key});

  final String label;
  final int index;

  @override
  Widget build(BuildContext context) {
    const accents = [
      (AppTheme.mint, AppTheme.green),
      (AppTheme.lavender, AppTheme.primary),
      (AppTheme.sky, AppTheme.blue),
      (AppTheme.sand, AppTheme.amber),
      (AppTheme.pink, AppTheme.red),
    ];
    final (surface, ink) = accents[index % accents.length];
    return ExcludeSemantics(
      child: Container(
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: ink,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class DesignConfirmButton extends StatelessWidget {
  const DesignConfirmButton({
    required this.label,
    required this.onPressed,
    this.inProgress = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool inProgress;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
    child: IconButton.filled(
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(56),
        shape: const CircleBorder(),
        foregroundColor: Colors.white,
      ),
      onPressed: inProgress ? null : onPressed,
      icon: inProgress
          ? const SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.check),
    ),
  );
}

class DesignDeleteButton extends StatelessWidget {
  const DesignDeleteButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: IconButton(
      tooltip: label,
      color: Theme.of(context).colorScheme.error,
      onPressed: onPressed,
      icon: const Icon(Icons.delete_outline),
    ),
  );
}

Future<bool> confirmDesignDeletion(
  BuildContext context, {
  required String title,
  required String subject,
}) => confirmDesignAction(
  context,
  title: title,
  message: subject,
  action: context.tr('Eliminar'),
);

Future<bool> confirmDesignAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      animationStyle:
          MediaQuery.disableAnimationsOf(context) ||
              MediaQuery.accessibleNavigationOf(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (context) => AlertDialog(
        scrollable: true,
        shape: const RoundedRectangleBorder(borderRadius: AppTheme.cardRadius),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancelar')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
