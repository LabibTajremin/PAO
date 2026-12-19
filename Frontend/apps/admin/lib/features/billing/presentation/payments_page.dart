import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/billing/domain/billing_repository.dart';
import 'package:pao_admin/features/billing/presentation/billing_labels.dart';
import 'package:pao_admin/features/billing/presentation/payment_actions.dart';
import 'package:pao_admin/features/billing/presentation/payment_parts.dart';
import 'package:pao_admin/features/billing/presentation/payment_sections.dart';
import 'package:pao_admin/l10n/generated/admin_localizations.dart';
import 'package:pao_admin/shared/filter_bar.dart';
import 'package:pao_admin/shared/filtered_paged_cubit.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/ops/filter_menu.dart';
import 'package:pao_admin/shared/ops/formats.dart';
import 'package:pao_admin/shared/ops/layout.dart';
import 'package:pao_admin/shared/paged_table.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

typedef _Cubit = FilteredPagedCubit<PaymentSubmission, PaymentQuery>;

/// Payments merchants reported, to find by phone and year, sorted into a
/// section per service, and confirm part by part (A19, ADR-0035 §4,
/// ADR-0055).
class PaymentsPage extends StatefulWidget {
  /// Creates the page.
  const PaymentsPage({required this.repo, super.key});

  /// Payments and ledgers.
  final BillingRepository repo;

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  late final _Cubit _cubit = _Cubit(
    pendingPayments,
    widget.repo.payments,
  ).loading();
  List<PaymentSection> _sections = const [];

  PaymentQuery get _q => _cubit.filter;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSections());
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _loadSections() async {
    final q = _q;
    var found = const <PaymentSection>[];
    try {
      found = await widget.repo.sections(q.phone, q.year);
    } on Object {
      // The list still works without its sections; they return on reload.
    }
    if (mounted && identical(q, _q)) setState(() => _sections = found);
  }

  Future<void> _apply(PaymentQuery q) async {
    final sections = q.phone != _q.phone || q.year != _q.year;
    final load = _cubit.apply(q);
    if (sections) await _loadSections();
    if (mounted) setState(() {});
    await load;
  }

  // A new phone or year has other sections, so the open one closes.
  Future<void> _search(String text) => _apply((
    status: _q.status,
    phone: text.trim(),
    year: _q.year,
    serviceId: null,
  ));

  Future<void> _year(int? year) =>
      _apply((status: _q.status, phone: _q.phone, year: year, serviceId: null));

  Future<void> _status(PaymentSubmissionStatus? status) => _apply((
    status: status,
    phone: _q.phone,
    year: _q.year,
    serviceId: _q.serviceId,
  ));

  Future<void> _section(String? serviceId) => _apply((
    status: _q.status,
    phone: _q.phone,
    year: _q.year,
    serviceId: serviceId,
  ));

  List<AdminColumn<PaymentSubmission>> _columns(AdminL10n t) {
    final section = _q.serviceId;
    return [
      AdminColumn(t.payMerchant, MerchantCell.new, flex: 2),
      AdminColumn(t.payCategories, CategoryTags.new, flex: 2),
      AdminColumn(
        section == null ? t.payAmount : t.payShare(_sectionName(section)),
        (p) => ShareCell(p, section),
      ),
      AdminColumn(t.payMethod, (p) => Text(paymentMethodLabel(t, p.method))),
      AdminColumn(t.payReference, (p) => Text(p.reference), flex: 2),
      AdminColumn(t.peopleFilterStatus, (p) {
        final status = partOf(p, section)?.status ?? p.status;
        return StatusCell(
          label: paymentStatusLabel(t, status),
          tone: paymentStatusTone(status),
        );
      }),
      AdminColumn(
        t.paySubmitted,
        (p) => Text(context.when(p.createdAt)),
        flex: 2,
      ),
    ];
  }

  String _sectionName(String serviceId) {
    for (final s in _sections) {
      if (s.serviceId == serviceId) return context.local(s.serviceName);
    }
    return '';
  }

  Future<void> _open(PaymentSubmission p) async {
    final changed = await reviewPayment(context, widget.repo, p, _q.serviceId);
    if (!mounted || !changed) return;
    await Future.wait([_cubit.refresh(), _loadSections()]);
  }

  Widget _filters(BuildContext context, PagedState<PaymentSubmission> state) {
    final t = context.t;
    final q = _q;
    final thisYear = DateTime.now().year;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilterBar(
          searchHint: t.payPhoneHint,
          search: _search,
          maxLength: 20,
          filters: [
            FilterMenu<int>(
              label: t.payYear,
              options: paymentYearOptions(t.peopleFilterAny, thisYear),
              value: q.year,
              onChanged: _year,
            ),
            FilterMenu<PaymentSubmissionStatus>(
              label: t.peopleFilterStatus,
              options: paymentStatusOptions(t),
              value: q.status,
              onChanged: _status,
            ),
          ],
        ),
        FoundMerchant(phone: q.phone, payments: state.items),
        PaymentSectionsBar(
          sections: _sections,
          selected: q.serviceId,
          onSelect: _section,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return BlocProvider<PagedCubit<PaymentSubmission>>.value(
      value: _cubit,
      child: PagedTable<PaymentSubmission>(
        header: [
          ListHeading(t.payTitle),
          BlocBuilder<_Cubit, PagedState<PaymentSubmission>>(
            bloc: _cubit,
            builder: _filters,
          ),
        ],
        columns: _columns(t),
        empty: PaoEmptyState(title: t.payEmpty),
        onOpen: _open,
      ),
    );
  }
}
