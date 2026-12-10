import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/auth/presentation/selfie_review_page.dart';

import '../../support/harness.dart';

/// Takes a selfie, retakes it once, then keeps the second.
Future<void> takeSelfie(WidgetTester tester, Harness h) async {
  when(
    () => h.picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
    ),
  ).thenAnswer((_) async => XFile.fromData(tinyPng));
  await tester.tap(find.text('Take a live selfie'));
  await h.settle(tester);
  expect(find.byType(SelfieReviewPage), findsOneWidget);
  await tester.tap(find.text('Retake'));
  await h.settle(tester);
  await tester.tap(find.text('OK'));
  await h.settle(tester);
  expect(find.text('Selfie added'), findsOneWidget);
}

/// Photographs both sides; a [readable] card fills the details, otherwise the
/// date of birth is picked by hand.
Future<void> scanCard(
  WidgetTester tester,
  Harness h, {
  bool readable = true,
}) async {
  if (readable) {
    h.nid.details = NidDetails(
      name: 'Rina Akter',
      dateOfBirth: DateTime(1995, 3, 4),
      number: '1234567890',
      address: 'গ্রাম শেরপুর, বগুড়া',
    );
  }
  when(() => h.picker.pickImage(source: ImageSource.camera))
      .thenAnswer((_) async => XFile.fromData(tinyPng));
  await tester.tap(find.text('Front side'));
  await h.settle(tester);
  await tester.tap(find.text('Back side'));
  await h.settle(tester);
  if (readable) {
    expect(find.text('Scanned — we filled in your details below.'), findsOne);
    expect(find.text('Rina Akter'), findsOneWidget);
    expect(find.text('গ্রাম শেরপুর, বগুড়া'), findsNWidgets(2));
    return;
  }
  expect(
    find.text('We couldn’t read the card. Please type your details.'),
    findsOneWidget,
  );
  final birth = find.byIcon(Icons.calendar_today_outlined);
  await tester.ensureVisible(birth);
  await tester.tap(birth);
  await h.settle(tester);
  await tester.tap(find.text('OK'));
  await h.settle(tester);
}
