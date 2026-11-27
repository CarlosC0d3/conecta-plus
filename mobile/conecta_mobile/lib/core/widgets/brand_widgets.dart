import 'package:flutter/material.dart';
import '../theme/mobile_theme.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Conecta+', image: true,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox.square(dimension: size,
            child: OverflowBox(maxWidth: size * 1.6, maxHeight: size * 1.6,
              child: Image.asset('assets/design/logo-oficial.png', width: size * 1.6, height: size * 1.6, fit: BoxFit.contain, excludeFromSemantics: true),
            ),
          ),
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
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
          children: [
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
