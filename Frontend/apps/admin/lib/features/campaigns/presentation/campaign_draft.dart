import 'package:pao_api/pao_api.dart';

final _prefix = RegExp(r'^[A-Z0-9]{2,8}$');

/// What the admin is writing on A16, checked by the server's rules
/// (ADR-0049) before anything is sent.
class CampaignDraft {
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

  /// Segment: booked this service.
  String? serviceId;

  /// Segment: booked in an area containing this text.
  String area = '';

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
    CampaignInputAudienceEnum.one => customer.trim().isNotEmpty,
    CampaignInputAudienceEnum.segment =>
      (serviceId != null || area.trim().isNotEmpty || idle.trim().isNotEmpty) &&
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

  /// The request, with [customerId] for one customer.
  CampaignInput input({String? customerId}) {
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
      customerId: customerId,
      serviceId: segment ? serviceId : null,
      area: segment && area.trim().isNotEmpty ? area.trim() : null,
      idleDays: segment ? _number(idle) : null,
      push: push,
      sendAt: sendAt?.toUtc(),
    );
  }
}
