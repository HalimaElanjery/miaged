import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import 'clothing_image.dart';
import 'favorite_button.dart';

class ProductTile extends StatefulWidget {
  final String login;
  final Clothing clothing;
  final VoidCallback onTap;
  final bool containImage;
  const ProductTile({
    super.key,
    required this.login,
    required this.clothing,
    required this.onTap,
    this.containImage = false,
  });

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.clothing;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: 'img-${c.id}',
                      child: ClipRect(
                        child: Container(
                          color: kSoft,
                          child: AnimatedScale(
                            scale: _hover ? 1.07 : 1.0,
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOut,
                            child: ClothingImage(
                              clothing: c,
                              width: double.infinity,
                              height: double.infinity,
                              fit: widget.containImage ? BoxFit.contain : BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (c.category.isNotEmpty)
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
                          c.category.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: FavoriteButton(
                      login: widget.login,
                      clothingId: c.id,
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    left: 0,
                    right: 0,
                    bottom: _hover ? 0 : -40,
                    height: 36,
                    child: Container(
                      color: kBlack.withValues(alpha: .94),
                      alignment: Alignment.center,
                      child: const Text(
                        'VOIR LE DÉTAIL',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              c.brand.toUpperCase(),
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
              c.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${c.price.toStringAsFixed(2)} €',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Taille ${c.size}',
                  style: const TextStyle(fontSize: 11, color: kGrey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
