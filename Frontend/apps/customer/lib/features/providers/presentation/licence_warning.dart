import 'package:flutter/material.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// C11b: warns that the partner's licence has lapsed; they can still be booked
/// (ADR-0050). Reports whether the customer goes on.
Future<bool> confirmLapsedLicence(BuildContext context) async {
  final t = context.t;
  final go = await showPaoSheet<bool>(
    context,
    title: t.provLicenceWarnTitle,
    child: Builder(
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.provLicenceWarnBody),
          const SizedBox(height: PaoSpace.xl),
          PaoButton(
            label: t.provLicenceWarnGo,
            onPressed: () => Navigator.of(sheet).pop(true),
          ),
          PaoButton(
            label: t.provLicenceWarnBack,
            variant: PaoButtonVariant.ghost,
            onPressed: () => Navigator.of(sheet).pop(false),
          ),
        ],
      ),
    ),
  );
  return go ?? false;
}
