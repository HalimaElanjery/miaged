import 'package:flutter/material.dart';

import '../theme.dart';

/// Bloc gris qui "brille" : sert de squelette pendant le chargement.
class ShimmerBox extends StatefulWidget {
  final double? width;
  final double? height;
  const ShimmerBox({super.key, this.width, this.height});

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1.5 + 3 * _c.value, 0),
            end: Alignment(-0.5 + 3 * _c.value, 0),
            colors: const [kSoft, Color(0xFFE9E9E9), kSoft],
          ),
        ),
      ),
    );
  }
}
