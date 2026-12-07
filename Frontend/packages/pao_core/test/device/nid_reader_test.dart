import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pao_core/pao_core.dart';

class _Recognizer implements TextRecognizer {
  _Recognizer(this.texts);

  final List<String> texts;
  final paths = <String>[];

  @override
  Future<RecognizedText> processImage(InputImage inputImage) async {
    paths.add(inputImage.filePath!);
    if (texts.isEmpty) throw Exception('no text');
    return RecognizedText(text: texts.removeAt(0), blocks: const []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _oldCard = '''
Government of the People's Republic of Bangladesh
NATIONAL ID CARD
Name: NUSRAT JAHAN
Date of Birth: 12 Mar 1994
ID NO: 1994 2691 2345 04321''';

const _smartCard = '''
Name
MD RAHIM UDDIN
Date of Birth 05 August 1988
NID No. 123 456 7890''';

void main() {
  test('reads the old laminated card', () {
    final d = parseNidText(_oldCard);
    expect(d.name, 'Nusrat Jahan');
    expect(d.dateOfBirth, DateTime(1994, 3, 12));
    expect(d.number, '19942691234504321');
    expect(d.isEmpty, isFalse);
  });

  test('reads the smart card with the name on the next line', () {
    final d = parseNidText(_smartCard);
    expect(d.name, 'Md Rahim Uddin');
    expect(d.dateOfBirth, DateTime(1988, 8, 5));
    expect(d.number, '1234567890');
  });

  test('finds an unlabelled number and skips non-dates', () {
    final d = parseNidText(
      'Issue 12 Xyz 2020\n4 Feb 2001\n1234567890123\nName:',
    );
    expect(d.name, isNull);
    expect(d.dateOfBirth, DateTime(2001, 2, 4));
    expect(d.number, '1234567890123');
  });

  test('reads nothing from unrelated text', () {
    final d = parseNidText('Name:\n\nphone 01712345678');
    expect(d.isEmpty, isTrue);
  });

  test('ML Kit reads both sides from temporary files', () async {
    final recognizer = _Recognizer([_oldCard, 'back side']);
    final d = await MlKitNidReader(recognizer)
        .read(Uint8List.fromList([1]), Uint8List.fromList([2]));
    expect(d.number, '19942691234504321');
    expect(recognizer.paths, hasLength(2));
  });

  test('reads the Bangla address after its label, lines joined', () {
    expect(
      parseNidAddress('পিতা: রহিম\nঠিকানা: বাসা ১২, রোড ৫\n\nধানমন্ডি, ঢাকা '),
      'বাসা ১২, রোড ৫, ধানমন্ডি, ঢাকা',
    );
    expect(parseNidAddress('রক্তের গ্রুপ: B+'), isNull);
    expect(parseNidAddress('ঠিকানা:  \n'), isNull);
  });

  test('the back side is also read in Bangla for the address', () async {
    final paths = <String>[];
    final d = await MlKitNidReader(_Recognizer([_oldCard, 'back']), (p) async {
      paths.add(p);
      return 'ঠিকানা: গ্রাম শেরপুর\nবগুড়া';
    }).read(Uint8List(1), Uint8List(1));
    expect(d.address, 'গ্রাম শেরপুর, বগুড়া');
    expect(d.number, '19942691234504321');
    expect(paths.single, endsWith('1.jpg'));
    final failed = await MlKitNidReader(
      _Recognizer([_oldCard, 'back']),
      (_) async => throw Exception('no model'),
    ).read(Uint8List(1), Uint8List(1));
    expect([failed.address, failed.name], [null, 'Nusrat Jahan']);
    expect(const NidDetails(address: 'x').isEmpty, isFalse);
  });

  test('a failed read leaves every field empty', () async {
    final d = await MlKitNidReader(_Recognizer([]))
        .read(Uint8List(1), Uint8List(1));
    expect(d.isEmpty, isTrue);
  });

  test('the default reader is built without a recognizer', () {
    expect(MlKitNidReader(), isA<NidReader>());
  });
}
