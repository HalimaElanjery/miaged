import 'package:flutter/material.dart';

import '../theme.dart';

class SizeSelector extends StatelessWidget {
  final String selected;
  const SizeSelector({super.key, required this.selected});

  static const _base = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  @override
  Widget build(BuildContext context) {
    final sizes = [..._base];
    if (selected.isNotEmpty && !sizes.contains(selected)) {
      sizes.add(selected);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'TAILLE DISPONIBLE',
          style: TextStyle(fontSize: 11, letterSpacing: 1.5, color: kGrey),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: sizes.map((s) {
            final active = s == selected;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 52,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? kBlack : Colors.white,
                border: Border.all(color: active ? kBlack : kLine),
              ),
              child: Text(
                s,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                  color: active ? Colors.white : kGrey,
                  decoration: active
                      ? TextDecoration.none
                      : TextDecoration.lineThrough,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
