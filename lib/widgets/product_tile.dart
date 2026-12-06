import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import 'clothing_image.dart';
import 'favorite_button.dart';

class ProductTile extends StatefulWidget {
  final String login;
  final Clothing clothing;
  final VoidCallback onTap;
  final bool isNew;
  final String? hoverImageUrl;
  final bool containImage;

  const ProductTile({
    super.key,
    required this.login,
    required this.clothing,
    required this.onTap,
    this.isNew = false,
    this.hoverImageUrl,
    this.containImage = false,
  });

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.clothing;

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
            AspectRatio(
              aspectRatio: 3 / 4,
              child: Hero(
                tag: 'img-${item.id}',
                child: ClipRect(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hover ? 1.035 : 1,
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        child: ClothingImage(
                          clothing: item,
                          width: double.infinity,
                          height: double.infinity,
                          fit: widget.containImage ? BoxFit.contain : BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                      if (widget.hoverImageUrl?.isNotEmpty ?? false)
                        AnimatedOpacity(
                          opacity: _hover ? 1 : 0,
                          duration: const Duration(milliseconds: 280),
                          child: Image.network(
                            widget.hoverImageUrl!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                        ),
                      if (widget.isNew)
                        const Positioned(
                          top: 12,
                          left: 12,
                          child: _ProductLabel(text: 'NOUVEAU', featured: true),
                        )
                      else if (item.category.isNotEmpty)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: _ProductLabel(text: item.category.toUpperCase()),
                        ),
                      Positioned(
                        top: 7,
                        right: 7,
                        child: FavoriteButton(
                          login: widget.login,
                          clothingId: item.id,
                        ),
                      ),
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOut,
                        left: 0,
                        right: 0,
                        bottom: _hover ? 0 : -46,
                        height: 42,
                        child: Material(
                          color: kBlack.withValues(alpha: .94),
                          child: Center(
                            child: Text(
                              'Voir le détail',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontSize: 10,
                                    letterSpacing: .5,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 13),
            Text(
              item.brand.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 9,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
                color: kGrey,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
            ),
            const SizedBox(height: 7),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${item.price.toStringAsFixed(2)} €',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .2,
                  ),
                ),
                Text(
                  'Taille ${item.size}',
                  style: const TextStyle(fontSize: 10, color: kGrey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductLabel extends StatelessWidget {
  final String text;
  final bool featured;

  const _ProductLabel({required this.text, this.featured = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      color: featured ? kBlack : kPaper,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 8,
          letterSpacing: 1.25,
          fontWeight: FontWeight.w600,
          color: featured ? Colors.white : kBlack,
        ),
      ),
    );
  }
}
