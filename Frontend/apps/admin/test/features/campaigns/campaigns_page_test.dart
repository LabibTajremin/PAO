import 'package:flutter_test/flutter_test.dart';
import 'package:pao_api/pao_api.dart';

import '../catalog/fixtures.dart';
import 'campaigns_support.dart';

Campaign _sent(String id, String title, int recipients) => Campaign(
  id: id,
  input: CampaignInput(
    kind: InboxKind.offer,
    title: title,
    body: 'b',
    audience: CampaignInputAudienceEnum.one,
  ),
  status: CampaignStatusEnum.sent,
  recipients: recipients,
  createdAt: DateTime.utc(2026, 10),
  sentAt: DateTime.utc(2026, 10),
);

void main() {
  testWidgets('an offer to everyone is checked, sent and listed', (
    tester,
  ) async {
    final repo = await openCampaigns(tester);
    expect(find.text('Nothing sent yet'), findsOneWidget);
    await writeCopy(tester);
    await tapOn(tester, 'Send now');
    expect(repo.sent, isEmpty);
    await typeInto(tester, 'Discount %', '20');
    await typeInto(tester, 'Up to ৳ (optional)', '200');
    await typeInto(tester, 'Code starts with (optional)', 'eid');
    await typeInto(tester, 'Days it lasts (14 if empty)', '7');
    await tapOn(tester, 'Also send a push notification');
    await tapOn(tester, 'Send now');
    final input = repo.sent.single;
    expect(
      (input.discountPercent, input.discountCapPaisa, input.codePrefix),
      (20, 20000, 'EID'),
    );
    expect((input.offerDays, input.push, input.sendAt), (7, true, null));
    expect(
      (input.audience, input.draft),
      (CampaignInputAudienceEnum.all, null),
    );
    expect(find.textContaining('Scheduled. It goes out'), findsOneWidget);
    expect(find.text('{first_name}, 20% off'), findsOneWidget);
  });

  testWidgets('a message to one customer needs a match', (tester) async {
    final repo = await openCampaigns(tester);
    await tapOn(tester, 'Message');
    await writeCopy(tester);
    await tapOn(tester, 'One customer');
    await typeInto(tester, 'Customer phone or name', '01999');
    await tapOn(tester, 'Send now');
    expect(
      find.text('No customer matches that phone or name.'),
      findsOneWidget,
    );
    repo.failFind = true;
    await tapOn(tester, 'Send now');
    expect(find.textContaining('Could not send'), findsOneWidget);
    repo.failFind = false;
    await typeInto(tester, 'Customer phone or name', '01711');
    await tapOn(tester, 'Send now');
    final input = repo.sent.single;
    expect((input.kind, input.customerId), (InboxKind.message, 'c9'));
    expect(input.discountPercent, isNull);
  });

  testWidgets('a scheduled segment carries its rules and time', (tester) async {
    final at = DateTime(2026, 12, 24, 9, 30);
    final repo = await openCampaigns(tester, at: at);
    await tapOn(tester, 'Message');
    await writeCopy(tester);
    await tapOn(tester, 'A segment');
    await tapOn(tester, 'Any service');
    await tapOn(tester, 'Deep cleaning');
    await typeInto(tester, 'Area contains', 'Gulshan');
    await tapOn(tester, 'Add area');
    await typeInto(tester, 'Last booking at least this many days ago', '30');
    repo.failCreate = true;
    await tapOn(tester, 'Schedule');
    expect(find.textContaining('Could not send'), findsOneWidget);
    repo.failCreate = false;
    await tapOn(tester, 'Schedule');
    final input = repo.sent.single;
    expect((input.serviceId, input.idleDays), (serviceId, 30));
    expect(input.areas, ['Gulshan']);
    expect(input.sendAt, at.toUtc());
  });

  testWidgets('a cancelled time sends nothing; sent ones show their count', (
    tester,
  ) async {
    final repo = FakeCampaigns()
      ..items.addAll([_sent('old', 'Eid offer', 503), _sent('one', 'Hi', 1)]);
    await openCampaigns(tester, repo: repo);
    await tapOn(tester, 'Message');
    await writeCopy(tester);
    await tapOn(tester, 'Schedule');
    expect(repo.items, hasLength(2));
    await tapOn(tester, 'Send now');
    expect(repo.items, hasLength(3));
    expect(find.text('Sent'), findsNWidgets(2));
    expect(find.textContaining('503 customers'), findsOneWidget);
    expect(find.textContaining(RegExp(r'· 1 customer$')), findsOneWidget);
    await tapOn(tester, 'Eid offer');
    expect(find.text('Eid offer'), findsOneWidget);
  });
}
