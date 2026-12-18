import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/app/services.dart';
import 'package:pao_admin/features/catalog/data/api_catalog_repository.dart';
import 'package:pao_admin/features/catalog/domain/catalog_repository.dart';
import 'package:pao_admin/features/licences/licence_type_dialog.dart';
import 'package:pao_admin/features/licences/licence_type_table.dart';
import 'package:pao_admin/features/licences/reminder_section.dart';
import 'package:pao_admin/features/settings/data/api_settings_repository.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Licence types services may ask for (A12 in Figma, ADR-0050), under the
/// catalog's screen.
class LicenceTypesPage extends StatelessWidget {
  /// Creates the page.
  const LicenceTypesPage({required this.services, super.key});

  /// App services.
  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final repo = ApiCatalogRepository(services.api);
    return BlocProvider(
      create: (_) => LoadCubit<List<LicenceType>>(repo.licenceTypes).loading(),
      child: Builder(
        builder: (context) => ConsolePage(
          title: context.t.licenceTypesTitle,
          subtitle: context.t.licenceTypesSubtitle,
          actions: [
            PaoButton(
              label: context.t.licenceTypeNew,
              icon: Icons.add,
              expand: false,
              onPressed: () => _edit(context, repo, null),
            ),
          ],
          child: ListView(
            children: [
              BlocBuilder<
                LoadCubit<List<LicenceType>>,
                ViewState<List<LicenceType>>
              >(
                builder: (context, state) => ViewStateView<List<LicenceType>>(
                  state: state,
                  onRetry: context.read<LoadCubit<List<LicenceType>>>().load,
                  isEmpty: (types) => types.isEmpty,
                  empty: PaoEmptyState(title: context.t.licenceTypesEmpty),
                  builder: (context, types) => LicenceTypeTable(
                    types: types,
                    onOpen: (type) => _edit(context, repo, type),
                    onToggle: (type) => _toggle(context, repo, type),
                  ),
                ),
              ),
              if (services.permissions.can('settings:read')) ...[
                const SizedBox(height: PaoSpace.xl),
                ReminderSection(
                  repository: ApiSettingsRepository(services.api),
                  canEdit: services.permissions.can('settings:manage'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    CatalogRepository repo,
    LicenceType? type,
  ) async {
    final cubit = context.read<LoadCubit<List<LicenceType>>>();
    final saved = await showLicenceTypeDialog(context, repo: repo, type: type);
    if (saved ?? false) await cubit.load();
  }

  Future<void> _toggle(
    BuildContext context,
    CatalogRepository repo,
    LicenceType type,
  ) async {
    final cubit = context.read<LoadCubit<List<LicenceType>>>();
    await repo.saveLicenceType(
      type.id,
      LicenceTypeInput(
        name: type.name,
        active: !type.active,
        issuedBy: type.issuedBy,
        asksNumber: type.asksNumber,
        asksExpiry: type.asksExpiry,
      ),
    );
    await cubit.load();
  }
}
