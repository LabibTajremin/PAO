import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/bookings/domain/bookings_repository.dart';
import 'package:pao_customer/features/bookings/presentation/booking_card.dart';
import 'package:pao_customer/shared/formats.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Past activities (C18b): a chip per category above the list, and the rows
/// gathered under their category.
class PastActivities extends StatefulWidget {
  /// Creates the list over the nearest `PagedCubit<BookingSummary>`.
  const PastActivities({required this.repo, required this.empty, super.key});

  /// Where the catalog comes from.
  final BookingsRepository repo;

  /// Shown when there is nothing past.
  final Widget empty;

  @override
  State<PastActivities> createState() => _PastActivitiesState();
}

class _PastActivitiesState extends State<PastActivities> {
  Map<String, Category> _byService = const {};
  String? _chosen;

  @override
  void initState() {
    super.initState();
    unawaited(_catalog());
  }

  Future<void> _catalog() async {
    try {
      final categories = await widget.repo.categories();
      if (!mounted) return;
      setState(
        () => _byService = {
          for (final c in categories)
            for (final s in c.services) s.id: c,
        },
      );
    } on Object {
      // Grouping only helps reading; without the catalog the list stays flat.
    }
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _byService.isNotEmpty;
    return PagedView<BookingSummary>(
      header: [if (grouped) _chips(context)],
      where: (b) => _chosen == null || _byService[b.serviceId]?.id == _chosen,
      groupOf: grouped ? (b) => _name(context, b) : null,
      itemBuilder: (_, booking) => BookingCard(booking: booking),
      empty: widget.empty,
    );
  }

  String _name(BuildContext context, BookingSummary b) =>
      switch (_byService[b.serviceId]) {
        final Category c => context.local(c.name),
        // A service no longer published still shows, under its own heading.
        null => context.t.activitiesOther,
      };

  Widget _chips(BuildContext context) {
    final items = context.watch<PagedCubit<BookingSummary>>().state.items;
    final present = {for (final b in items) _byService[b.serviceId]?.id};
    final seen = <String>{};
    final categories = [
      for (final c in _byService.values)
        if (present.contains(c.id) && seen.add(c.id)) c,
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: PaoSpace.sm),
      child: Row(
        spacing: PaoSpace.sm,
        children: [
          PaoChip(
            label: context.t.activitiesAll,
            selected: _chosen == null,
            onTap: () => setState(() => _chosen = null),
          ),
          for (final c in categories)
            PaoChip(
              label: context.local(c.name),
              selected: _chosen == c.id,
              onTap: () => setState(() => _chosen = c.id),
            ),
        ],
      ),
    );
  }
}
