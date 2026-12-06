import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';
import 'shimmer_box.dart';

class ClothingImage extends StatelessWidget {
  final Clothing clothing;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;

  const ClothingImage({
    super.key,
    required this.clothing,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: kSoft,
      alignment: Alignment.center,
      child: const Icon(Icons.image_not_supported_outlined, color: kGrey),
    );

    if (clothing.imageBase64.isNotEmpty) {
      return Image.memory(
        base64Decode(clothing.imageBase64),
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    if (clothing.imageUrl.isEmpty) return fallback;

    return Image.network(
      clothing.imageUrl,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      frameBuilder: (context, child, frame, sync) {
        if (sync) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          child: child,
        );
      },
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return ShimmerBox(
          width: width != null && width!.isFinite ? width : null,
          height: height != null && height!.isFinite ? height : null,
        );
      },
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
