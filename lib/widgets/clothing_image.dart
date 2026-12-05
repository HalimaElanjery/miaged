import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/clothing.dart';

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
    const fallback = Icon(Icons.image_not_supported);
    if (clothing.imageBase64.isNotEmpty) {
      return Image.memory(
        base64Decode(clothing.imageBase64),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    return Image.network(
      clothing.imageUrl,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
