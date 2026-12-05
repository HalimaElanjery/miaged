import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../theme.dart';

class ClothingImage extends StatelessWidget {
  final Clothing clothing;
  final double? width;
  final double? height;
  final BoxFit fit;

  const ClothingImage({
    super.key,
    required this.clothing,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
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
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          width: width,
          height: height,
          color: kSoft,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 1.5),
          ),
        );
      },
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
