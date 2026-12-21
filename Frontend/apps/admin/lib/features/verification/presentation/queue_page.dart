import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/verification/domain/verification_repository.dart';
import 'package:pao_admin/features/verification/presentation/formats.dart';
import 'package:pao_admin/features/verification/presentation/labels.dart';
import 'package:pao_admin/features/verification/presentation/page_header.dart';
import 'package:pao_admin/features/verification/presentation/section_strip.dart';
import 'package:pao_admin/shared/filter_bar.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/no_match.dart';
import 'package:pao_admin/shared/paged_table.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Providers waiting for document review by section, oldest first, with
/// search by name or phone (A05, A17).
class QueuePage extends StatefulWidget {
  /// Creates the page over [repo].
  const QueuePage({required this.repo, super.key});

  /// Where the queue comes from.
  final VerificationRepository repo;

  @override
  State<QueuePage> createState() => _QueuePageState();
}

/// Who the queue is about. Only partners send documents; customers are
/// checked by phone code, so their side explains that instead of a table.
enum _Audience { partners, customers }

class _QueuePageState extends State<QueuePage> {
  _Audience _audience = _Audience.partners;
  ItemType? _item;
  String _text = '';

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PageHeader(
        title: context.t.verifyQueueTitle,
        actions: [
          PaoButton(
            label: context.t.menuPhotosTitle,
            icon: Icons.restaurant_menu,
            variant: PaoButtonVariant.outline,
            expand: false,
            onPressed: () => context.go(Routes.menuPhotos),
          ),
        ],
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: PaoSegmented<_Audience>(
          segments: {
            _Audience.partners: context.t.verifyAudiencePartners,
            _Audience.customers: context.t.verifyAudienceCustomers,
          },
          selected: _audience,
          onChanged: (a) => setState(() => _audience = a),
        ),
      ),
      const SizedBox(height: PaoSpace.lg),
      if (_audience == _Audience.customers)
        Expanded(
          child: PaoEmptyState(
            icon: Icons.phone_iphone,
            title: context.t.verifyCustomersNone,
          ),
        )
      else
        ..._partners(context),
    ],
  );

  List<Widget> _partners(BuildContext context) => [
    SectionStrip(
      repo: widget.repo,
      selected: _item,
      onSelect: (item) => setState(() => _item = item),
      onClaim: _claim,
    ),
    Expanded(
      child: BlocProvider(
        key: ValueKey((_item, _text)),
        create: (_) => PagedCubit<VerificationQueueItem>(
          (cursor) => widget.repo.queue(
            itemType: _item,
            text: _text.isEmpty ? null : _text,
            cursor: cursor,
          ),
        ).loading(),
        child: PagedTable<VerificationQueueItem>(
          header: [
            FilterBar(
              search: (text) => setState(() => _text = text.trim()),
              searchHint: context.t.verifySearchHint,
            ),
          ],
          columns: _columns(context),
          empty: _text.isEmpty
              ? PaoEmptyState(
                  icon: Icons.task_alt,
                  title: context.t.verifyQueueEmpty,
                )
              : const NoMatch(),
          onOpen: (row) => context.go(Routes.reviewOf(row.providerId)),
        ),
      ),
    ),
  ];

  // "Claim next" opens the claimed provider; an empty section says so.
  Future<void> _claim(ItemType type) async {
    final id = await widget.repo.claim(type);
    if (!mounted) return;
    if (id == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.t.verifySectionClear)));
      return;
    }
    context.go(Routes.reviewOf(id));
  }

  List<AdminColumn<VerificationQueueItem>> _columns(BuildContext context) {
    final t = context.t;
    return [
      AdminColumn(t.verifyColProvider, (r) => Text(r.name), flex: 2),
      AdminColumn(t.verifyColPhone, (r) => Text(r.phone), flex: 2),
      AdminColumn(
        t.verifyColServices,
        (r) => Text(
          (r.services ?? []).map((s) => context.local(s.name)).join(', '),
        ),
        flex: 2,
      ),
      AdminColumn(
        t.verifyColPending,
        (r) => _PendingItems(r.pendingItems),
        flex: 3,
      ),
      AdminColumn(
        t.verifyColWaiting,
        (r) => Text(
          waitedLabel(t, r.ageHours),
          style: TextStyle(
            color: waitedColor(r.ageHours, context.pao),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ];
  }
}

class _PendingItems extends StatelessWidget {
  const _PendingItems(this.items);

  final List<ItemType> items;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: PaoSpace.xs,
    runSpacing: PaoSpace.xs,
    children: [for (final i in items) PaoBadge(label: itemLabel(context.t, i))],
  );
}
