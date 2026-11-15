import 'package:flutter/material.dart';
import '../theme/mobile_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [MobileColors.orange, MobileColors.teal],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(size * 0.28),
          boxShadow: [
            BoxShadow(
              color: MobileColors.teal.withAlpha(50),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Icon(
          Icons.diversity_3_rounded,
          color: Colors.white,
          size: size * 0.62,
        ),
      );
}

class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.fontSize = 20});

  final double fontSize;

  @override
  Widget build(BuildContext context) => RichText(
        text: TextSpan(
          text: 'Conecta',
          style: TextStyle(
            color: MobileColors.deepTeal,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
          children: const [
            TextSpan(
              text: '+',
              style: TextStyle(
                color: MobileColors.orange,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      );
}
