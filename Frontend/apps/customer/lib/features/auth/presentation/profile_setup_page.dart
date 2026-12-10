import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_customer/app/routes.dart';
import 'package:pao_customer/app/services.dart';
import 'package:pao_customer/features/auth/data/api_profile_setup_repository.dart';
import 'package:pao_customer/features/auth/domain/profile_setup_repository.dart';
import 'package:pao_customer/features/auth/presentation/profile_setup_cubit.dart';
import 'package:pao_customer/features/auth/presentation/selfie_review_page.dart';
import 'package:pao_customer/features/auth/presentation/widgets/details_section.dart';
import 'package:pao_customer/features/auth/presentation/widgets/identity_sections.dart';
import 'package:pao_customer/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// Profile set-up after the first sign-in (C05): a live selfie, the NID card,
/// then the details read from it.
class ProfileSetupPage extends StatefulWidget {
  /// Creates the page.
  const ProfileSetupPage({required this.services, this.repository, super.key});

  /// App services.
  final AppServices services;

  /// Where the profile is saved; the PAO API when null.
  final ProfileSetupRepository? repository;

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final DetailControllers _fields = (
    name: TextEditingController(),
    nid: TextEditingController(),
    email: TextEditingController(),
    present: TextEditingController(),
    permanent: TextEditingController(),
  );

  @override
  void dispose() {
    _fields.name.dispose();
    _fields.nid.dispose();
    _fields.email.dispose();
    _fields.present.dispose();
    _fields.permanent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProfileSetupCubit(
      widget.repository ??
          ApiProfileSetupRepository(
            widget.services.api,
            onSaved: widget.services.gate.saved,
          ),
      widget.services.nidReader,
    ),
    child: BlocConsumer<ProfileSetupCubit, ProfileSetupState>(
      listenWhen: (a, b) => b.done || a.read != b.read,
      listener: (context, s) =>
          s.done ? context.go(Routes.location) : _fill(s.read),
      builder: _form,
    ),
  );

  Widget _form(BuildContext context, ProfileSetupState s) {
    final cubit = context.read<ProfileSetupCubit>();
    final failure = context.failureText(s.failure);
    return Scaffold(
      appBar: PaoAppBar(title: context.t.authProfileTitle),
      body: ListView(
        padding: const EdgeInsets.all(PaoSpace.xl),
        children: [
          Text(
            context.t.authVerifyTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: PaoSpace.sm),
          Text(context.t.authProfileBody),
          SelfieSection(state: s, onTake: () => _selfie(cubit)),
          CardSection(
            state: s,
            onTake: ({required front}) async => await cubit.side(
              await widget.services.photos.capture(),
              front: front,
            ),
          ),
          DetailsSection(
            state: s,
            fields: _fields,
            onBirth: () => _birth(cubit, s.dateOfBirth),
            onGender: cubit.gender,
          ),
          if (failure != null)
            Text(failure, style: TextStyle(color: context.pao.dangerInk)),
          const SizedBox(height: PaoSpace.xl),
          PaoButton(
            label: context.common.actionContinue,
            loading: s.saving,
            onPressed: () =>
                cubit.save(_typed(), widget.services.locale.value.languageCode),
          ),
          const SizedBox(height: PaoSpace.md),
          Text(
            context.t.authEditLater,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.pao.inkMuted),
          ),
        ],
      ),
    );
  }

  SetupText _typed() => (
    name: _fields.name.text,
    nid: _fields.nid.text,
    email: _fields.email.text,
    present: _fields.present.text,
    permanent: _fields.permanent.text,
  );

  /// Takes selfies until one is kept or the camera is cancelled.
  Future<void> _selfie(ProfileSetupCubit cubit) async {
    while (true) {
      final photo = await widget.services.photos.capture(selfie: true);
      if (photo == null || !mounted) return;
      if (await _review(photo)) return cubit.selfie(photo);
    }
  }

  Future<bool> _review(Uint8List photo) async =>
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => SelfieReviewPage(photo: photo)),
      ) ??
      false;

  Future<void> _birth(ProfileSetupCubit cubit, DateTime? current) async {
    final now = widget.services.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
    );
    if (picked != null) cubit.birth(picked);
  }

  /// Copies what the card gave into boxes the customer has not typed in.
  void _fill(NidDetails? read) {
    void put(TextEditingController box, String? value) {
      if (value != null && box.text.trim().isEmpty) box.text = value;
    }

    put(_fields.name, read?.name);
    put(_fields.nid, read?.number);
    // The card's address is the permanent one, and usually where they live.
    put(_fields.permanent, read?.address);
    put(_fields.present, read?.address);
  }
}
