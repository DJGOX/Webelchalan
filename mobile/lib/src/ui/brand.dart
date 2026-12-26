import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../restaurant.dart';

/// The rooster of the restaurant's logo.
class Rooster extends StatelessWidget {
  const Rooster({super.key});

  @override
  Widget build(BuildContext context) => ClipOval(
    child: Image.asset(
      'assets/brand/rooster.webp',
      width: 132,
      height: 132,
      excludeFromSemantics: true,
    ),
  );
}

/// Tapping it goes home from any screen.
class HomeLogo extends StatelessWidget {
  const HomeLogo({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: Restaurant.name,
    excludeSemantics: true,
    child: InkWell(
      onTap: () => context.go('/'),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Image.asset('assets/brand/logo.webp', height: 58),
      ),
    ),
  );
}
