import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pao_core/src/device/nid_text.dart';

/// Reads an NID card's details from photos of its two sides (ADR-0045).
abstract interface class NidReader {
  /// Reads [front] and [back]; fields it cannot read are missing.
  Future<NidDetails> read(Uint8List front, Uint8List back);
}

/// Reads the card on the device with ML Kit's Latin text recognition; no image
/// leaves the phone for this.
class MlKitNidReader implements NidReader {
  /// Creates the reader over [recognizer].
  MlKitNidReader([TextRecognizer? recognizer])
    : _recognizer = recognizer ?? TextRecognizer();

  final TextRecognizer _recognizer;

  @override
  Future<NidDetails> read(Uint8List front, Uint8List back) async {
    // ML Kit takes encoded photos only from a file, so each side is written
    // to a temporary folder that is removed straight after.
    final folder = await Directory.systemTemp.createTemp('nid');
    try {
      final texts = <String>[];
      for (final (i, photo) in [front, back].indexed) {
        final file = File('${folder.path}/$i.jpg');
        await file.writeAsBytes(photo);
        final found = await _recognizer.processImage(
          InputImage.fromFilePath(file.path),
        );
        texts.add(found.text);
      }
      return parseNidText(texts.join('\n'));
    } on Exception {
      // Reading only pre-fills the form, so a failure leaves it for typing.
      return const NidDetails();
    } finally {
      await folder.delete(recursive: true);
    }
  }
}
