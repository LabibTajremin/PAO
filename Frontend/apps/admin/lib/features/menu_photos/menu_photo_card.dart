import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/menu_photos/menu_photo_repository.dart';
import 'package:pao_admin/features/verification/presentation/document_viewer.dart';
import 'package:pao_admin/l10n/generated/admin_localizations.dart';
import 'package:pao_admin/shared/confirm_reason.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// The label of a menu photo's [status]; "Not approved" is what the partner
/// sees too (M39).
String menuPhotoStatusLabel(AdminL10n t, MenuPhotoStatus status) =>
    switch (status) {
      MenuPhotoStatus.pending => t.menuPhotoPending,
      MenuPhotoStatus.approved => t.menuPhotoApproved,
      MenuPhotoStatus.rejected => t.menuPhotoRejected,
    };

/// One menu photo with its caterer, upload day and, while pending, approve
/// and reject.
class MenuPhotoCard extends StatelessWidget {
  /// Creates the card.
  const MenuPhotoCard({
    required this.photo,
    required this.repo,
    required this.image,
    required this.canDecide,
    this.onDecided,
    super.key,
  });

  /// Runs after each decision, so the page can recount what is pending.
  final VoidCallback? onDecided;

  /// The photo.
  final AdminMenuPhoto photo;

  /// Where decisions go.
  final MenuPhotoRepository repo;

  /// Builds the picture.
  final DocumentImageBuilder image;

  /// Whether the admin may approve and reject.
  final bool canDecide;

  Future<void> _decide(BuildContext context, {required bool approve}) async {
    final cubit = context.read<LoadCubit<List<AdminMenuPhoto>>>();
    final reason = approve
        ? ''
        : await confirmWithReason(
            context,
            title: context.t.menuPhotoRejectTitle,
            confirmLabel: context.t.verifyReject,
          );
    if (reason == null) return;
    final failure = await attempt(
      () => approve ? repo.approve(photo.id) : repo.reject(photo.id, reason),
    );
    if (failure != null && context.mounted) {
      showDone(context, context.failureText(failure)!);
    }
    onDecided?.call();
    await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final p = photo;
    return PaoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: PaoSpace.sm,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PaoRadius.md),
              child: image(p.url),
            ),
          ),
          PaoListRow(
            title: p.providerName,
            subtitle: t.menuPhotoUploaded(context.when(p.createdAt, 'd MMM y')),
            trailing: PaoBadge(label: menuPhotoStatusLabel(t, p.status)),
          ),
          if (p.rejectionReason != null)
            Text(t.verifyRejectedBecause(p.rejectionReason!)),
          if (p.status == MenuPhotoStatus.pending && canDecide)
            Wrap(
              spacing: PaoSpace.sm,
              children: [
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
            ),
        ],
      ),
    );
  }
}
