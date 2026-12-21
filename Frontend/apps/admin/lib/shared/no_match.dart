import 'package:flutter/material.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The empty state of a search that found nothing, so an empty result never
/// reads as an empty queue.
class NoMatch extends StatelessWidget {
  /// Creates the state.
  const NoMatch({super.key});

  @override
  Widget build(BuildContext context) => PaoEmptyState(
    icon: Icons.search_off_outlined,
    title: context.t.searchNoMatch,
    message: context.t.searchNoMatchBody,
  );
}
