import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Small grey text under the set-up fields.
TextStyle? mutedText(BuildContext context) =>
    Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.pao.inkMuted);

/// The date of birth, opened in a date picker.
class BirthField extends StatelessWidget {
  /// Creates the field.
  const BirthField({
    required this.date,
    required this.onTap,
    this.error,
    super.key,
  });

  /// The chosen date.
  final DateTime? date;

  /// Opens the picker.
  final VoidCallback onTap;

  /// Why the date is needed.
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

/// Male or female, required.
class GenderField extends StatelessWidget {
  /// Creates the field.
  const GenderField({
    required this.selected,
    required this.onChanged,
    required this.missing,
    super.key,
  });

  /// `male`, `female` or null.
  final String? selected;

  /// Chooses a gender.
  final ValueChanged<String> onChanged;

  /// Whether set-up was tried without one.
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
                ? mutedText(context)?.copyWith(color: context.pao.dangerInk)
                : mutedText(context),
          ),
        ],
      ),
    );
  }
}
