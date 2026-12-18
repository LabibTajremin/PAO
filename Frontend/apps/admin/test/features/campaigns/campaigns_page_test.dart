import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/features/campaigns/domain/campaigns_repository.dart';
import 'package:pao_admin/features/campaigns/presentation/campaigns_page.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';

final _service = Service.fromJson(service(name: 'Deep cleaning'));

class FakeCampaigns implements CampaignsRepository {
  final sent = <CampaignInput>[];
  bool failCreate = false;
  bool failFind = false;
  List<Campaign> extra = [];

  @override
  Future<List<Campaign>> list() async => [
    for (final (i, input) in sent.indexed)
      Campaign(
        id: 'k$i',
        input: input,
        status: CampaignStatusEnum.scheduled,
        recipients: 0,
        createdAt: DateTime.utc(2026, 10, 9),
      ),
    ...extra,
  ];

  @override
  Future<Campaign> create(CampaignInput input) async {
    if (failCreate) throw StateError('down');
    sent.add(input);
    return (await list()).last;
  }

  @override
  Future<List<Service>> services() async => [_service];

  @override
  Future<AdminCustomerSummary?> findCustomer(String query) async {
    if (failFind) throw StateError('down');
    return query == '01711'
        ? AdminCustomerSummary(
            id: 'c9',
            name: 'Nusrat',
            status: AccountStatus.active,
            bookings: 1,
            createdAt: DateTime.utc(2026),
          )
        : null;
  }
}

Future<FakeCampaigns> _open(WidgetTester tester, {DateTime? at}) async {
  desktop(tester);
  final repo = FakeCampaigns();
  final h = Harness.create();
  await pumpPage(
    tester,
    Scaffold(
      body: CampaignsPage(
        services: h.services,
        repo: repo,
        pickTime: (_) async => at,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  final field = find.descendant(
    of: find.ancestor(
      of: find.text(label),
      matching: find.byType(PaoTextField),
    ),
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String text) async {
  // A snackbar from the last send would take the tap meant for the button.
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
      .removeCurrentSnackBar();
  await tester.pump();
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> _write(WidgetTester tester) async {
  await _type(tester, 'Title', '{first_name}, 20% off');
  await _type(tester, 'Text', 'Book a clean this week.');
}

void main() {
  testWidgets('an offer to everyone is checked, sent and listed', (
    tester,
  ) async {
    final repo = await _open(tester);
    expect(find.text('Nothing sent yet'), findsOneWidget);
    await _write(tester);
    await _tap(tester, 'Send');
    expect(repo.sent, isEmpty);
    await _type(tester, 'Discount %', '20');
    await _type(tester, 'Up to ৳ (optional)', '200');
    await _type(tester, 'Code starts with (optional)', 'eid');
    await _type(tester, 'Days it lasts (14 if empty)', '7');
    await _tap(tester, 'Also send a push notification');
    await _tap(tester, 'Send');
    final input = repo.sent.single;
    expect(
      (input.discountPercent, input.discountCapPaisa, input.codePrefix),
      (20, 20000, 'EID'),
    );
    expect((input.offerDays, input.push, input.sendAt), (7, true, null));
    expect(input.audience, CampaignInputAudienceEnum.all);
    expect(find.textContaining('Scheduled. It goes out'), findsOneWidget);
    expect(find.text('{first_name}, 20% off'), findsOneWidget);
  });

  testWidgets('a message to one customer needs a match', (tester) async {
    final repo = await _open(tester);
    await _tap(tester, 'Message');
    await _write(tester);
    await _tap(tester, 'One customer');
    await _type(tester, 'Customer phone or name', '01999');
    await _tap(tester, 'Send');
    expect(
      find.text('No customer matches that phone or name.'),
      findsOneWidget,
    );
    repo.failFind = true;
    await _tap(tester, 'Send');
    expect(find.textContaining('Could not send'), findsOneWidget);
    repo.failFind = false;
    await _type(tester, 'Customer phone or name', '01711');
    await _tap(tester, 'Send');
    final input = repo.sent.single;
    expect((input.kind, input.customerId), (InboxKind.message, 'c9'));
    expect(input.discountPercent, isNull);
  });

  testWidgets('a scheduled segment carries its rules and time', (tester) async {
    final at = DateTime(2026, 12, 24, 9, 30);
    final repo = await _open(tester, at: at);
    await _tap(tester, 'Message');
    await _write(tester);
    await _tap(tester, 'A segment');
    await _tap(tester, 'Any service');
    await _tap(tester, 'Deep cleaning');
    await _type(tester, 'Area contains', 'Gulshan');
    await _type(tester, 'Last booking at least this many days ago', '30');
    await _tap(tester, 'Schedule');
    await _tap(tester, 'Pick a time');
    expect(find.textContaining('December 24'), findsOneWidget);
    repo.failCreate = true;
    await _tap(tester, 'Send');
    expect(find.textContaining('Could not send'), findsOneWidget);
    repo.failCreate = false;
    await _tap(tester, 'Send');
    final input = repo.sent.single;
    expect(
      (input.serviceId, input.area, input.idleDays),
      (serviceId, 'Gulshan', 30),
    );
    expect(input.sendAt, at.toUtc());
  });

  testWidgets('a cancelled time keeps Send off; sent ones show their count', (
    tester,
  ) async {
    final repo = await _open(tester);
    repo.extra = [
      Campaign(
        id: 'old',
        input: CampaignInput(
          kind: InboxKind.offer,
          title: 'Eid offer',
          body: 'b',
          audience: CampaignInputAudienceEnum.one,
        ),
        status: CampaignStatusEnum.sent,
        recipients: 503,
        createdAt: DateTime.utc(2026, 10),
        sentAt: DateTime.utc(2026, 10),
      ),
      Campaign(
        id: 'one',
        input: CampaignInput(
          kind: InboxKind.message,
          title: 'Hello',
          body: 'b',
          audience: CampaignInputAudienceEnum.one,
        ),
        status: CampaignStatusEnum.sent,
        recipients: 1,
        createdAt: DateTime.utc(2026, 10),
        sentAt: DateTime.utc(2026, 10),
      ),
    ];
    await _tap(tester, 'Message');
    await _write(tester);
    await _tap(tester, 'Schedule');
    await _tap(tester, 'Pick a time');
    await _tap(tester, 'Send');
    expect(repo.sent, isEmpty);
    await _tap(tester, 'Send now');
    await _tap(tester, 'Send');
    expect(find.text('Sent'), findsNWidgets(2));
    expect(find.textContaining('503 customers'), findsOneWidget);
    expect(find.textContaining(RegExp(r'· 1 customer$')), findsOneWidget);
  });
}
