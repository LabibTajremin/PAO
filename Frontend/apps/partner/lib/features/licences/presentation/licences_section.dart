import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/licences/presentation/licence_labels.dart';
import 'package:pao_partner/shared/formats.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The licences on the documents page (M31): one row per service that asks
/// for one, opening the licence form (M09b). Shows nothing while loading, on
/// failure or when no service asks for a licence; the documents above matter
/// more.
class LicencesSection extends StatelessWidget {
  /// Creates the section; it needs a `LoadCubit<List<Licence>>` above it.
  const LicencesSection({required this.now, super.key});

  /// The current time, for the expiry text.
  final DateTime now;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LoadCubit<List<Licence>>, ViewState<List<Licence>>>(
        builder: (context, s) => switch (s) {
          ViewData(:final data) when data.isNotEmpty => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: PaoSpace.lg),
              Text(
                context.t.licSectionTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final licence in data) _row(context, licence),
            ],
          ),
          _ => const SizedBox.shrink(),
        },
      );

  Widget _row(BuildContext context, Licence licence) => PaoListRow(
    title: context.local(licence.licenceName),
    subtitle: licenceLines(context, licence, now).join('\n'),
    trailing: PaoBadge(
      label: licenceStatusLabel(context.t, licence),
      tone: licenceStatusTone(licence),
    ),
    onTap: () => _open(context, licence.serviceId),
  );

  Future<void> _open(BuildContext context, String serviceId) async {
    final list = context.read<LoadCubit<List<Licence>>>();
    await context.push(Routes.licence(serviceId));
    await list.refresh();
  }
}
