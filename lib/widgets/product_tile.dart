import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import 'clothing_image.dart';

class ProductTile extends StatelessWidget {
  final Clothing clothing;
  final VoidCallback onTap;
  const ProductTile({super.key, required this.clothing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: Colors.transparent,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Hero(
                    tag: 'img-${clothing.id}',
                    child: Container(
                      color: kSoft,
                      padding: const EdgeInsets.all(12),
                      child: ClothingImage(
                        clothing: clothing,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                if (clothing.category.isNotEmpty)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      child: Text(
                        clothing.category.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            clothing.brand.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 1.5,
              color: kGrey,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            clothing.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${clothing.price.toStringAsFixed(2)} €',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Taille ${clothing.size}',
                style: const TextStyle(fontSize: 11, color: kGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
