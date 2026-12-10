import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Shows the selfie just taken (C05c); pops true to keep it, false to retake.
class SelfieReviewPage extends StatelessWidget {
  /// Creates the page for [photo].
  const SelfieReviewPage({required this.photo, super.key});

  /// The selfie.
  final Uint8List photo;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: PaoAppBar(title: context.t.authSelfieReviewTitle),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PaoSpace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(PaoRadius.xl),
                  child: Image.memory(photo, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: PaoSpace.xl),
              Text(
                context.t.authSelfieReviewBody,
                style: text.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: PaoSpace.xl),
              Row(
                children: [
                  Expanded(
                    child: PaoButton(
                      label: context.t.authRetake,
                      variant: PaoButtonVariant.outline,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: PaoSpace.md),
                  Expanded(
                    child: PaoButton(
                      label: context.t.authSelfieOk,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
