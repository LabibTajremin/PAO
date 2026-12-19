import 'package:pao_api/pao_api.dart';

final _prefix = RegExp(r'^[A-Z0-9]{2,8}$');

/// Most areas one segment can name, as the server allows.
const maxAreas = 5;

/// What the admin is writing on A16, checked by the server's rules
/// (ADR-0049) before anything is sent.
class CampaignDraft {
  /// An empty draft.
  CampaignDraft() : editing = null;

  /// A stored draft or waiting campaign, reopened to change it.
  CampaignDraft.from(Campaign c) : editing = c.id {
    final i = c.input;
    final cap = i.discountCapPaisa;
    kind = i.kind;
    audience = i.audience;
    title = i.title;
    body = i.body;
    percent = i.discountPercent?.toString() ?? '';
    this.cap = cap == null ? '' : (cap ~/ 100).toString();
    prefix = i.codePrefix ?? '';
    days = i.offerDays?.toString() ?? '';
    customerId = i.customerId;
    serviceId = i.serviceId;
    areas = [...?i.areas];
    idle = i.idleDays?.toString() ?? '';
    push = i.push ?? false;
    // A draft is stamped with when it was saved, not when it should go out.
    sendAt = c.status == CampaignStatusEnum.draft ? null : i.sendAt?.toLocal();
  }

  /// The campaign being changed; null for a new one.
  final String? editing;

  /// An offer or a message.
  InboxKind kind = InboxKind.offer;

  /// One customer, a segment or everyone.
  CampaignInputAudienceEnum audience = CampaignInputAudienceEnum.all;

  /// The title; `{first_name}` becomes each customer's first name.
  String title = '';

  /// The body; `{first_name}` works here too.
  String body = '';

  /// The discount in percent, as typed.
  String percent = '';

  /// The most an offer takes off, in taka, as typed.
  String cap = '';

  /// What each code starts with.
  String prefix = '';

  /// How many days the offer lasts, as typed.
  String days = '';

  /// The one customer's phone or name.
  String customer = '';

  /// The one customer, once known; typing a phone or name clears it.
  String? customerId;

  /// Segment: booked this service.
  String? serviceId;

  /// Segment: booked in an area containing any of these texts.
  List<String> areas = [];

  /// Segment: last booking at least this many days ago, as typed.
  String idle = '';

  /// Whether a push goes out too.
  bool push = false;

  /// When to send; null sends at once.
  DateTime? sendAt;

  static int? _number(String text) =>
      text.trim().isEmpty ? null : int.tryParse(text.trim());

  static bool _within(int? n, int min, int max) =>
      n == null || (n >= min && n <= max);

  bool get _offerIsValid {
    final p = _number(percent);
    final code = prefix.trim().toUpperCase();
    return p != null &&
        _within(p, 1, 90) &&
        (cap.trim().isEmpty || (_number(cap) ?? 0) > 0) &&
        (code.isEmpty || _prefix.hasMatch(code)) &&
        (days.trim().isEmpty ||
            (_number(days) != null && _within(_number(days), 1, 365)));
  }

  bool get _audienceIsValid => switch (audience) {
    CampaignInputAudienceEnum.one =>
      customerId != null || customer.trim().isNotEmpty,
    CampaignInputAudienceEnum.segment =>
      (serviceId != null || areas.isNotEmpty || idle.trim().isNotEmpty) &&
          (idle.trim().isEmpty ||
              (_number(idle) != null && _within(_number(idle), 1, 3650))),
    CampaignInputAudienceEnum.all => true,
  };

  /// Whether the server would take it.
  bool get isValid =>
      title.trim().isNotEmpty &&
      title.trim().length <= 80 &&
      body.trim().isNotEmpty &&
      body.trim().length <= 500 &&
      (kind == InboxKind.message || _offerIsValid) &&
      _audienceIsValid;

  /// The request, with [customerId] for one customer; [keep] saves it as a
  /// draft.
  CampaignInput input({String? customerId, bool keep = false}) {
    final offer = kind == InboxKind.offer;
    final segment = audience == CampaignInputAudienceEnum.segment;
    final capTaka = _number(cap);
    final code = prefix.trim().toUpperCase();
    return CampaignInput(
      kind: kind,
      title: title.trim(),
      body: body.trim(),
      discountPercent: offer ? _number(percent) : null,
      discountCapPaisa: offer && capTaka != null ? capTaka * 100 : null,
      codePrefix: offer && code.isNotEmpty ? code : null,
      offerDays: offer ? _number(days) : null,
      audience: audience,
      customerId: audience == CampaignInputAudienceEnum.one
          ? customerId ?? this.customerId
          : null,
      serviceId: segment ? serviceId : null,
      areas: segment && areas.isNotEmpty ? areas : null,
      idleDays: segment ? _number(idle) : null,
      push: push,
      sendAt: sendAt?.toUtc(),
      draft: keep ? true : null,
    );
  }
}
