import 'package:flutter/material.dart';
import 'package:pao_admin/features/catalog/domain/catalog_repository.dart';
import 'package:pao_admin/features/catalog/presentation/localized_fields.dart';
import 'package:pao_admin/shared/form_checks.dart';
import 'package:pao_admin/shared/form_dialog.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';
import 'package:pao_ui/pao_ui.dart';

/// Opens the licence type form: a new type when [type] is null. Resolves with
/// true once saved.
Future<bool?> showLicenceTypeDialog(
  BuildContext context, {
  required CatalogRepository repo,
  LicenceType? type,
}) => showPaoDialog<bool>(
  context: context,
  builder: (_) => _LicenceTypeDialog(repo: repo, type: type),
);

class _LicenceTypeDialog extends StatefulWidget {
  const _LicenceTypeDialog({required this.repo, this.type});

  final CatalogRepository repo;
  final LicenceType? type;

  @override
  State<_LicenceTypeDialog> createState() => _LicenceTypeDialogState();
}

class _LicenceTypeDialogState extends State<_LicenceTypeDialog> {
  late final _name = LocalizedInput(widget.type?.name);
  late final _issuer = LocalizedInput(widget.type?.issuedBy);
  late bool _active = widget.type?.active ?? true;
  late bool _asksNumber = widget.type?.asksNumber ?? true;
  late bool _asksExpiry = widget.type?.asksExpiry ?? true;
  final _errors = FormErrors();
  var _busy = false;
  AppFailure? _failure;

  @override
  void dispose() {
    _name.dispose();
    _issuer.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    _name.check(context.t, _errors);
    _issuer.check(context.t, _errors, optional: true);
    if (!_errors.isEmpty) return setState(() {});
    setState(() => _busy = true);
    try {
      await widget.repo.saveLicenceType(
        widget.type?.id,
        LicenceTypeInput(
          name: _name.value,
          active: _active,
          issuedBy: _issuer.isBlank ? null : _issuer.value,
          asksNumber: _asksNumber,
          asksExpiry: _asksExpiry,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      setState(() {
        _busy = false;
        _failure = AppFailure.from(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return FormDialog(
      title: widget.type == null ? t.licenceTypeNew : t.licenceTypeEdit,
      busy: _busy,
      onSave: _save,
      children: [
        LocalizedFields(input: _name, label: t.catalogName, errors: _errors),
        LocalizedFields(
          input: _issuer,
          label: t.licenceTypeIssuedBy,
          errors: _errors,
        ),
        _toggle(
          t.licenceTypeAsksNumber,
          t.licenceTypeAsksNumberHint,
          _asksNumber,
          (v) => _asksNumber = v,
        ),
        _toggle(
          t.licenceTypeAsksExpiry,
          t.licenceTypeAsksExpiryHint,
          _asksExpiry,
          (v) => _asksExpiry = v,
        ),
        _toggle(
          t.licenceTypeActive,
          t.licenceTypeActiveHint,
          _active,
          (v) => _active = v,
        ),
        if (_failure != null) FormError(context.failureText(_failure)!),
      ],
    );
  }

  Widget _toggle(
    String title,
    String hint,
    bool value,
    ValueChanged<bool> set,
  ) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: Text(hint),
    value: value,
    onChanged: (v) => setState(() => set(v)),
  );
}
