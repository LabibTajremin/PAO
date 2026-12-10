import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/features/booking/presentation/bazar_list_cubit.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The optional photo of a handwritten Bazar list (C71).
class BazarPhoto extends StatelessWidget {
  /// Creates the block over the list [state].
  const BazarPhoto({required this.state, required this.photos, super.key});

  /// The list being written.
  final BazarListState state;

  /// Camera and gallery.
  final PhotoSource photos;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BazarListCubit>();
    final photo = state.photo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.t.bazarPhotoTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: PaoSpace.sm),
        if (photo == null)
          Row(
            children: [
              _pick(
                context.t.reportTakePhoto,
                Icons.photo_camera_outlined,
                photos.capture,
              ),
              const SizedBox(width: PaoSpace.sm),
              _pick(
                context.t.reportChoosePhoto,
                Icons.photo_library_outlined,
                photos.pick,
              ),
            ],
          )
        else
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(PaoRadius.sm),
                child: Image.memory(
                  photo,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: PaoSpace.sm),
              _status(context, cubit),
              const Spacer(),
              IconButton(
                tooltip: context.t.bazarPhotoRemove,
                icon: const Icon(Icons.delete_outline),
                onPressed: cubit.removePhoto,
              ),
            ],
          ),
      ],
    );
  }

  Widget _pick(
    String label,
    IconData icon,
    Future<Uint8List?> Function() take,
  ) => Expanded(
    child: Builder(
      builder: (context) => PaoButton(
        label: label,
        icon: icon,
        variant: PaoButtonVariant.outline,
        onPressed: () async {
          final cubit = context.read<BazarListCubit>();
          await cubit.photo(await take());
        },
      ),
    ),
  );

  Widget _status(BuildContext context, BazarListCubit cubit) {
    if (state.photoFailed) {
      return IconButton(
        tooltip: context.t.bazarPhotoFailed,
        icon: Icon(Icons.refresh, color: context.pao.dangerInk),
        onPressed: cubit.retryPhoto,
      );
    }
    if (state.photoId == null) {
      return const SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Icon(Icons.check_circle, color: context.pao.successInk);
  }
}
