import 'package:material_ui/material_ui.dart';

/// Three stars, [stars] of them filled.
class StarMeter extends StatelessWidget {
  const StarMeter({required this.stars, this.size = 56, super.key});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++)
          Icon(
            i <= stars ? Icons.star_rounded : Icons.star_border_rounded,
            size: size,
            color: const Color(0xFFFFB300),
          ),
      ],
    );
  }
}
