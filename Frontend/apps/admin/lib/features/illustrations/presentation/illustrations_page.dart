import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/app/services.dart';
import 'package:pao_admin/features/catalog/data/api_catalog_repository.dart';
import 'package:pao_admin/features/catalog/presentation/icon_picker.dart';
import 'package:pao_admin/features/illustrations/presentation/illustrations_cubit.dart';
import 'package:pao_admin/features/illustrations/presentation/illustrations_editor.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// A20: every category, service and sub-service with the illustration the
/// apps draw now, changed one at a time beside a preview of the app.
class IllustrationsPage extends StatelessWidget {
  /// Creates the page.
  const IllustrationsPage({required this.services, super.key});

  /// App services.
  final AppServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        IllustrationsCubit(ApiCatalogRepository(services.api))..load().ignore(),
    child: BlocBuilder<IllustrationsCubit, ViewState<CatalogTree>>(
      builder: (context, state) => ConsolePage(
        title: context.t.illustrationsTitle,
        subtitle: context.t.illustrationsSubtitle,
        child: Padding(
          padding: const EdgeInsets.all(PaoSpace.xxl),
          child: ViewStateView<CatalogTree>(
            state: state,
            onRetry: context.read<IllustrationsCubit>().load,
            builder: (context, tree) => IllustrationsEditor(
              tree: tree,
              pick: () => showIconPicker(
                context,
                icons: context.read<IllustrationsCubit>().repository,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
