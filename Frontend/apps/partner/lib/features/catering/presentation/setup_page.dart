import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_partner/app/routes.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/catering/data/api_catering_repository.dart';
import 'package:pao_partner/features/catering/presentation/catering_labels.dart';
import 'package:pao_partner/features/catering/presentation/setup_cubit.dart';
import 'package:pao_partner/shared/formats.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Caterer setup (M38): order types, cooking days, reach and minimums.
class SetupPage extends StatelessWidget {
  /// Creates the page.
  const SetupPage({required this.services, super.key});

  /// App services.
  final AppServices services;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        SetupCubit(ApiCateringRepository(services.api))..load().ignore(),
    child: Scaffold(
      appBar: PaoAppBar(title: context.t.catSetupTitle),
      body: BlocConsumer<SetupCubit, SetupState>(
        listenWhen: (a, b) => b.saved && !a.saved,
        listener: (context, _) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(context.t.catSaved))),
        buildWhen: (a, b) => a.view.runtimeType != b.view.runtimeType,
        builder: (context, s) => ViewStateView<CatererSetup>(
          state: s.view,
          onRetry: context.read<SetupCubit>().load,
          builder: (_, setup) => _Form(setup: setup),
        ),
      ),
    ),
  );
}

class _Form extends StatefulWidget {
  const _Form({required this.setup});

  final CatererSetup setup;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final _boxes = TextEditingController(text: '${widget.setup.minBoxes}');
  late final _guests = TextEditingController(text: '${widget.setup.minGuests}');

  @override
  void dispose() {
    _boxes.dispose();
    _guests.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (t, cubit) = (context.t, context.read<SetupCubit>());
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return BlocBuilder<SetupCubit, SetupState>(
      builder: (context, s) => ListView(
        padding: const EdgeInsets.all(PaoSpace.lg),
        children: [
          if (!widget.setup.saved)
            PaoBanner(icon: Icons.info_outline, message: t.catNew),
          SwitchListTile(
            title: Text(t.catOffice),
            value: s.office,
            onChanged: (on) => cubit.office(on: on),
          ),
          SwitchListTile(
            title: Text(t.catParty),
            value: s.party,
            onChanged: (on) => cubit.party(on: on),
          ),
          if (!(s.office || s.party))
            Text(t.catPickType, style: TextStyle(color: context.pao.dangerInk)),
          const SizedBox(height: PaoSpace.md),
          Text(t.catDays, style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: PaoSpace.xs,
            children: [
              for (var d = 0; d < 7; d++)
                FilterChip(
                  label: Text(dayLabel(d, context.lang)),
                  selected: s.days.contains(d),
                  onSelected: (_) => cubit.day(d),
                ),
            ],
          ),
          const SizedBox(height: PaoSpace.md),
          Text(t.catRadius(context.count(s.radiusKm))),
          Slider(
            value: s.radiusKm.toDouble(),
            min: 1,
            max: 15,
            divisions: 14,
            label: context.count(s.radiusKm),
            onChanged: cubit.radius,
          ),
          PaoTextField(
            label: t.catMinBoxes,
            controller: _boxes,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            error: s.badBoxes ? t.catBadBoxes : null,
            onChanged: cubit.boxes,
          ),
          const SizedBox(height: PaoSpace.md),
          PaoTextField(
            label: t.catMinGuests,
            controller: _guests,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            error: s.badGuests ? t.catBadGuests : null,
            onChanged: cubit.guests,
          ),
          if (s.failure != null)
            Text(
              context.failureText(s.failure)!,
              style: TextStyle(color: context.pao.dangerInk),
            ),
          const SizedBox(height: PaoSpace.lg),
          PaoButton(
            label: t.catSave,
            loading: s.saving,
            onPressed: s.input == null ? null : cubit.save,
          ),
          const SizedBox(height: PaoSpace.sm),
          PaoButton(
            label: t.catPhotosTitle,
            variant: PaoButtonVariant.outline,
            onPressed: () =>
                context.push(Routes.profilePage('catering/photos')),
          ),
        ],
      ),
    );
  }
}
