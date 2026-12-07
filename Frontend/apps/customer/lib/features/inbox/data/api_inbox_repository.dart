import 'package:dio/dio.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/inbox/domain/inbox_repository.dart';

/// [InboxRepository] on the PAO API.
class ApiInboxRepository implements InboxRepository {
  /// Creates the repository.
  ApiInboxRepository(Dio api) : _api = CustomerApi(api);

  final CustomerApi _api;

  @override
  Future<Paged<InboxMessage>> inbox({String? cursor}) async {
    final res = await _api.listCustomerInbox(cursor: cursor);
    return Paged(res.data!.items, res.data!.nextCursor);
  }

  @override
  Future<int> unread() async =>
      (await _api.listCustomerInbox(limit: 1)).data!.unreadCount;

  @override
  Future<void> markRead(String id) => _api.markCustomerInboxRead(messageId: id);
}
