import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pao_admin/app/routes.dart';
import 'package:pao_admin/features/catalog/presentation/catalog_labels.dart';
import 'package:pao_admin/shared/console_formats.dart';
import 'package:pao_admin/shared/l10n.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_ui/pao_ui.dart';

/// One category of the tree with its services and their sub-services.
class CategoryTile extends StatelessWidget {
  /// Creates the tile.
  const CategoryTile({
    required this.category,
    required this.onEdit,
    this.licences = const {},
    super.key,
  });

  /// Licence type names by id, for each service's licence line.
  final Map<String, LocalizedText> licences;

  /// The category.
  final Category category;

  /// Opens the category form.
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final other = context.lang == 'bn' ? category.name.en : category.name.bn;
    return PaoCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        initiallyExpanded: true,
        shape: const Border(),
        leading: PaoIconTile.service(
          iconKey: category.iconKey,
          iconUrl: category.iconUrl,
          size: 40,
        ),
        title: Text(context.local(category.name)),
        subtitle: Text(
          t.catalogCategoryLine(
            other,
            context.count(category.sortOrder),
            context.count(category.services.length),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PublishedBadge(published: category.published),
            IconButton(
              tooltip: t.catalogEditCategory,
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
          ],
        ),
        children: [
          for (final s in category.services)
            _ServiceRow(service: s, licences: licences),
          _AddService(categoryId: category.id),
        ],
      ),
    );
  }
}

class _AddService extends StatelessWidget {
  const _AddService({required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.all(PaoSpace.sm),
      child: TextButton.icon(
        icon: const Icon(Icons.add),
        label: Text(context.t.catalogNewService),
        onPressed: () =>
            context.go('${Routes.serviceOf('new')}?category=$categoryId'),
      ),
    ),
  );
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.service, required this.licences});

  final Map<String, LocalizedText> licences;

  final Service service;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final subs = service.subServices ?? const <SubService>[];
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          leading: PaoIconTile.service(
            iconKey: service.iconKey,
            iconUrl: service.iconUrl,
            size: 40,
          ),
          title: Text(context.local(service.name)),
          subtitle: Text(
            [
              modelLabel(t, service.serviceModel),
              levelName(t, service.requiredLevel),
              ?_licence(context),
            ].join(' · '),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PublishedBadge(published: service.published),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: () => context.go(Routes.serviceOf(service.id)),
        ),
        for (final sub in subs) _SubServiceLine(sub: sub),
      ],
    );
  }

  /// "Licence: Required (Electrical licence)", or null when none is asked.
  String? _licence(BuildContext context) {
    final t = context.t;
    final rule = switch (service.licenceRequirement) {
      LicenceRequirement.required_ => t.catalogLicenceRequired,
      LicenceRequirement.optional => t.catalogLicenceOptional,
      _ => null,
    };
    if (rule == null) return null;
    final name = licences[service.licenceTypeId];
    final type = name == null ? '' : ' (${context.local(name)})';
    return '${t.catalogLicence}: $rule$type';
  }
}

class _SubServiceLine extends StatelessWidget {
  const _SubServiceLine({required this.sub});

  final SubService sub;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(72, 0, PaoSpace.lg, PaoSpace.sm),
    child: Row(
      spacing: PaoSpace.md,
      children: [
        Expanded(child: Text(context.local(sub.name))),
        Text(
          '${context.money(sub.price)} ${unitLabel(context.t, sub.unit)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (!sub.published) PublishedBadge(published: sub.published),
      ],
    ),
  );
}
