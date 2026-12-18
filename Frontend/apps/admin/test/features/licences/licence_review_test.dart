import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_admin/features/licences/licence_review.dart';
import 'package:pao_admin/features/licences/licence_review_repository.dart';
import 'package:pao_api/pao_api.dart';

import '../../support/harness.dart';
import '../verification/fixtures.dart';

Map<String, Object?> licenceJson({
  String service = 's1',
  String status = 'pending',
  bool expired = false,
  String? number = 'EL-42',
  String? expires = '2027-03-01',
  List<String> media = const ['m1', 'm2'],
}) => {
  'serviceId': service,
  'serviceName': {'en': 'Electrician $service', 'bn': 'ইলেকট্রিশিয়ান'},
  'requirement': 'required',
  'licenceName': {'en': 'Electrical licence', 'bn': 'বৈদ্যুতিক লাইসেন্স'},
  'asksNumber': true,
  'asksExpiry': true,
  'status': status,
  'expired': expired,
  'number': ?number,
  'expiresOn': ?expires,
  'mediaIds': media,
};

class _FakeLicences implements LicenceReviewRepository {
  List<Map<String, Object?>> items = [licenceJson()];
  final calls = <String>[];
  bool fail = false;

  Future<List<Licence>> _reply(String call) async {
    if (call.isNotEmpty) calls.add(call);
    if (fail) throw StateError('down');
    return [for (final j in items) Licence.fromJson(j)];
  }

  @override
  Future<List<Licence>> list(String providerId) => _reply('');

  @override
  Future<List<Licence>> approve(String providerId, String serviceId) =>
      _reply('approve $providerId $serviceId');

  @override
  Future<List<Licence>> reject(
    String providerId,
    String serviceId,
    String reason,
  ) => _reply('reject $serviceId $reason');
}

Future<_FakeLicences> _open(
  WidgetTester tester, {
  List<Map<String, Object?>>? items,
  bool canDecide = true,
}) async {
  desktop(tester);
  final repo = _FakeLicences();
  if (items != null) repo.items = items;
  await pumpPage(
    tester,
    Scaffold(
      body: SingleChildScrollView(
        child: LicenceReview(
          providerId: rahim,
          repo: repo,
          documents: FakeVerificationRepository(),
          canDecide: canDecide,
          image: (url) => Text('picture $url'),
        ),
      ),
    ),
  );
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no licences shows nothing', (tester) async {
    await _open(tester, items: []);
    expect(find.text('Licences'), findsNothing);
  });

  testWidgets('each licence shows its typed details and status', (
    tester,
  ) async {
    await _open(
      tester,
      canDecide: false,
      items: [
        licenceJson(status: 'approved'),
        licenceJson(service: 's2', status: 'rejected', media: []),
        licenceJson(
          service: 's3',
          status: 'missing',
          number: null,
          expires: null,
          media: [],
        ),
        licenceJson(service: 's4', expired: true, media: ['m9']),
        licenceJson(service: 's5'),
      ],
    );
    expect(find.text('Licences'), findsOneWidget);
    expect(
      find.text('Number EL-42 · valid until 1 Mar 2027'),
      findsNWidgets(4),
    );
    expect(find.text('Number — · valid until —'), findsOneWidget);
    for (final s in ['Approved', 'Rejected', 'Not added', 'Expired']) {
      expect(find.text(s), findsOneWidget);
    }
    expect(find.text('Waiting'), findsOneWidget);
    expect(find.text('Approve'), findsNothing);
    await _tap(tester, '1 photo');
    expect(find.text('picture https://x/m9'), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('2 photos'), findsNWidgets(2));
  });

  testWidgets('a pending licence is approved or rejected with a reason', (
    tester,
  ) async {
    final repo = await _open(tester);
    await _tap(tester, 'Approve');
    expect(repo.calls, ['approve $rahim s1']);
    await _tap(tester, 'Reject');
    await _tap(tester, 'Cancel');
    expect(repo.calls, hasLength(1));
    await _tap(tester, 'Reject');
    await tester.enterText(find.byType(TextField), 'The photo is blurred');
    await _tap(tester, 'Reject');
    expect(repo.calls.last, 'reject s1 The photo is blurred');
  });

  testWidgets('a failed decision says so', (tester) async {
    final repo = await _open(tester);
    repo.fail = true;
    await _tap(tester, 'Approve');
    expect(find.byType(SnackBar), findsOneWidget);
  });

  test('the API repository lists, approves and rejects', () async {
    final h = Harness.create();
    final repo = ApiLicenceReviewRepository(h.services.api);
    const base = '/v1/admin/verifications/$rahim/licences';
    final list = {
      'items': [licenceJson()],
    };
    h.http
      ..onGet(base, (s) => s.reply(200, list))
      ..onPost('$base/s1/approve', (s) => s.reply(200, list))
      ..onPost(
        '$base/s1/reject',
        (s) => s.reply(200, list),
        data: Matchers.any,
      );
    expect((await repo.list(rahim)).single.number, 'EL-42');
    expect(await repo.approve(rahim, 's1'), hasLength(1));
    expect(await repo.reject(rahim, 's1', 'Blurred photo'), hasLength(1));
    expect(h.bodyOf('$base/s1/reject'), {'reason': 'Blurred photo'});
  });
}
