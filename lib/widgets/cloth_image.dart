import 'dart:convert';
import 'package:flutter/material.dart';

class ClothImage extends StatelessWidget {
  final String source;
  final BoxFit fit;

  const ClothImage({super.key, required this.source, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    const error = Icon(Icons.image_not_supported);
    if (source.startsWith('data:image')) {
      try {
        final bytes = base64Decode(source.split(',').last);
        return Image.memory(bytes, fit: fit);
      } catch (_) {
        return error;
      }
    }
    return Image.network(source, fit: fit, errorBuilder: (_, __, ___) => error);
  }
}