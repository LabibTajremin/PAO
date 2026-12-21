import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_draft.dart';
import 'package:pao_api/pao_api.dart';

CampaignDraft _offer() => CampaignDraft()
  ..title = 'Hi'
  ..body = 'Body'
  ..percent = '10';

void main() {
  test('offer terms follow the server rules', () {
    expect(_offer().isValid, isTrue);
    for (final broken in [
      _offer()..percent = '',
      _offer()..percent = '95',
      _offer()..cap = '0',
      _offer()..prefix = 'too-long-prefix',
      _offer()..days = '400',
      _offer()..title = 'x' * 81,
      _offer()..body = ' ',
    ]) {
      expect(broken.isValid, isFalse);
    }
    expect(
      (_offer()
            ..kind = InboxKind.message
            ..percent = '')
          .isValid,
      isTrue,
    );
  });

  test('audiences need their rules', () {
    final segment = _offer()..audience = CampaignInputAudienceEnum.segment;
    expect(segment.isValid, isFalse);
    expect((segment..idle = '0').isValid, isFalse);
    expect((segment..idle = '30').isValid, isTrue);
    expect(
      (_offer()..audience = CampaignInputAudienceEnum.one).isValid,
      isFalse,
    );
  });

  test('a message drops the offer terms and segment-only rules', () {
    final input =
        (_offer()
              ..kind = InboxKind.message
              ..cap = '50'
              ..areas = ['Banani'])
            .input();
    expect(input.discountPercent, isNull);
    expect(input.discountCapPaisa, isNull);
    expect(input.areas, isNull);
    expect(input.offerDays, isNull);
  });
  test('a segment keeps its areas; a stored campaign reopens as it was', () {
    final segment = _offer()
      ..audience = CampaignInputAudienceEnum.segment
      ..areas = ['Uttara', 'Gulshan'];
    expect(segment.isValid, isTrue);
    expect(segment.input(keep: true).areas, ['Uttara', 'Gulshan']);
    expect(segment.input(keep: true).draft, isTrue);
    final at = DateTime.utc(2026, 12, 24, 3);
    final full = CampaignDraft.from(
      Campaign(
        id: 'k1',
        input: CampaignInput(
          kind: InboxKind.offer,
          title: 'Hi',
          body: 'Body',
          discountPercent: 10,
          discountCapPaisa: 20000,
          audience: CampaignInputAudienceEnum.segment,
          areas: const ['Uttara', 'Gulshan'],
          push: true,
          sendAt: at,
        ),
        status: CampaignStatusEnum.scheduled,
        recipients: 0,
        createdAt: at,
      ),
    );
    expect((full.editing, full.cap, full.percent), ('k1', '200', '10'));
    expect(full.areas, ['Uttara', 'Gulshan']);
    expect(full.sendAt, at.toLocal());
    final bare = CampaignDraft.from(
      Campaign(
        id: 'k2',
        input: CampaignInput(
          kind: InboxKind.message,
          title: 'Hi',
          body: 'b',
          audience: CampaignInputAudienceEnum.one,
          customerId: 'c9',
        ),
        status: CampaignStatusEnum.scheduled,
        recipients: 0,
        createdAt: at,
      ),
    );
    expect(
      (bare.cap, bare.days, bare.push, bare.sendAt),
      ('', '', false, null),
    );
    expect((bare.isValid, bare.input().customerId), (true, 'c9'));
  });
}
