import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';
import 'package:pao_partner/shared/formats.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Warns on the home screen about an expired licence (M15c) or one expiring
/// within 30 days (M15). The partner keeps getting jobs either way (item 14),
/// so it is a banner, not a block, and shows nothing until the list loads.
class LicenceBanner extends StatelessWidget {
  /// Creates the banner; it needs a `LoadCubit<List<Licence>>` above it.
  const LicenceBanner({required this.now, super.key});

  /// The current time.
  final DateTime now;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<LoadCubit<List<Licence>>, ViewState<List<Licence>>>(
        builder: (context, s) {
          final licence = switch (s) {
            ViewData(:final data) => urgentLicence(data, now),
            _ => null,
          };
          return licence == null
              ? const SizedBox.shrink()
              : _banner(context, licence);
        },
      );

  Widget _banner(BuildContext context, Licence licence) {
    final t = context.t;
    final name = context.local(licence.licenceName);
    return Padding(
      padding: const EdgeInsets.only(bottom: PaoSpace.md),
      child: PaoCard(
        highlighted: licence.expired,
        onTap: () => context.push(Routes.licence(licence.serviceId)),
        child: PaoListRow(
          leading: Icon(
            Icons.badge_outlined,
            color: licence.expired ? context.pao.dangerInk : null,
          ),
          title: licence.expired
              ? t.homeLicenceExpired(name)
              : t.homeLicenceExpiring(name, context.day(licence.expiresOn!)),
        ),
      ),
    );
  }
}
