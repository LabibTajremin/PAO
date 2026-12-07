import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pao_customer/features/auth/presentation/profile_setup_state.dart';
import 'package:pao_customer/features/auth/presentation/widgets/setup_step.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The text boxes of the details step.
typedef DetailControllers = ({
  TextEditingController name,
  TextEditingController nid,
  TextEditingController email,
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
        Text(t.authDetailsBody, style: _muted(context)),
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
          child: _BirthField(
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
        _GenderField(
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
}

TextStyle? _muted(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.pao.inkMuted);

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

class _BirthField extends StatelessWidget {
  const _BirthField({required this.date, required this.onTap, this.error});

  final DateTime? date;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final date = this.date;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: context.t.authBirth,
          errorText: error,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(date == null ? '' : DateFormat.yMMMd(locale).format(date)),
      ),
    );
  }
}

class _GenderField extends StatelessWidget {
  const _GenderField({
    required this.selected,
    required this.onChanged,
    required this.missing,
  });

  final String? selected;
  final ValueChanged<String> onChanged;
  final bool missing;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final options = {'male': t.authGenderMale, 'female': t.authGenderFemale};
    return Padding(
      padding: const EdgeInsets.only(bottom: PaoSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(t.authGender)),
              PaoBadge(label: t.authRequired, tone: PaoTone.accent),
            ],
          ),
          const SizedBox(height: PaoSpace.sm),
          Wrap(
            spacing: PaoSpace.sm,
            children: [
              for (final MapEntry(:key, :value) in options.entries)
                PaoChip(
                  label: value,
                  selected: key == selected,
                  onTap: () => onChanged(key),
                ),
            ],
          ),
          const SizedBox(height: PaoSpace.xs),
          Text(
            missing ? t.authGenderMissing : t.authGenderHint,
            style: missing
                ? _muted(context)?.copyWith(color: context.pao.dangerInk)
                : _muted(context),
          ),
        ],
      ),
    );
  }
}
