import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pao_core/src/device/push.dart';
import 'package:pao_l10n/pao_l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Explains how to make calls and booking updates pop up, with a shortcut to
/// the phone's settings (C60b customer, M37 partner). Without heads-up a
/// ringing call is easy to miss.
class HeadsUpPage extends StatelessWidget {
  /// Creates the page for [push].
  const HeadsUpPage({required this.push, super.key});

  /// The page as a route.
  static Route<void> route(PushService push) =>
      MaterialPageRoute(builder: (_) => HeadsUpPage(push: push));

  /// Opens the phone's settings.
  final PushService push;

  @override
  Widget build(BuildContext context) {
    final t = PaoL10n.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(PaoSpace.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ListView(children: _explain(context))),
              const SizedBox(height: PaoSpace.md),
              PaoButton(
                label: t.headsUpOpen,
                onPressed: () {
                  unawaited(push.openSettings());
                  Navigator.of(context).pop();
                },
              ),
              const SizedBox(height: PaoSpace.sm),
              PaoButton(
                label: t.headsUpLater,
                variant: PaoButtonVariant.ghost,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _explain(BuildContext context) {
    final t = PaoL10n.of(context);
    final text = Theme.of(context).textTheme;
    return [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CircleAvatar(
          radius: 44,
          backgroundColor: context.pao.selectedFill,
          child: Icon(
            Icons.notifications_active_outlined,
            size: 40,
            color: context.pao.selectedInk,
          ),
        ),
      ),
      const SizedBox(height: PaoSpace.xxl),
      Text(t.headsUpTitle, style: text.headlineSmall),
      const SizedBox(height: PaoSpace.md),
      Text(t.headsUpBody),
      const SizedBox(height: PaoSpace.xl),
      PaoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: PaoSpace.sm,
          children: [
            Text(t.headsUpStep1),
            Text(t.headsUpStep2),
            Text(t.headsUpStep3),
          ],
        ),
      ),
    ];
  }
}
