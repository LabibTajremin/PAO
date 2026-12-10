import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pao_ui/pao_ui.dart';

/// A numbered step of set-up (C05) with an optional "Required" badge.
class SetupStep extends StatelessWidget {
  /// Creates the step.
  const SetupStep({
    required this.title,
    required this.children,
    this.badge,
    this.error,
    super.key,
  });

  /// The step title, e.g. "1 · Live selfie".
  final String title;

  /// The badge beside the title.
  final String? badge;

  /// What is missing in this step.
  final String? error;

  /// The step's content.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    final error = this.error;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: PaoSpace.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleMedium)),
              if (badge != null) PaoBadge(label: badge, tone: PaoTone.accent),
            ],
          ),
          const SizedBox(height: PaoSpace.md),
          ...children,
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: PaoSpace.sm),
              child: Text(
                error,
                style: text.bodySmall?.copyWith(color: context.pao.dangerInk),
              ),
            ),
        ],
      ),
    );
  }
}

/// A photo slot: a thumbnail once taken, a camera icon before.
class PhotoTile extends StatelessWidget {
  /// Creates the tile.
  const PhotoTile({
    required this.photo,
    required this.title,
    required this.subtitle,
    required this.onTap,
    super.key,
  });

  /// The photo, if taken.
  final Uint8List? photo;

  /// The title.
  final String title;

  /// The line under the title.
  final String subtitle;

  /// Opens the camera.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bytes = photo;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaoSpace.sm),
      child: PaoCard(
        onTap: onTap,
        padding: const EdgeInsets.all(PaoSpace.md),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(PaoRadius.md),
              child: SizedBox.square(
                dimension: 56,
                child: bytes == null
                    ? ColoredBox(
                        color: context.pao.paper,
                        child: Icon(
                          Icons.photo_camera_outlined,
                          color: context.pao.action,
                        ),
                      )
                    : Image.memory(bytes, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: PaoSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(
                      color: context.pao.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (bytes != null)
              Icon(Icons.check_circle, color: context.pao.action),
          ],
        ),
      ),
    );
  }
}
