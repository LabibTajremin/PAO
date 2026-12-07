import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/licences/licence_review_repository.dart';
import 'package:pao_admin/features/verification/domain/verification_repository.dart';
import 'package:pao_admin/features/verification/presentation/document_viewer.dart';
import 'package:pao_admin/l10n/generated/admin_localizations.dart';
import 'package:pao_admin/shared/confirm_reason.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// The partner's licences on the review page: the typed number and date next
/// to the photos, with approve and reject (A13, item 31, ADR-0050).
class LicenceReview extends StatelessWidget {
  /// Creates the section.
  const LicenceReview({
    required this.providerId,
    required this.repo,
    required this.documents,
    required this.canDecide,
    this.image = networkDocument,
    super.key,
  });

  /// The partner.
  final String providerId;

  /// Where licences come from.
  final LicenceReviewRepository repo;

  /// Where signed photo URLs come from.
  final VerificationRepository documents;

  /// Whether the admin may approve and reject.
  final bool canDecide;

  /// Builds the photos.
  final DocumentImageBuilder image;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        LoadCubit<List<Licence>>(() => repo.list(providerId)).loading(),
    child: BlocBuilder<LoadCubit<List<Licence>>, ViewState<List<Licence>>>(
      builder: (context, state) => switch (state) {
        ViewData(:final data) when data.isNotEmpty => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: PaoSpace.md,
          children: [
            Text(
              context.t.licenceReviewTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final l in data) _LicenceCard(licence: l, section: this),
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    ),
  );
}

class _LicenceCard extends StatelessWidget {
  const _LicenceCard({required this.licence, required this.section});

  final Licence licence;
  final LicenceReview section;

  Future<void> _decide(BuildContext context, {required bool approve}) async {
    final cubit = context.read<LoadCubit<List<Licence>>>();
    final s = section;
    final id = licence.serviceId;
    final reason = approve
        ? ''
        : await confirmWithReason(
            context,
            title: context.t.licenceRejectTitle,
            confirmLabel: context.t.verifyReject,
          );
    if (reason == null) return;
    final failure = await attempt(
      () => approve
          ? s.repo.approve(s.providerId, id)
          : s.repo.reject(s.providerId, id, reason),
    );
    if (failure != null && context.mounted) {
      showDone(context, context.failureText(failure)!);
    }
    await cubit.refresh();
  }

  Future<void> _photos(BuildContext context, String typed) =>
      showPaoDialog<void>(
        context: context,
        builder: (_) => DocumentsDialog(
          title: typed,
          repo: section.documents,
          image: section.image,
          documents: [
            for (final (i, id) in licence.mediaIds.indexed)
              (mediaId: id, label: context.t.licencePhoto(i + 1)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final l = licence;
    final date = l.expiresOn == null
        ? '—'
        : context.day(l.expiresOn!, 'd MMM y');
    final typed = t.licenceTyped(l.number ?? '—', date);
    final pending = l.status == LicenceStatus.pending;
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: PaoSpace.sm,
        children: [
          PaoListRow(
            title: '${l.serviceName.en} · ${l.licenceName.en}',
            subtitle: typed,
            trailing: PaoBadge(
              label: l.expired ? t.licenceExpired : _status(t, l.status),
              tone: l.expired ? PaoTone.danger : PaoTone.neutral,
            ),
          ),
          Wrap(
            spacing: PaoSpace.sm,
            children: [
              if (l.mediaIds.isNotEmpty)
                PaoButton(
                  label: t.licencePhotos(l.mediaIds.length),
                  variant: PaoButtonVariant.outline,
                  expand: false,
                  onPressed: () => _photos(context, typed),
                ),
              if (pending && section.canDecide) ...[
                PaoButton(
                  label: t.verifyApprove,
                  expand: false,
                  onPressed: () => _decide(context, approve: true),
                ),
                PaoButton(
                  label: t.verifyReject,
                  variant: PaoButtonVariant.danger,
                  expand: false,
                  onPressed: () => _decide(context, approve: false),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

String _status(AdminL10n t, LicenceStatus status) => switch (status) {
  LicenceStatus.missing => t.licenceStatusMissing,
  LicenceStatus.pending => t.licenceStatusPending,
  LicenceStatus.approved => t.licenceStatusApproved,
  LicenceStatus.rejected => t.licenceStatusRejected,
};
