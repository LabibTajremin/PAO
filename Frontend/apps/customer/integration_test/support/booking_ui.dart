import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_e2e/pao_e2e.dart';
import 'package:pao_ui/pao_ui.dart';

/// Signs a new customer up from the first launch: onboarding, phone (C03),
/// the code from the stack's SMS capture (C04), profile (C05) and the address
/// (C06): the pin moved by a search of PAO's own OpenStreetMap places
/// (ADR-0042), ending on home.
Future<void> signUp(
  WidgetTester tester,
  StackClient stack,
  String phone,
) async {
  await tapText(tester, 'Skip');
  await typeInto(tester, 'Mobile number', phone);
  await tapText(tester, 'Send OTP');
  await pumpUntil(tester, find.text('Enter the 6-digit code'));
  await enterCode(tester, await stack.lastCode(phone));
  await verifyIdentity(tester);
  await tapText(tester, 'Allow location access');
  await typeInto(tester, 'Search for an address', 'গুলশান ২');
  await pumpUntil(tester, find.text('Gulshan 2'));
  await tapText(tester, 'Gulshan 2');
  await typeInto(tester, 'House and road', 'House 12, Road 5, Banani');
  await tapText(tester, 'Save address');
  await pumpUntil(tester, find.text('Services'));
}

/// Profile set-up (C05): a live selfie kept on review, both NID sides read
/// by the stub reader, then gender.
Future<void> verifyIdentity(WidgetTester tester) async {
  await tapText(tester, 'Take a live selfie');
  await tapText(tester, 'OK');
  await tapText(tester, 'Front side');
  await tapText(tester, 'Back side');
  await pumpUntil(tester, find.textContaining('Scanned'));
  await tapText(tester, 'Female');
  await tapText(tester, 'Continue');
}

/// From home, chooses one ceiling fan installation (C09) and opens the
/// provider list (C10).
Future<void> chooseService(WidgetTester tester) async {
  await tapText(tester, 'Electrical');
  final tile = find.ancestor(
    of: find.text('Ceiling fan installation'),
    matching: find.byType(PaoCard),
  );
  await tapOn(
    tester,
    find.descendant(of: tile, matching: find.byIcon(Icons.add)),
  );
  await tapText(tester, 'See providers');
}

/// Books the provider named [name] as soon as possible (C11, C12) and waits
/// for the request screen (C13).
Future<void> bookAsap(WidgetTester tester, String name) async {
  await tapOn(tester, find.text(name));
  await tapText(tester, 'Book $name');
  await tapText(tester, 'As soon as possible');
  // The only payment in the first release (ADR-0035).
  await reveal(tester, find.text('Cash on delivery'));
  await tapOn(tester, find.textContaining('Confirm booking ·'));
  await pumpUntil(tester, find.text('Waiting for $name to accept'));
}

/// The start code the live screen (C14) shows.
Future<String> startCode(WidgetTester tester) async {
  final code = find.byKey(const Key('C14.startCode'));
  await pumpUntil(tester, code);
  return tester.widget<Text>(code).data!;
}
