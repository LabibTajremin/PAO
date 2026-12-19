import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/features/licences/reminder_card.dart';
import 'package:pao_admin/features/licences/reminder_rules.dart';
import 'package:pao_admin/features/settings/domain/settings_repository.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// Loads the two reminder settings and shows [ReminderCard]; nothing while
/// they load or when they are missing, so the licence table stays usable.
class ReminderSection extends StatelessWidget {
  /// Creates the section.
  const ReminderSection({
    required this.repository,
    required this.canEdit,
    super.key,
  });

  /// Reads and changes settings.
  final SettingsRepository repository;

  /// The admin holds `settings:manage`.
  final bool canEdit;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LoadCubit<List<Setting>>(repository.settings).loading(),
    child: BlocBuilder<LoadCubit<List<Setting>>, ViewState<List<Setting>>>(
      builder: (context, state) {
        final items = switch (state) {
          ViewData(:final data) => data,
          _ => const <Setting>[],
        };
        final values = {for (final s in items) s.key: s.value};
        final days = values[reminderDaysKey];
        final repeat = int.tryParse(values[reminderRepeatKey] ?? '');
        if (days == null || repeat == null) return const SizedBox.shrink();
        return ReminderCard(
          days: parseReminderDays(days),
          repeat: repeat,
          canEdit: canEdit,
          onSave: (picked, gap) => attempt(() async {
            await repository.updateSetting(
              reminderDaysKey,
              formatReminderDays(picked),
            );
            await repository.updateSetting(reminderRepeatKey, '$gap');
          }),
        );
      },
    ),
  );
}
