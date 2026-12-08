import 'package:pao_customer/app/routes.dart';

// Templates sent while the provider is on the job; the live screen follows
// them (C14).
const _liveTypes = {
  'booking_accepted',
  'provider_on_the_way',
  'provider_arrived',
  'booking_started',
};

/// The screen a notification opens, from its `type` and `bookingId` (the
/// push data and inbox fields set by the notification module, C60); a
/// ringing call opens the call screen.
String pushRoute(Map<String, Object?> data) {
  final id = data['bookingId'];
  final type = data['type'];
  final call = data['callId'];
  // A ringing call opens straight to answer or decline (P34).
  if (type == 'call_from_provider' && call is String) {
    return Routes.incomingCallOf(call, '${data['title'] ?? ''}');
  }
  if (id is! String || id.isEmpty) return Routes.notifications;
  if (_liveTypes.contains(type)) return Routes.booking(id, 'live');
  return switch (type) {
    'extras_proposed' => Routes.booking(id, 'extras'),
    'booking_completed' => Routes.booking(id, 'completed'),
    _ => Routes.booking(id),
  };
}
