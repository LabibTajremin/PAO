import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:pao_admin/features/campaigns/data/api_campaigns_repository.dart';
import 'package:pao_api/pao_api.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';
import '../customers/fixtures.dart';
import '../providers/fixtures.dart';

Map<String, Object?> _campaign() => {
  'id': 'k1',
  'input': {
    'kind': 'message',
    'title': 'Hello',
    'body': 'Eid Mubarak',
    'audience': 'all',
    'push': false,
  },
  'status': 'sent',
  'recipients': 3,
  'createdAt': '2026-10-09T03:00:00Z',
};

void main() {
  test('lists, creates, names services and finds customers', () async {
    final h = Harness.create();
    final repo = ApiCampaignsRepository(h.services.api);
    h.http
      ..onGet(
        '/v1/admin/campaigns',
        (s) => s.reply(200, {
          'items': [_campaign()],
        }),
      )
      ..onPost(
        '/v1/admin/campaigns',
        (s) => s.reply(201, _campaign()),
        data: Matchers.any,
      )
      ..onGet(catalogPath, (s) => s.reply(200, tree()))
      ..onGet(
        '/v1/admin/customers',
        (s) => s.reply(200, {
          'items': [customerSummary()],
        }),
      );
    expect((await repo.list()).single.recipients, 3);
    final created = await repo.create(
      CampaignInput(
        kind: InboxKind.message,
        title: 'Hello',
        body: 'Eid Mubarak',
        audience: CampaignInputAudienceEnum.all,
      ),
    );
    expect(created.id, 'k1');
    expect(await repo.services(), isNotEmpty);
    expect((await repo.findCustomer('01812'))?.id, customerId);
    h.http.onGet(
      '/v1/admin/customers',
      (s) => s.reply(200, {'items': <Object>[]}),
    );
    expect(await repo.findCustomer('nobody'), isNull);
  });

  test('updates, deletes and previews one campaign', () async {
    final h = Harness.create();
    final repo = ApiCampaignsRepository(h.services.api);
    final input = CampaignInput(
      kind: InboxKind.message,
      title: 'Hello',
      body: 'Eid Mubarak',
      audience: CampaignInputAudienceEnum.all,
    );
    h.http
      ..onPut(
        '/v1/admin/campaigns/k1',
        (s) => s.reply(200, _campaign()),
        data: Matchers.any,
      )
      ..onDelete('/v1/admin/campaigns/k1', (s) => s.reply(204, null))
      ..onPost(
        '/v1/admin/campaigns/preview',
        (s) => s.reply(200, {
          'matches': 2,
          'sample': {'name': 'Nusrat', 'title': 'Hi Nusrat', 'body': 'b'},
        }),
        data: Matchers.any,
      );
    expect((await repo.update('k1', input)).id, 'k1');
    await repo.delete('k1');
    final preview = await repo.preview(input);
    expect((preview.matches, preview.sample?.title), (2, 'Hi Nusrat'));
  });
}
