import 'package:flutter/material.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/commons/theme/app_theme.dart';
import 'package:personal_finances_mobile_v1/personal_finances/expenses/categories/model/expense_category.dart';

const _categoryIcons = <String, ({IconData icon, String label})>{
  'food': (icon: Icons.restaurant_outlined, label: 'Comida'),
  'groceries': (
    icon: Icons.shopping_basket_outlined,
    label: 'Compras del hogar',
  ),
  'transport': (icon: Icons.directions_bus_outlined, label: 'Transporte'),
  'home': (icon: Icons.home_outlined, label: 'Hogar'),
  'health': (icon: Icons.favorite_border, label: 'Salud'),
  'shopping': (icon: Icons.shopping_bag_outlined, label: 'Compras'),
  'education': (icon: Icons.school_outlined, label: 'Educación'),
  'travel': (icon: Icons.flight_outlined, label: 'Viajes'),
  'entertainment': (icon: Icons.movie_outlined, label: 'Ocio'),
  'savings': (icon: Icons.savings_outlined, label: 'Ahorro'),
  'coffee': (icon: Icons.coffee_outlined, label: 'Café'),
  'gift': (icon: Icons.card_giftcard_outlined, label: 'Regalos'),
  'pets': (icon: Icons.pets_outlined, label: 'Mascotas'),
  'sports': (icon: Icons.sports_soccer_outlined, label: 'Deporte'),
  'utilities': (icon: Icons.bolt_outlined, label: 'Servicios'),
  'fuel': (icon: Icons.local_gas_station_outlined, label: 'Combustible'),
  'car': (icon: Icons.directions_car_outlined, label: 'Auto'),
  'music': (icon: Icons.music_note_outlined, label: 'Música'),
  'books': (icon: Icons.menu_book_outlined, label: 'Libros'),
  'clothing': (icon: Icons.checkroom_outlined, label: 'Ropa'),
  'wellness': (icon: Icons.spa_outlined, label: 'Bienestar'),
  'tech': (icon: Icons.devices_outlined, label: 'Tecnología'),
};

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({required this.name, required this.icon, super.key});

  final String name;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = theme.brightness == Brightness.dark
        ? AppTheme.categoryAvatarDark
        : AppTheme.categoryAvatarLight;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: AppTheme.controlRadius,
      ),
      child: SizedBox.square(
        dimension: 36,
        child: _CategoryGlyph(
          name: name,
          icon: _categoryIcons[icon]?.icon,
          color: tone.foreground,
        ),
      ),
    );
  }
}

class CategoryIconPicker extends StatelessWidget {
  const CategoryIconPicker({
    required this.name,
    required this.icon,
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  final String name;
  final String? icon;
  final bool enabled;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      value: context.tr(_categoryIcons[icon]?.label ?? 'Usar iniciales'),
      child: IconButton.outlined(
        tooltip: context.tr('Elegir ícono'),
        style: IconButton.styleFrom(
          minimumSize: const Size.square(54),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          padding: const EdgeInsets.all(8),
          side: BorderSide(color: colors.outlineVariant),
          shape: const RoundedRectangleBorder(
            borderRadius: AppTheme.controlRadius,
          ),
        ),
        onPressed: enabled ? () => _openPicker(context) : null,
        icon: ExcludeSemantics(
          child: CategoryAvatar(name: name, icon: icon),
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final choice = await showModalBottomSheet<({String? icon})>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      sheetAnimationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
      builder: (context) => _CategoryIconSheet(name: name, current: icon),
    );
    if (context.mounted && choice != null) onSelected(choice.icon);
  }
}

class _CategoryIconSheet extends StatelessWidget {
  const _CategoryIconSheet({required this.name, required this.current});

  final String name;
  final String? current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final options = _categoryIcons.entries.toList(growable: false);
    return SafeArea(
      top: false,
      child: CustomScrollView(
        shrinkWrap: true,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Semantics(
                header: true,
                child: Text(
                  context.tr('Elegir ícono'),
                  style: AppTheme.sheetTitleStyle(context),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 64,
                mainAxisExtent: 52,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: options.length + 1,
              itemBuilder: (context, index) {
                final option = index == 0 ? null : options[index - 1];
                final selected = current == option?.key;
                final foreground = selected
                    ? colors.onPrimaryContainer
                    : colors.onSurfaceVariant;
                return Semantics(
                  selected: selected,
                  child: IconButton.outlined(
                    tooltip: context.tr(
                      option?.value.label ?? 'Usar iniciales',
                    ),
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(48),
                      visualDensity: VisualDensity.standard,
                      padding: const EdgeInsets.all(4),
                      backgroundColor: selected
                          ? colors.primaryContainer
                          : null,
                      side: selected
                          ? BorderSide(color: colors.primary, width: 2)
                          : BorderSide(color: colors.outlineVariant),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppTheme.controlRadius,
                      ),
                    ),
                    onPressed: () =>
                        Navigator.pop(context, (icon: option?.key)),
                    icon: ExcludeSemantics(
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _CategoryGlyph(
                              name: name,
                              icon: option?.value.icon,
                              color: foreground,
                            ),
                            if (selected)
                              PositionedDirectional(
                                end: 0,
                                top: 0,
                                child: Icon(
                                  Icons.check,
                                  size: 12,
                                  color: foreground,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryGlyph extends StatelessWidget {
  const _CategoryGlyph({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final initials = normalizeCategoryName(name).characters.take(2).toString();
    return Center(
      child: icon != null || initials.isEmpty
          ? Icon(icon ?? Icons.category_outlined, size: 20, color: color)
          : SizedBox.square(
              dimension: 28,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  initials,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: color),
                ),
              ),
            ),
    );
  }
}
