import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

enum ReceiptStatus { picked, cancelled, denied, permanentlyDenied, error }

class ReceiptResult {
  const ReceiptResult(this.status, [this.path]);

  final ReceiptStatus status;
  final String? path;
}

/// Mengambil foto struk dari kamera atau galeri, termasuk meminta izin kamera.
class ReceiptService {
  final _picker = ImagePicker();

  Future<ReceiptResult> pick(ImageSource source) async {
    try {
      // Di web izin ditangani browser, jadi hanya di perangkat mobile.
      if (source == ImageSource.camera && !kIsWeb) {
        final status = await Permission.camera.request();
        if (status.isPermanentlyDenied) {
          return const ReceiptResult(ReceiptStatus.permanentlyDenied);
        }
        if (!status.isGranted) {
          return const ReceiptResult(ReceiptStatus.denied);
        }
      }

      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (file == null) return const ReceiptResult(ReceiptStatus.cancelled);

      if (kIsWeb) return ReceiptResult(ReceiptStatus.picked, file.path);

      // Salin ke folder aplikasi supaya foto tidak hilang dari cache.
      final dir = await getApplicationDocumentsDirectory();
      final saved =
          '${dir.path}${Platform.pathSeparator}struk_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(file.path).copy(saved);
      return ReceiptResult(ReceiptStatus.picked, saved);
    } catch (_) {
      return const ReceiptResult(ReceiptStatus.error);
    }
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}
