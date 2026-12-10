import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/licences/data/api_licence_repository.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';
import 'package:pao_partner/features/licences/presentation/licence_form.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Adds or renews the licence one service asks for (M09b). It loads the list
/// so the page also opens from a link or a reminder notification.
class LicenceFormPage extends StatelessWidget {
  /// Creates the page for [serviceId].
  const LicenceFormPage({
    required this.services,
    required this.serviceId,
    this.repository,
    super.key,
  });

  /// App services.
  final AppServices services;

  /// The service the licence is for.
  final String serviceId;

  /// Where licences are kept; the PAO API when null.
  final LicenceRepository? repository;

  @override
  Widget build(BuildContext context) {
    final repo = repository ?? ApiLicenceRepository(services.api);
    return BlocProvider(
      create: (_) => LoadCubit<List<Licence>>(repo.list)..load().ignore(),
      child: Scaffold(
        appBar: PaoAppBar(title: context.t.licTitle),
        body: BlocBuilder<LoadCubit<List<Licence>>, ViewState<List<Licence>>>(
          builder: (context, s) => ViewStateView<List<Licence>>(
            state: s,
            onRetry: context.read<LoadCubit<List<Licence>>>().load,
            isEmpty: (all) => !all.any((l) => l.serviceId == serviceId),
            empty: PaoEmptyState(title: context.t.licGone),
            builder: (_, all) => LicenceForm(
              licence: all.firstWhere((l) => l.serviceId == serviceId),
              repository: repo,
              services: services,
            ),
          ),
        ),
      ),
    );
  }
}
