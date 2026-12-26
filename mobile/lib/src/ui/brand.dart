import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../language.dart';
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

/// The flag of the language in use: Peru for Spanish, United States for English.
class LanguageFlag extends StatelessWidget {
  const LanguageFlag(this.language, {super.key});

  final AppLanguage language;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: CustomPaint(
      size: const Size(30, 20),
      painter: language == AppLanguage.es ? const _PeruPainter() : const _UsaPainter(),
    ),
  );
}

class _PeruPainter extends CustomPainter {
  const _PeruPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = const Color(0xFFD91023);
    final third = size.width / 3;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = Colors.white)
      ..drawRect(Rect.fromLTWH(0, 0, third, size.height), red)
      ..drawRect(Rect.fromLTWH(third * 2, 0, third, size.height), red);
  }

  @override
  bool shouldRepaint(_PeruPainter old) => false;
}

class _UsaPainter extends CustomPainter {
  const _UsaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final red = Paint()..color = const Color(0xFFB31942);
    final stripe = size.height / 13;
    final union = Size(size.width * 0.42, stripe * 7);
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    for (var i = 0; i < 13; i += 2) {
      canvas.drawRect(Rect.fromLTWH(0, stripe * i, size.width, stripe), red);
    }
    canvas.drawRect(Offset.zero & union, Paint()..color = const Color(0xFF0A3161));
    // Fifty stars would be a blur at this size: nine rows of five and six dots.
    final star = Paint()..color = Colors.white;
    for (var row = 0; row < 9; row++) {
      for (var col = row.isEven ? 1 : 2; col < 12; col += 2) {
        canvas.drawCircle(
          Offset(union.width * col / 12, union.height * (row + 1) / 10),
          0.42,
          star,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_UsaPainter old) => false;
}
