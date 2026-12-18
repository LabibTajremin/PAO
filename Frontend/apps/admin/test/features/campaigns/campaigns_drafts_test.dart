import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_api/pao_api.dart';

import 'campaigns_support.dart';

final _sample = CampaignSample(
  name: 'Nusrat Jahan',
  title: 'Nusrat, 20% off',
  body: 'It has been 3 months.',
  code: 'EID-7K2Q',
  expiresAt: DateTime(2026, 12, 31, 12),
);

Finder _field(String text) => find.widgetWithText(TextField, text);

void main() {
  testWidgets('the preview shows who matches and their own copy', (
    tester,
  ) async {
    final repo = await openCampaigns(tester);
    expect(find.text('What customers see in Inbox'), findsOneWidget);
    expect(find.textContaining('Fill in the title'), findsOneWidget);
    repo.shown = CampaignPreview(matches: 2, sample: _sample);
    await writeCopy(tester);
    await typeInto(tester, 'Discount %', '20');
    await settlePreview(tester);
    expect(find.text('≈ 2 customers match'), findsOneWidget);
    expect(find.text('What Nusrat sees in Inbox'), findsOneWidget);
    expect(find.text('Just for you, Nusrat'), findsOneWidget);
    expect(find.text('Code: EID-7K2Q'), findsOneWidget);
    expect(find.text('Ends 31 Dec · one use'), findsOneWidget);
    await tapOn(tester, 'Message');
    expect(find.text('From PAO'), findsOneWidget);
    repo.shown = CampaignPreview(
      matches: 1,
      sample: CampaignSample(name: 'Rahim', title: 't', body: 'b'),
    );
    await typeInto(tester, 'Text', 'Hello again');
    await settlePreview(tester);
    expect(find.text('≈ 1 customer matches'), findsOneWidget);
    expect(find.textContaining('Code:'), findsNothing);
    repo.shown = CampaignPreview(matches: 0);
    await typeInto(tester, 'Text', 'Anyone there?');
    await settlePreview(tester);
    expect(find.text('No customer matches these rules yet'), findsOneWidget);
    repo.failPreview = true;
    await typeInto(tester, 'Text', 'Down');
    await settlePreview(tester);
    expect(find.textContaining('Fill in the title'), findsOneWidget);
    await typeInto(tester, 'Title', '');
    await settlePreview(tester);
    expect(find.textContaining('customers match'), findsNothing);
  });

  testWidgets('areas are chips: no blanks, no twins, at most five', (
    tester,
  ) async {
    final repo = await openCampaigns(tester);
    await tapOn(tester, 'Message');
    await writeCopy(tester);
    await tapOn(tester, 'A segment');
    await tapOn(tester, 'Add area');
    expect(find.byType(InputChip), findsNothing);
    for (final area in ['Uttara', 'Uttara', 'x' * 81, 'Gulshan']) {
      await typeInto(tester, 'Area contains', area);
      await tapOn(tester, 'Add area');
    }
    expect(find.byType(InputChip), findsNWidgets(2));
    await tapOn(
      tester,
      '',
      finder: find.descendant(
        of: find.byType(InputChip).first,
        matching: find.byType(Icon),
      ),
    );
    expect(find.text('Area: Uttara'), findsNothing);
    for (final area in ['Banani', 'Mirpur', 'Dhanmondi', 'Badda']) {
      await typeInto(tester, 'Area contains', area);
      await tapOn(tester, 'Add area');
    }
    expect(find.text('Add area'), findsNothing);
    await tapOn(tester, 'Save draft');
    expect(repo.sent.single.areas, hasLength(5));
  });

  testWidgets('a draft is kept, reopened, changed, sent and deleted', (
    tester,
  ) async {
    final repo = await openCampaigns(tester);
    await tapOn(tester, 'Message');
    await writeCopy(tester);
    await tapOn(tester, 'Save draft');
    expect(repo.sent.single.draft, isTrue);
    expect(find.textContaining('Saved as a draft'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
    expect(_field('{first_name}, 20% off'), findsNothing);
    await tapOn(tester, '{first_name}, 20% off');
    expect(_field('{first_name}, 20% off'), findsOneWidget);
    await tapOn(tester, 'Save draft');
    expect(repo.updated['k0']?.sendAt, isNull);
    await tapOn(tester, '{first_name}, 20% off');
    await typeInto(tester, 'Title', 'Changed');
    await tapOn(tester, 'Send now');
    expect(repo.updated['k0']?.title, 'Changed');
    expect(repo.updated['k0']?.draft, isNull);
    expect(find.text('Scheduled'), findsOneWidget);
    await tapOn(tester, 'Changed');
    repo.failDelete = true;
    await tapOn(tester, '', finder: find.byTooltip('Delete'));
    expect(find.textContaining('Could not delete'), findsOneWidget);
    repo.failDelete = false;
    await tapOn(tester, '', finder: find.byTooltip('Delete'));
    expect(repo.deleted, ['k0']);
    expect(repo.items, isEmpty);
    expect(find.text('Deleted'), findsOneWidget);
    expect(_field('Changed'), findsNothing);
  });

  testWidgets('a reopened one-customer campaign keeps its customer', (
    tester,
  ) async {
    final repo = FakeCampaigns()
      ..items.add(
        Campaign(
          id: 'k0',
          input: CampaignInput(
            kind: InboxKind.message,
            title: 'For you',
            body: 'b',
            audience: CampaignInputAudienceEnum.one,
            customerId: 'c9',
          ),
          status: CampaignStatusEnum.scheduled,
          recipients: 0,
          createdAt: DateTime.utc(2026, 10),
        ),
      );
    await openCampaigns(tester, repo: repo);
    await tapOn(tester, 'For you');
    expect(find.textContaining('The customer chosen before'), findsOneWidget);
    await tapOn(tester, 'Save draft');
    expect((repo.updated['k0']?.customerId, repo.finds), ('c9', 0));
    await tapOn(tester, '', finder: find.byTooltip('Delete'));
    expect(repo.deleted, ['k0']);
  });
}
