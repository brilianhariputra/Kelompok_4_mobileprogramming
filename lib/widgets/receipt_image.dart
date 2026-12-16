import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class ReceiptImage extends StatelessWidget {
  const ReceiptImage({
    super.key,
    required this.path,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String path;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
          height: height,
          width: double.infinity,
          color: const Color(0xFFEEF2FF),
          alignment: Alignment.center,
          child: const Icon(
            Icons.broken_image_outlined,
            color: Color(0xFF64748B),
          ),
        );

    if (kIsWeb) {
      return Image.network(
        path,
        height: height,
        width: double.infinity,
        fit: fit,
        errorBuilder: (context, error, stack) => fallback(),
      );
    }

    return Image.file(
      File(path),
      height: height,
      width: double.infinity,
      fit: fit,
      errorBuilder: (context, error, stack) => fallback(),
    );
  }
}
