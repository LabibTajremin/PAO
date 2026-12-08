import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pao_core/pao_core.dart';

class _Recognizer implements TextRecognizer {
  _Recognizer(this.text);

  final String? text;
  final paths = <String>[];

  @override
  Future<RecognizedText> processImage(InputImage inputImage) async {
    paths.add(inputImage.filePath!);
    final value = text;
    if (value == null) throw Exception('no text');
    return RecognizedText(text: value, blocks: const []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _driving = '''
Bangladesh Road Transport Authority
DRIVING LICENCE
Name: MD KARIM
Date of Birth: 02 Feb 1990
Licence No: DK 0123456 L 00001
Issue Date: 15 Jan 2021
Validity: 14 Jan 2026''';

const _trade = '''
Dhaka North City Corporation
TRADE LICENCE
License No. TRAD/DNCC/012345/2024
Issued 01-07-2024
Valid up to
30/06/2025''';

void main() {
  test('reads a BRTA driving licence', () {
    final d = parseLicenceText(_driving);
    expect(d.number, 'DK0123456L00001');
    expect(d.expiresOn, DateTime(2026, 1, 14));
    expect(d.isEmpty, isFalse);
  });

  test('finds an unlabelled BRTA number', () {
    expect(parseLicenceText('dk0123456l00001').number, 'DK0123456L00001');
  });

  test('reads a trade licence with the date on the next line', () {
    final d = parseLicenceText(_trade);
    expect(d.number, 'TRAD/DNCC/012345/2024');
    expect(d.expiresOn, DateTime(2025, 6, 30));
  });

  test('without a label the expiry is the latest date', () {
    final d = parseLicenceText(
      'Reg No: ABC\nLic No: 77 12 34\n2019-03-05\n12.11.2031\n31/02/2040',
    );
    expect(d.number, '771234');
    expect(d.expiresOn, DateTime(2031, 11, 12));
  });

  test('a label with no date falls back to the latest date', () {
    final d = parseLicenceText('Expiry: soon\n\n5 Xyz 2020\n3 Mar 2028');
    expect(d.number, isNull);
    expect(d.expiresOn, DateTime(2028, 3, 3));
  });

  test('reads nothing from unrelated text', () {
    final d = parseLicenceText('Valid\nphone 01712345678\n13/13/2020');
    expect(d.isEmpty, isTrue);
  });

  test('ML Kit reads the photo from a temporary file', () async {
    final recognizer = _Recognizer(_driving);
    final d = await MlKitLicenceReader(recognizer).read(Uint8List(1));
    expect(d.number, 'DK0123456L00001');
    expect(recognizer.paths, hasLength(1));
  });

  test('by default it brings its own recognizer', () {
    expect(MlKitLicenceReader(), isA<LicenceReader>());
  });

  test('a failed read leaves the form empty', () async {
    final d = await MlKitLicenceReader(_Recognizer(null)).read(Uint8List(1));
    expect(d.isEmpty, isTrue);
  });
}
