import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pao_core/src/device/licence_text.dart';

/// Reads a licence's number and expiry from a photo (item 31).
abstract interface class LicenceReader {
  /// Reads [photo]; fields it cannot read are missing.
  Future<LicenceDetails> read(Uint8List photo);
}

/// Reads the licence on the device with ML Kit's Latin recognition, as the
/// NID reader does (ADR-0045): the photo never leaves the phone for this.
class MlKitLicenceReader implements LicenceReader {
  /// Creates the reader over [recognizer].
  MlKitLicenceReader([TextRecognizer? recognizer])
    : _recognizer = recognizer ?? TextRecognizer();

  final TextRecognizer _recognizer;

  @override
  Future<LicenceDetails> read(Uint8List photo) async {
    // ML Kit takes encoded photos only from a file.
    final folder = await Directory.systemTemp.createTemp('licence');
    try {
      final file = File('${folder.path}/photo.jpg');
      await file.writeAsBytes(photo);
      final found = await _recognizer.processImage(
        InputImage.fromFilePath(file.path),
      );
      return parseLicenceText(found.text);
    } on Exception {
      // Reading only pre-fills the form, so a failure leaves it for typing.
      return const LicenceDetails();
    } finally {
      await folder.delete(recursive: true);
    }
  }
}
