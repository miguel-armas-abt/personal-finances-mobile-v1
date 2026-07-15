import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_finances_mobile_v1/app/router/app_routes.dart';
import 'package:personal_finances_mobile_v1/commons/l10n/app_strings.dart';
import 'package:personal_finances_mobile_v1/personal_finances/auth/session/presentation/controllers/auth_controller.dart';

class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({this.radius = 18, super.key});

  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(
      authControllerProvider.select((state) => state.session?.user),
    );
    final photoUri = Uri.tryParse(user?.pictureUrl?.trim() ?? '');
    final photo =
        photoUri != null &&
            (photoUri.scheme == 'https' || photoUri.scheme == 'http') &&
            photoUri.host.isNotEmpty
        ? NetworkImage(photoUri.toString())
        : null;
    final names = (user?.fullName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((name) => name.isNotEmpty);
    final initials = names.isEmpty
        ? ''
        : [
            names.first.characters.first,
            if (names.length > 1) names.last.characters.first,
          ].join().toUpperCase();
    final colors = Theme.of(context).colorScheme;

    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.onPrimaryContainer,
      foregroundImage: photo,
      onForegroundImageError: photo == null ? null : (_, _) {},
      child: initials.isEmpty
          ? Icon(Icons.person_outline, size: radius)
          : Text(
              initials,
              style: TextStyle(
                fontSize: radius * .8,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
  }
}

class ProfileButton extends StatelessWidget {
  const ProfileButton({this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.tr('Perfil'),
    style: IconButton.styleFrom(minimumSize: const Size.square(48)),
    onPressed: onPressed ?? () => context.push(AppRoutes.profile),
    icon: const ProfileAvatar(),
  );
}
