import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/routes.dart';
import 'package:pao_customer/app/services.dart';
import 'package:pao_customer/features/inbox/data/api_inbox_repository.dart';
import 'package:pao_customer/features/inbox/domain/inbox_repository.dart';
import 'package:pao_customer/features/inbox/presentation/inbox_cubit.dart';
import 'package:pao_customer/features/inbox/presentation/inbox_tile.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The Inbox tab (C75): personal offers and messages from the PAO team,
/// filtered All / Offers / Messages. Booking updates stay behind the bell
/// on home (C21).
class InboxPage extends StatefulWidget {
  /// Creates the page; [repo] replaces the API one in tests.
  const InboxPage({required this.services, this.repo, super.key});

  /// App services.
  final AppServices services;

  /// Where the inbox comes from.
  final InboxRepository? repo;

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> {
  late final InboxCubit _cubit = InboxCubit(
    widget.repo ?? ApiInboxRepository(widget.services.api),
  ).loading();
  InboxKind? _kind;

  @override
  void dispose() {
    _cubit.close().ignore();
    super.dispose();
  }

  Future<void> _open(InboxMessage m) async {
    if (!m.read) await _cubit.markRead(m.id);
  }

  Future<void> _use(InboxMessage m) async {
    final code = m.code ?? '';
    await Clipboard.setData(ClipboardData(text: code));
    await _open(m);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.t.inboxCodeCopied(code))));
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.services.now();
    return BlocProvider<PagedCubit<InboxMessage>>.value(
      value: _cubit,
      child: Scaffold(
        appBar: PaoAppBar(title: context.common.navInbox),
        body: RefreshIndicator(
          onRefresh: _cubit.load,
          child: PagedView<InboxMessage>(
            header: [
              PaoSegmented<InboxKind?>(
                segments: {
                  null: context.t.inboxAll,
                  InboxKind.offer: context.t.inboxOffers,
                  InboxKind.message: context.t.inboxMessages,
                },
                selected: _kind,
                onChanged: (k) => setState(() => _kind = k),
              ),
            ],
            where: (m) => _kind == null || m.kind == _kind,
            itemBuilder: (_, m) => Padding(
              padding: const EdgeInsets.only(top: PaoSpace.md),
              child: InboxTile(
                message: m,
                now: now,
                onTap: () => _open(m),
                onUse: () => _use(m),
              ),
            ),
            empty: PaoEmptyState(
              icon: Icons.mail_outline,
              title: context.t.inboxEmpty,
              message: context.t.inboxEmptyBody,
            ),
          ),
        ),
      ),
    );
  }
}
