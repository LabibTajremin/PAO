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
              ..area = 'Banani')
            .input();
    expect(input.discountPercent, isNull);
    expect(input.discountCapPaisa, isNull);
    expect(input.area, isNull);
    expect(input.offerDays, isNull);
  });
}
