import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pao_customer/features/auth/presentation/profile_setup_state.dart';
import 'package:pao_customer/features/auth/presentation/widgets/detail_fields.dart';
import 'package:pao_customer/features/auth/presentation/widgets/setup_step.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The text boxes of the details step.
typedef DetailControllers = ({
  TextEditingController name,
  TextEditingController nid,
  TextEditingController email,
  TextEditingController present,
  TextEditingController permanent,
});

/// Step 3 of set-up (C05): details read from the NID, all editable, plus
/// gender and an optional email.
class DetailsSection extends StatelessWidget {
  /// Creates the section.
  const DetailsSection({
    required this.state,
    required this.fields,
    required this.onBirth,
    required this.onGender,
    super.key,
  });

  /// The set-up state.
  final ProfileSetupState state;

  /// The text boxes.
  final DetailControllers fields;

  /// Opens the date picker.
  final VoidCallback onBirth;

  /// Chooses a gender.
  final ValueChanged<String> onGender;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final read = state.read;
    final p = state.problems;
    String? fromNid(Object? value) => value == null ? null : t.authFromNid;
    return SetupStep(
      title: t.authStepDetails,
      children: [
        Text(t.authDetailsBody, style: mutedText(context)),
        const SizedBox(height: PaoSpace.md),
        _Field(
          chip: fromNid(read?.name),
          child: PaoTextField(
            label: t.authProfileName,
            controller: fields.name,
            error: p.contains(SetupProblem.name)
                ? t.authProfileNameInvalid
                : null,
          ),
        ),
        _Field(
          chip: fromNid(read?.dateOfBirth),
          child: BirthField(
            date: state.dateOfBirth,
            onTap: onBirth,
            error: p.contains(SetupProblem.birth) ? t.authBirthMissing : null,
          ),
        ),
        _Field(
          chip: fromNid(read?.number),
          child: PaoTextField(
            label: t.authNidNumber,
            controller: fields.nid,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            error: p.contains(SetupProblem.nid) ? t.authNidInvalid : null,
          ),
        ),
        _Field(
          chip: null,
          child: _address(t.authPresentAddress, fields.present),
        ),
        _Field(
          chip: fromNid(read?.address),
          child: _address(t.authPermanentAddress, fields.permanent),
        ),
        GenderField(
          selected: state.gender,
          onChanged: onGender,
          missing: p.contains(SetupProblem.gender),
        ),
        PaoTextField(
          label: t.authEmail,
          controller: fields.email,
          keyboardType: TextInputType.emailAddress,
          error: p.contains(SetupProblem.email) ? t.authEmailInvalid : null,
        ),
      ],
    );
  }

  /// Up to 300 characters, the most the profile keeps.
  Widget _address(String label, TextEditingController controller) =>
      PaoTextField(
        label: label,
        controller: controller,
        maxLines: 2,
        inputFormatters: [LengthLimitingTextInputFormatter(300)],
      );
}

class _Field extends StatelessWidget {
  const _Field({required this.chip, required this.child});

  final String? chip;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final chip = this.chip;
    return Padding(
      padding: const EdgeInsets.only(bottom: PaoSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (chip != null)
            PaoBadge(label: chip, tone: PaoTone.success, icon: Icons.check),
          child,
        ],
      ),
    );
  }
}
