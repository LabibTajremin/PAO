import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/catering/data/api_catering_repository.dart';
import 'package:pao_partner/features/catering/presentation/menu_photos_cubit.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Menu photos (M39): each one waits for review; customers see approved only.
class MenuPhotosPage extends StatelessWidget {
  /// Creates the page.
  const MenuPhotosPage({required this.services, super.key});

  /// App services.
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final photos = services.photos;
    return BlocProvider(
      create: (_) =>
          MenuPhotosCubit(ApiCateringRepository(services.api))..load().ignore(),
      child: Scaffold(
        appBar: PaoAppBar(title: context.t.catPhotosTitle),
        body: BlocBuilder<MenuPhotosCubit, MenuPhotosState>(
          builder: (context, s) {
            final cubit = context.read<MenuPhotosCubit>();
            return ViewStateView<List<MenuPhoto>>(
              state: s.view,
              onRetry: cubit.load,
              builder: (_, list) => ListView(
                padding: const EdgeInsets.all(PaoSpace.lg),
                children: [
                  Text(context.t.catPhotosHint),
                  const SizedBox(height: PaoSpace.md),
                  for (final p in list)
                    _PhotoRow(photo: p, onRemove: () => cubit.remove(p.id)),
                  if (s.uploading > 0)
                    const Center(child: CircularProgressIndicator()),
                  if (s.failure != null)
                    Text(
                      context.failureText(s.failure)!,
                      style: TextStyle(color: context.pao.dangerInk),
                    ),
                  const SizedBox(height: PaoSpace.md),
                  PaoButton(
                    label: context.t.licTakePhoto,
                    variant: PaoButtonVariant.soft,
                    onPressed: () async =>
                        await cubit.add(await photos.capture()),
                  ),
                  const SizedBox(height: PaoSpace.sm),
                  PaoButton(
                    label: context.t.licFromGallery,
                    variant: PaoButtonVariant.soft,
                    onPressed: () async => await cubit.add(await photos.pick()),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow({required this.photo, required this.onRemove});

  final MenuPhoto photo;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final label = switch (photo.status) {
      MenuPhotoStatus.approved => t.catApproved,
      MenuPhotoStatus.rejected => t.catRejected,
      MenuPhotoStatus.pending => t.catPending,
    };
    return PaoListRow(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(PaoRadius.sm),
        child: Image.network(
          photo.url,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
        ),
      ),
      title: label,
      subtitle: photo.rejectionReason,
      trailing: IconButton(
        tooltip: t.licRemovePhoto,
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemove,
      ),
    );
  }
}
