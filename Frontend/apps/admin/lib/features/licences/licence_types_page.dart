import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/app/services.dart';
import 'package:pao_admin/features/catalog/data/api_catalog_repository.dart';
import 'package:pao_admin/features/catalog/domain/catalog_repository.dart';
import 'package:pao_admin/features/licences/licence_type_dialog.dart';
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
          child:
              BlocBuilder<
                LoadCubit<List<LicenceType>>,
                ViewState<List<LicenceType>>
              >(
                builder: (context, state) => ViewStateView<List<LicenceType>>(
                  state: state,
                  onRetry: context.read<LoadCubit<List<LicenceType>>>().load,
                  isEmpty: (types) => types.isEmpty,
                  empty: PaoEmptyState(title: context.t.licenceTypesEmpty),
                  builder: (context, types) => Column(
                    children: [
                      for (final type in types)
                        PaoListRow(
                          title: type.name.en,
                          subtitle: type.name.bn,
                          trailing: PaoBadge(
                            label: type.active
                                ? context.t.licenceTypeOn
                                : context.t.licenceTypeOff,
                            tone: type.active
                                ? PaoTone.success
                                : PaoTone.neutral,
                          ),
                          onTap: () => _edit(context, repo, type),
                        ),
                    ],
                  ),
                ),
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
}
