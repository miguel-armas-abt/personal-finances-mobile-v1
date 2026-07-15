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

const _categoryColors = <CategoryIconColor, ({Color seed, String label})>{
  CategoryIconColor.red: (seed: Color(0xFFEE4845), label: 'Rojo'),
  CategoryIconColor.orange: (seed: Color(0xFFF77729), label: 'Naranja'),
  CategoryIconColor.yellow: (seed: Color(0xFFF1AA12), label: 'Amarillo'),
  CategoryIconColor.green: (seed: Color(0xFF39A84C), label: 'Verde'),
  CategoryIconColor.teal: (seed: Color(0xFF0AA99A), label: 'Turquesa'),
  CategoryIconColor.blue: (seed: Color(0xFF4E84E7), label: 'Azul'),
  CategoryIconColor.purple: (seed: Color(0xFF9A62E9), label: 'Morado'),
  CategoryIconColor.pink: (seed: Color(0xFFEA5894), label: 'Rosa'),
};

final _categoryColorSchemes = {
  for (final brightness in Brightness.values)
    for (final color in _categoryColors.entries)
      (color.key, brightness): ColorScheme.fromSeed(
        brightness: brightness,
        seedColor: color.value.seed,
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        contrastLevel: .5,
      ),
};

const _vividCategoryTones = <CategoryIconColor, (Color, Color)>{
  CategoryIconColor.red: (Color(0xFFC11428), Color(0xFFFF5762)),
  CategoryIconColor.orange: (Color(0xFFB24500), Color(0xFFFF8624)),
  CategoryIconColor.blue: (Color(0xFF174ACA), Color(0xFF719BFF)),
  CategoryIconColor.purple: (Color(0xFF7625CE), Color(0xFFBA7FFF)),
  CategoryIconColor.pink: (Color(0xFFBC1267), Color(0xFFFF63AE)),
};

Color _glyphColor(BuildContext context, CategoryIconColor? color) {
  final theme = Theme.of(context);
  if (_vividCategoryTones[color] case (final light, final dark)) {
    return theme.brightness == Brightness.dark ? dark : light;
  }
  return _categoryColorSchemes[(color, theme.brightness)]?.primary ??
      theme.colorScheme.onSurfaceVariant;
}

class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({required this.name, required this.icon, super.key});

  final String name;
  final CategoryIcon icon;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 36,
    child: _CategoryGlyph(
      name: name,
      icon: _categoryIcons[icon.name]?.icon,
      color: _glyphColor(context, icon.color),
    ),
  );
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
  final CategoryIcon icon;
  final bool enabled;
  final ValueChanged<CategoryIcon> onSelected;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      value: context.tr('{icon}, {color}', {
        'icon': context.tr(
          _categoryIcons[icon.name]?.label ?? 'Usar iniciales',
        ),
        'color': context.tr(
          _categoryColors[icon.color]?.label ?? 'Color automático',
        ),
      }),
      child: IconButton(
        tooltip: context.tr('Elegir ícono'),
        style: IconButton.styleFrom(
          minimumSize: const Size.square(54),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          padding: const EdgeInsets.all(8),
          shape: const RoundedRectangleBorder(
            borderRadius: AppTheme.controlRadius,
          ),
        ),
        onPressed: enabled ? () => _openPicker(context) : null,
        icon: ExcludeSemantics(
          child: _CategoryGlyph(
            name: name,
            icon: _categoryIcons[icon.name]?.icon,
            color: _glyphColor(context, icon.color),
          ),
        ),
      ),
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;
    final choice = await showModalBottomSheet<CategoryIcon>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      sheetAnimationStyle: reduceMotion ? AnimationStyle.noAnimation : null,
      builder: (context) => _CategoryIconSheet(name: name, current: icon),
    );
    if (context.mounted && choice != null) onSelected(choice);
  }
}

class _CategoryIconSheet extends StatefulWidget {
  const _CategoryIconSheet({required this.name, required this.current});

  final String name;
  final CategoryIcon current;

  @override
  State<_CategoryIconSheet> createState() => _CategoryIconSheetState();
}

class _CategoryIconSheetState extends State<_CategoryIconSheet> {
  bool _showColors = false;

  @override
  Widget build(BuildContext context) {
    final current = widget.current;
    final options = _showColors
        ? [
            (
              choice: CategoryIcon(name: current.name),
              label: 'Color automático',
            ),
            for (final option in _categoryColors.entries)
              (
                choice: CategoryIcon(name: current.name, color: option.key),
                label: option.value.label,
              ),
          ]
        : [
            (
              choice: CategoryIcon(color: current.color),
              label: 'Usar iniciales',
            ),
            for (final option in _categoryIcons.entries)
              (
                choice: CategoryIcon(name: option.key, color: current.color),
                label: option.value.label,
              ),
          ];
    return SafeArea(
      top: false,
      child: CustomScrollView(
        key: ValueKey(_showColors),
        shrinkWrap: true,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: IconButton.outlined(
                  tooltip: context.tr(
                    _showColors ? 'Cambiar ícono' : 'Cambiar color',
                  ),
                  visualDensity: VisualDensity.standard,
                  onPressed: () => setState(() => _showColors = !_showColors),
                  icon: Icon(
                    _showColors
                        ? Icons.category_outlined
                        : Icons.palette_outlined,
                    size: 22,
                  ),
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
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                final colors = Theme.of(context).colorScheme;
                final selected = current == option.choice;
                final foreground = _glyphColor(context, option.choice.color);
                return Semantics(
                  selected: selected,
                  child: IconButton.outlined(
                    tooltip: context.tr(option.label),
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(48),
                      visualDensity: VisualDensity.standard,
                      padding: const EdgeInsets.all(4),
                      side: selected
                          ? BorderSide(color: colors.primary, width: 2)
                          : BorderSide(color: colors.outlineVariant),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppTheme.controlRadius,
                      ),
                    ),
                    onPressed: () => Navigator.pop(context, option.choice),
                    icon: ExcludeSemantics(
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _CategoryGlyph(
                              name: widget.name,
                              icon: _categoryIcons[option.choice.name]?.icon,
                              color: foreground,
                            ),
                            if (selected)
                              PositionedDirectional(
                                end: 0,
                                top: 0,
                                child: Icon(
                                  Icons.check,
                                  size: 12,
                                  color: colors.onSurfaceVariant,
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
