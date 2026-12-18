import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pao_admin/features/campaigns/domain/campaigns_repository.dart';
import 'package:pao_admin/features/campaigns/presentation/campaign_form.dart';
import 'package:pao_admin/features/campaigns/presentation/campaigns_page.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

import '../../support/harness.dart';
import '../catalog/fixtures.dart';

final _service = Service.fromJson(service(name: 'Deep cleaning'));

/// Campaigns kept in memory, with switches to make each call fail.
class FakeCampaigns implements CampaignsRepository {
  final items = <Campaign>[];
  final updated = <String, CampaignInput>{};
  final deleted = <String>[];
  bool failCreate = false;
  bool failFind = false;
  bool failDelete = false;
  bool failPreview = false;
  int finds = 0;
  CampaignPreview shown = CampaignPreview(matches: 0);

  List<CampaignInput> get sent => [for (final c in items) c.input];

  // Like the server, a draft is stamped with when it was saved.
  Campaign _stored(String id, CampaignInput input) => Campaign(
    id: id,
    input: input.draft ?? false
        ? CampaignInput.fromJson({
            ...input.toJson(),
            'sendAt': DateTime.utc(2026, 10, 9).toIso8601String(),
          })
        : input,
    status: input.draft ?? false
        ? CampaignStatusEnum.draft
        : CampaignStatusEnum.scheduled,
    recipients: 0,
    createdAt: DateTime.utc(2026, 10, 9),
  );

  @override
  Future<List<Campaign>> list() async => [...items];

  @override
  Future<Campaign> create(CampaignInput input) async {
    if (failCreate) throw StateError('down');
    items.add(_stored('k${items.length}', input));
    return items.last;
  }

  @override
  Future<Campaign> update(String id, CampaignInput input) async {
    updated[id] = input;
    final at = items.indexWhere((c) => c.id == id);
    items[at] = _stored(id, input);
    return items[at];
  }

  @override
  Future<void> delete(String id) async {
    if (failDelete) throw StateError('sent');
    deleted.add(id);
    items.removeWhere((c) => c.id == id);
  }

  @override
  Future<CampaignPreview> preview(CampaignInput input) async {
    if (failPreview) throw StateError('down');
    return shown;
  }

  @override
  Future<List<Service>> services() async => [_service];

  @override
  Future<AdminCustomerSummary?> findCustomer(String query) async {
    finds++;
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

/// Opens A16 on [repo]; the time picker answers [at].
Future<FakeCampaigns> openCampaigns(
  WidgetTester tester, {
  DateTime? at,
  FakeCampaigns? repo,
}) async {
  desktop(tester);
  final fake = repo ?? FakeCampaigns();
  final h = Harness.create();
  await pumpPage(
    tester,
    Scaffold(
      body: CampaignsPage(
        services: h.services,
        repo: fake,
        pickTime: (_) async => at,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

/// Lets the preview's typing pause run out and its answer land.
Future<void> settlePreview(WidgetTester tester) async {
  await tester.pump(previewPause);
  await tester.pumpAndSettle();
}

/// Types [text] into the field labelled [label].
Future<void> typeInto(WidgetTester tester, String label, String text) async {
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

/// Taps the last widget showing [text] or found by [finder].
Future<void> tapOn(WidgetTester tester, String text, {Finder? finder}) async {
  // A snackbar from the last save would take the tap meant for the button.
  tester
      .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
      .removeCurrentSnackBar();
  await tester.pump();
  final target = (finder ?? find.text(text)).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pump(previewPause);
  await tester.pumpAndSettle();
}

/// Writes a title and text that pass the rules.
Future<void> writeCopy(WidgetTester tester) async {
  await typeInto(tester, 'Title', '{first_name}, 20% off');
  await typeInto(tester, 'Text', 'Book a clean this week.');
}
