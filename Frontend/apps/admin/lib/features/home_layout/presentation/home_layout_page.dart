import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pao_admin/app/services.dart';
import 'package:pao_admin/features/home_layout/data/api_home_layout_repository.dart';
import 'package:pao_admin/features/home_layout/presentation/home_layout_cubit.dart';
import 'package:pao_admin/features/home_layout/presentation/home_layout_list.dart';
import 'package:pao_admin/features/home_layout/presentation/home_preview.dart';
import 'package:pao_admin/shared/console_page.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Width of the live preview, close to a phone's.
const _previewWidth = 380.0;

/// A15 and A15b: the home tiles of the customer and partner apps, with a
/// preview drawn from the unsaved order.
class HomeLayoutPage extends StatelessWidget {
  /// Creates the page.
  const HomeLayoutPage({required this.services, super.key});

  /// App services.
  final AppServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = HomeLayoutCubit(ApiHomeLayoutRepository(services.api));
      unawaited(cubit.open(HomeApp.customer));
      return cubit;
    },
    child: BlocBuilder<HomeLayoutCubit, HomeLayoutState>(
      builder: (context, state) {
        final cubit = context.read<HomeLayoutCubit>();
        return ConsolePage(
          title: context.t.homeLayoutTitle,
          subtitle: context.t.homeLayoutSubtitle,
          actions: [
            PaoButton(
              label: context.common.actionSave,
              icon: Icons.check,
              expand: false,
              loading: state.saving,
              onPressed: state.dirty ? () => _save(context, cubit) : null,
            ),
          ],
          child: Padding(
            padding: const EdgeInsets.all(PaoSpace.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PaoSegmented<HomeApp>(
                  segments: {
                    HomeApp.customer: context.t.homeLayoutCustomer,
                    HomeApp.partner: context.t.homeLayoutPartner,
                  },
                  selected: state.app,
                  onChanged: cubit.open,
                ),
                const SizedBox(height: PaoSpace.lg),
                Expanded(child: _body(context, state)),
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _body(BuildContext context, HomeLayoutState state) =>
      ViewStateView<HomeLayoutState>(
        state: switch (state) {
          HomeLayoutState(items: null, failure: final AppFailure f) =>
            ViewFailure(f),
          HomeLayoutState(items: null) => const ViewLoading(),
          _ => ViewData(state),
        },
        onRetry: () => context.read<HomeLayoutCubit>().open(state.app),
        builder: _editor,
      );

  Widget _editor(BuildContext context, HomeLayoutState state) {
    final failure = context.failureText(state.failure);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              if (failure != null)
                Text(failure, style: TextStyle(color: context.pao.dangerInk)),
              Expanded(child: HomeLayoutList(state: state)),
            ],
          ),
        ),
        const SizedBox(width: PaoSpace.xl),
        SizedBox(
          width: _previewWidth,
          child: SingleChildScrollView(child: HomePreview(state: state)),
        ),
      ],
    );
  }

  Future<void> _save(BuildContext context, HomeLayoutCubit cubit) async {
    final failure = await cubit.save();
    if (failure == null && context.mounted) {
      showDone(context, context.t.homeLayoutSaved);
    }
  }
}
