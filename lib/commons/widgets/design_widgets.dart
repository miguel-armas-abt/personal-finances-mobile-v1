import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';

Future<({T? value})?> showDesignOptions<T>(
  BuildContext context, {
  required String title,
  required Map<T?, String> options,
  required T? value,
  String? fallback,
  Widget? footer,
}) {
  FocusScope.of(context).unfocus();
  return showModalBottomSheet<({T? value})>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : null,
    builder: (context) => DesignOptionSheet<T>(
      title: title,
      options: options,
      value: value,
      fallback: fallback,
      footer: footer,
    ),
  );
}

class DesignOptionSheet<T> extends StatelessWidget {
  const DesignOptionSheet({
    required this.title,
    required this.options,
    required this.value,
    this.fallback,
    this.footer,
    super.key,
  });

  final String title;
  final Map<T?, String> options;
  final T? value;
  final String? fallback;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final current = options.containsKey(value)
        ? (value: value)
        : value == null
        ? options.entries
              .where((option) => option.value == fallback)
              .map((option) => (value: option.key))
              .firstOrNull
        : null;
    final entries = options.entries.toList(growable: false);
    return SafeArea(
      top: false,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shrinkWrap: true,
        itemCount: options.length + 1 + (footer == null ? 0 : 1),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Semantics(
                header: true,
                child: Text(title, style: AppTheme.sheetTitleStyle(context)),
              ),
            );
          }
          if (index > options.length) return footer!;
          final option = entries[index - 1];
          final selected = current != null && option.key == current.value;
          return ListTile(
            selected: selected,
            title: Text(option.value),
            trailing: selected ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, (value: option.key)),
          );
        },
      ),
    );
  }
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
    this.showLabel = false,
    super.key,
  });

  final String title;
  final Map<T?, String> options;
  final T? value;
  final ValueChanged<T?> onSelected;
  final String? fallback;
  final bool enabled;
  final bool displayAsDefault;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final fallback = this.fallback ?? context.tr('Sin definir');
    final theme = Theme.of(context);
    final label = Text(
      options[value] ?? fallback,
      style: displayAsDefault || (value == null && !options.containsKey(value))
          ? const TextStyle(fontWeight: FontWeight.normal)
          : null,
    );
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        foregroundColor: theme.colorScheme.onSurface,
        shape: const RoundedRectangleBorder(
          borderRadius: AppTheme.controlRadius,
        ),
      ),
      onPressed: !enabled
          ? null
          : () async {
              final choice = await showDesignOptions<T>(
                context,
                title: title,
                options: options,
                value: value,
                fallback: fallback,
              );
              if (context.mounted && choice != null) onSelected(choice.value);
            },
      child: Row(
        children: [
          Expanded(
            child: showLabel
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.labelSmall),
                      label,
                    ],
                  )
                : label,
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

class DesignSummaryCard extends StatelessWidget {
  const DesignSummaryCard({required this.child, super.key});

  static const foreground = AppTheme.calendarArtText;

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: AppTheme.calendarHeaderGradient,
      borderRadius: AppTheme.cardRadius,
    ),
    child: Padding(padding: const EdgeInsets.all(18), child: child),
  );
}

class DesignPage extends StatelessWidget {
  const DesignPage({
    this.title,
    required this.child,
    this.actions = const [],
    super.key,
  });

  final String? title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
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
        title: title == null ? null : Text(title!),
        actions: actions,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: 8),
          child: back,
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
    this.icon = Icons.check,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool inProgress;
  final IconData icon;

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
          : Icon(icon),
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
  String? message,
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
        content: message == null ? null : Text(message),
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
