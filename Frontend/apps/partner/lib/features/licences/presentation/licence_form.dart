import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_partner/app/services.dart';
import 'package:pao_partner/features/enrolment/presentation/widgets/date_field.dart';
import 'package:pao_partner/features/licences/domain/licence_repository.dart';
import 'package:pao_partner/features/licences/presentation/licence_form_cubit.dart';
import 'package:pao_partner/features/licences/presentation/licence_photos.dart';
import 'package:pao_partner/shared/formats.dart';
import 'package:pao_partner/shared/l10n.dart';
import 'package:pao_ui/pao_ui.dart';

/// The fields of the licence form (M09b): photos, then the number and expiry,
/// pre-filled from the first photo and always editable (item 31).
class LicenceForm extends StatefulWidget {
  /// Creates the form for [licence].
  const LicenceForm({
    required this.licence,
    required this.repository,
    required this.services,
    super.key,
  });

  /// The licence on file, possibly missing.
  final Licence licence;

  /// Where it is sent.
  final LicenceRepository repository;

  /// App services.
  final AppServices services;

  @override
  State<LicenceForm> createState() => _LicenceFormState();
}

class _LicenceFormState extends State<LicenceForm> {
  late final _number = TextEditingController(text: widget.licence.number);

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => LicenceFormCubit(
      widget.repository,
      widget.services.licenceReader,
      expiresOn: expiryOf(widget.licence),
    ),
    child: BlocConsumer<LicenceFormCubit, LicenceFormState>(
      listenWhen: (a, b) => b.done || a.read != b.read,
      listener: (context, s) {
        if (s.done) return context.pop(true);
        // Like the date, a read number replaces the one on file but never
        // what the partner typed.
        final number = s.read?.number;
        final typed = _number.text.trim();
        if (number != null &&
            (typed.isEmpty || typed == widget.licence.number)) {
          _number.text = number;
        }
      },
      builder: _fields,
    ),
  );

  Widget _fields(BuildContext context, LicenceFormState s) {
    final t = context.t;
    final cubit = context.read<LicenceFormCubit>();
    final photos = widget.services.photos;
    final now = widget.services.now();
    final failure = context.failureText(s.failure);
    return ListView(
      padding: const EdgeInsets.all(PaoSpace.lg),
      children: [
        Text(
          context.local(widget.licence.licenceName),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: PaoSpace.sm),
        Text(t.licIntro),
        const SizedBox(height: PaoSpace.lg),
        LicencePhotos(
          photos: s.photos,
          onCamera: () async => await cubit.add(await photos.capture()),
          onGallery: () async => await cubit.add(await photos.pick()),
          onRemove: cubit.remove,
          onRetry: cubit.retry,
        ),
        if (s.read case final read? when !read.isEmpty) ...[
          const SizedBox(height: PaoSpace.md),
          PaoBanner(icon: Icons.auto_fix_high_outlined, message: t.licReadNote),
        ],
        if (widget.licence.asksNumber) ...[
          const SizedBox(height: PaoSpace.lg),
          PaoTextField(
            label: t.licNumber,
            controller: _number,
            onChanged: (_) => setState(() {}),
          ),
        ],
        if (widget.licence.asksExpiry) ...[
          const SizedBox(height: PaoSpace.md),
          DateField(
            label: t.licExpiry,
            value: s.expiresOn,
            onChanged: cubit.expiry,
            first: DateTime(now.year, now.month, now.day),
            last: DateTime(now.year + 20),
          ),
        ],
        if (failure != null)
          Text(failure, style: TextStyle(color: context.pao.dangerInk)),
        const SizedBox(height: PaoSpace.xl),
        PaoButton(
          label: t.licSend,
          loading: s.saving,
          onPressed: cubit.ready(widget.licence, _number.text)
              ? () => cubit.save(widget.licence, _number.text)
              : null,
        ),
      ],
    );
  }
}
