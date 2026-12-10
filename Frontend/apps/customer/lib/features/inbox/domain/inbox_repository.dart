import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// Personal offers and messages from the PAO team (C75).
abstract interface class InboxRepository {
  /// One page of the inbox, newest first.
  Future<Paged<InboxMessage>> inbox({String? cursor});

  /// How many entries are unread, for the dot on the tab.
  Future<int> unread();

  /// Marks one entry read.
  Future<void> markRead(String id);
}
