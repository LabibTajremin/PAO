import 'package:flutter/material.dart';
import 'package:pao_partner/features/licences/presentation/licence_form_cubit.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The licence photos (M09b): a thumbnail each, with remove, upload progress
/// and retry, then the camera and gallery buttons.
class LicencePhotos extends StatelessWidget {
  /// Creates the strip.
  const LicencePhotos({
    required this.photos,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
    required this.onRetry,
    super.key,
  });

  /// The photos so far.
  final List<LicencePhoto> photos;

  /// Opens the camera.
  final VoidCallback onCamera;

  /// Opens the gallery.
  final VoidCallback onGallery;

  /// Removes a photo.
  final ValueChanged<int> onRemove;

  /// Uploads a failed photo again.
  final ValueChanged<int> onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        spacing: PaoSpace.sm,
        runSpacing: PaoSpace.sm,
        children: [
          for (final (i, photo) in photos.indexed) _thumb(context, i, photo),
        ],
      ),
      const SizedBox(height: PaoSpace.md),
      Row(
        children: [
          Expanded(
            child: PaoButton(
              label: context.t.licTakePhoto,
              variant: PaoButtonVariant.soft,
              onPressed: onCamera,
            ),
          ),
          const SizedBox(width: PaoSpace.sm),
          Expanded(
            child: PaoButton(
              label: context.t.licFromGallery,
              variant: PaoButtonVariant.soft,
              onPressed: onGallery,
            ),
          ),
        ],
      ),
    ],
  );

  Widget _thumb(BuildContext context, int index, LicencePhoto photo) {
    final failed = photo.failure != null;
    return SizedBox.square(
      dimension: 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(PaoRadius.md),
            child: Image.memory(photo.bytes, fit: BoxFit.cover),
          ),
          if (failed)
            Material(
              color: context.pao.dangerInk.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(PaoRadius.md),
              child: InkWell(
                onTap: () => onRetry(index),
                child: Tooltip(
                  message: context.t.licUploadFailed,
                  child: const Icon(Icons.refresh_rounded, color: Colors.white),
                ),
              ),
            )
          else if (photo.mediaId == null)
            const Center(child: CircularProgressIndicator()),
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              tooltip: context.t.licRemovePhoto,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => onRemove(index),
            ),
          ),
        ],
      ),
    );
  }
}
