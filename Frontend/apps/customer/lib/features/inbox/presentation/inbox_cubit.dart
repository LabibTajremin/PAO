import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/inbox/domain/inbox_repository.dart';

/// The paged inbox (C75) with read marking.
class InboxCubit extends PagedCubit<InboxMessage> {
  /// Creates the cubit; call [load] to start.
  InboxCubit(InboxRepository repo)
    : _repo = repo,
      super((cursor) => repo.inbox(cursor: cursor));

  final InboxRepository _repo;

  /// Marks [id] read; a failure only leaves it unread, so it is not shown.
  Future<void> markRead(String id) async {
    final failure = await attempt(() => _repo.markRead(id));
    if (failure != null || isClosed) return;
    // Updates the row in place: reloading would drop the pages already shown.
    emit(
      PagedState(
        items: [
          for (final m in state.items)
            if (m.id == id) m.copyWith(read: true) else m,
        ],
        next: state.next,
      ),
    );
  }
}
