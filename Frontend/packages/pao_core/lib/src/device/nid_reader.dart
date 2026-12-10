import 'dart:io';
import 'dart:typed_data';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pao_core/src/device/nid_text.dart';

/// Reads an NID card's details from photos of its two sides (ADR-0045).
abstract interface class NidReader {
  /// Reads [front] and [back]; fields it cannot read are missing.
  Future<NidDetails> read(Uint8List front, Uint8List back);
}

/// Reads Bangla text from the photo at a path, on the device.
typedef BanglaReader = Future<String> Function(String path);

/// Reads the card on the device: ML Kit's Latin recognition for the English
/// fields and, when given, a Bangla reader for the address on the back (ML Kit
/// has no Bengali model; ADR-0048). No image leaves the phone for this.
class MlKitNidReader implements NidReader {
  /// Creates the reader over [recognizer] and an optional Bangla reader.
  MlKitNidReader([TextRecognizer? recognizer, this._bangla])
    : _recognizer = recognizer ?? TextRecognizer();

  final TextRecognizer _recognizer;
  final BanglaReader? _bangla;

  @override
  Future<NidDetails> read(Uint8List front, Uint8List back) async {
    // ML Kit takes encoded photos only from a file, so each side is written
    // to a temporary folder that is removed straight after.
    final folder = await Directory.systemTemp.createTemp('nid');
    try {
      final texts = <String>[];
      String? address;
      for (final (i, photo) in [front, back].indexed) {
        final file = File('${folder.path}/$i.jpg');
        await file.writeAsBytes(photo);
        final found = await _recognizer.processImage(
          InputImage.fromFilePath(file.path),
        );
        texts.add(found.text);
        if (i == 1) address = await _address(file.path);
      }
      return parseNidText(texts.join('\n')).withAddress(address);
    } on Exception {
      // Reading only pre-fills the form, so a failure leaves it for typing.
      return const NidDetails();
    } finally {
      await folder.delete(recursive: true);
    }
  }

  /// The address on the back; a failed Bangla read keeps the English fields.
  Future<String?> _address(String path) async {
    final bangla = _bangla;
    if (bangla == null) return null;
    try {
      return parseNidAddress(await bangla(path));
    } on Exception {
      return null;
    }
  }
}
