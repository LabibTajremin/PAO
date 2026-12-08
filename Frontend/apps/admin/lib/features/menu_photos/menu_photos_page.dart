import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/menu_photos/menu_photo_card.dart';
import 'package:pao_admin/features/menu_photos/menu_photo_repository.dart';
import 'package:pao_admin/features/verification/domain/verification_repository.dart';
import 'package:pao_admin/features/verification/presentation/document_viewer.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_admin/shared/ops/layout.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Caterers' menu photos by status, oldest first; customers see a photo only
/// once it is approved here (A14, item 23, ADR-0051).
class MenuPhotosPage extends StatefulWidget {
  /// Creates the page.
  const MenuPhotosPage({
    required this.repo,
    required this.permissions,
    this.image = networkDocument,
    super.key,
  });

  /// Where the photos come from.
  final MenuPhotoRepository repo;

  /// Decides whether the admin may approve and reject.
  final PermissionService permissions;

  /// Builds a photo.
  final DocumentImageBuilder image;

  @override
  State<MenuPhotosPage> createState() => _MenuPhotosPageState();
}

class _MenuPhotosPageState extends State<MenuPhotosPage> {
  MenuPhotoStatus _status = MenuPhotoStatus.pending;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return ConsolePage(
      title: t.menuPhotosTitle,
      subtitle: t.menuPhotosSubtitle,
      actions: [BackLink(label: t.verifyQueueTitle, to: Routes.verification)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PaoSpace.xxl),
            child: PaoSegmented<MenuPhotoStatus>(
              segments: {
                for (final s in MenuPhotoStatus.values)
                  s: menuPhotoStatusLabel(t, s),
              },
              selected: _status,
              onChanged: (s) => setState(() => _status = s),
            ),
          ),
          Expanded(
            child: BlocProvider(
              key: ValueKey(_status),
              create: (_) => LoadCubit<List<AdminMenuPhoto>>(
                () => widget.repo.list(_status),
              ).loading(),
              child: _Grid(page: widget),
            ),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.page});

  final MenuPhotosPage page;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        LoadCubit<List<AdminMenuPhoto>>,
        ViewState<List<AdminMenuPhoto>>
      >(
        builder: (context, state) => ViewStateView<List<AdminMenuPhoto>>(
          state: state,
          onRetry: context.read<LoadCubit<List<AdminMenuPhoto>>>().load,
          isEmpty: (photos) => photos.isEmpty,
          empty: PaoEmptyState(
            icon: Icons.task_alt,
            title: context.t.menuPhotosEmpty,
          ),
          builder: (context, photos) => GridView.extent(
            padding: const EdgeInsets.all(PaoSpace.xxl),
            maxCrossAxisExtent: 320,
            mainAxisSpacing: PaoSpace.md,
            crossAxisSpacing: PaoSpace.md,
            childAspectRatio: 0.72,
            children: [
              for (final p in photos)
                MenuPhotoCard(
                  photo: p,
                  repo: page.repo,
                  image: page.image,
                  canDecide: page.permissions.can(reviewPermission),
                ),
            ],
          ),
        ),
      );
}
