import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_customer/app/services.dart';
import 'package:pao_customer/features/inbox/data/api_inbox_repository.dart';
import 'package:pao_customer/features/inbox/domain/inbox_repository.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The tab scaffold: Home, Activities, Inbox, Account. The Inbox tab shows a
/// red dot while an offer or message is unread (item 18).
class CustomerShell extends StatefulWidget {
  /// Creates the shell around the active [shell] branch.
  const CustomerShell({
    required this.shell,
    required this.services,
    this.inbox,
    super.key,
  });

  /// The tab navigator.
  final StatefulNavigationShell shell;

  /// App services.
  final AppServices services;

  /// Where the unread count comes from; the API by default.
  final InboxRepository? inbox;

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  late final InboxRepository _inbox =
      widget.inbox ?? ApiInboxRepository(widget.services.api);
  bool _unread = false;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  // Asked again on every tab change, so reading the inbox clears the dot.
  Future<void> _check() async {
    try {
      final unread = await _inbox.unread() > 0;
      if (mounted && unread != _unread) setState(() => _unread = unread);
    } on Object {
      // The dot is a hint; without an answer the tab simply shows none.
    }
  }

  void _select(int i) {
    widget.shell.goBranch(i, initialLocation: true);
    unawaited(_check());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = PaoL10n.of(context);
    return Scaffold(
      body: PaoFadeThrough(
        index: widget.shell.currentIndex,
        child: widget.shell,
      ),
      bottomNavigationBar: PaoBottomNav(
        index: widget.shell.currentIndex,
        onSelected: _select,
        items: [
          PaoNavItem(icon: Icons.home_outlined, label: l10n.navHome),
          PaoNavItem(
            icon: Icons.receipt_long_outlined,
            label: l10n.navActivities,
          ),
          PaoNavItem(
            icon: Icons.mail_outline,
            label: l10n.navInbox,
            badge: _unread,
          ),
          PaoNavItem(icon: Icons.person_outline, label: l10n.navAccount),
        ],
      ),
    );
  }
}
