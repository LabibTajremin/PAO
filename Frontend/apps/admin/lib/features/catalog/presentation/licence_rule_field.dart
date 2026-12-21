import 'package:flutter/material.dart';
import 'package:pao_admin/features/catalog/presentation/service_draft.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// Whether partners of the service show a licence, and which (A11 in Figma,
/// ADR-0050).
class LicenceRuleField extends StatelessWidget {
  /// Creates the field.
  const LicenceRuleField({
    required this.draft,
    required this.types,
    required this.onChanged,
    super.key,
  });

  /// The form values.
  final ServiceDraft draft;

  /// Every licence type.
  final List<LicenceType> types;

  /// Rebuilds the form after a change.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    // An inactive type stays listed while the service still uses it.
    final offered = [
      for (final type in types)
        if (type.active || type.id == draft.licenceTypeId) type,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PaoSpace.sm,
      children: [
        Text(t.catalogLicence, style: Theme.of(context).textTheme.titleSmall),
        PaoSegmented<LicenceRequirement>(
          segments: {
            LicenceRequirement.off: t.catalogLicenceOff,
            LicenceRequirement.optional: t.catalogLicenceOptional,
            LicenceRequirement.required_: t.catalogLicenceRequired,
          },
          selected: draft.licence,
          onChanged: (v) {
            draft.licence = v;
            onChanged();
          },
        ),
        if (draft.licence != LicenceRequirement.off)
          DropdownButtonFormField<String>(
            initialValue: draft.licenceTypeId,
            decoration: InputDecoration(
              labelText: t.catalogLicenceType,
              errorText: draft.licenceError,
            ),
            items: [
              for (final type in offered)
                DropdownMenuItem(value: type.id, child: Text(type.name.en)),
            ],
            onChanged: (v) {
              draft.licenceTypeId = v;
              onChanged();
            },
          ),
        if (_chosen(offered) case final type?)
          Text(
            t.catalogLicenceGives(
              [
                t.catalogLicencePhotos,
                if (type.asksNumber) t.catalogLicenceNumberItem,
                if (type.asksExpiry) t.catalogLicenceExpiryItem,
              ].join(', '),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  LicenceType? _chosen(List<LicenceType> offered) {
    if (draft.licence == LicenceRequirement.off) return null;
    for (final type in offered) {
      if (type.id == draft.licenceTypeId) return type;
    }
    return null;
  }
}
