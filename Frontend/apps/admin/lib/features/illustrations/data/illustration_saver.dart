import 'package:pao_admin/features/catalog/domain/catalog_repository.dart';
import 'package:pao_admin/features/catalog/presentation/icon_picker.dart';
import 'package:pao_admin/features/catalog/presentation/service_draft.dart';
import 'package:pao_admin/features/catalog/presentation/sub_service_draft.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_api/pao_api.dart';

/// Saves [pick] as [target]'s illustration and leaves every other field as
/// [tree] has it: the catalog API replaces a whole item, not one field.
Future<void> saveIllustration(
  CatalogRepository repo,
  CatalogTree tree,
  IllustrationTarget target,
  IconPick pick,
) {
  // An upload keeps the old key as the fallback the apps draw if it fails.
  final (:key, :url) = pick;
  final services = [for (final c in tree.categories) ...c.services];
  final keep = key ?? target.iconKey;
  return switch (target.level) {
    IllustrationLevel.category => _category(
      repo,
      tree.categories.firstWhere((c) => c.id == target.id),
      keep,
      url,
    ),
    IllustrationLevel.service => _service(
      repo,
      services.firstWhere((s) => s.id == target.id),
      keep,
      url,
    ),
    IllustrationLevel.subService => _subService(
      repo,
      [for (final s in services) ...?s.subServices]
          .firstWhere((sub) => sub.id == target.id),
      keep,
      url,
    ),
  };
}

Future<void> _category(
  CatalogRepository repo,
  Category c,
  String key,
  String? url,
) => repo.saveCategory(
  c.id,
  CategoryInput(
    name: c.name,
    iconKey: key,
    iconUrl: url,
    sortOrder: c.sortOrder,
    published: c.published,
  ),
);

Future<void> _service(
  CatalogRepository repo,
  Service s,
  String key,
  String? url,
) {
  final draft = ServiceDraft(s);
  draft.icon.text = key;
  draft.iconUrl.value = url;
  final input = draft.toInput();
  draft.dispose();
  return repo.saveService(s.id, input);
}

Future<void> _subService(
  CatalogRepository repo,
  SubService sub,
  String key,
  String? url,
) {
  final draft = SubServiceDraft(sub.serviceId, sub);
  draft.icon.text = key;
  draft.iconUrl.value = url;
  final input = draft.toInput();
  draft.dispose();
  return repo.saveSubService(sub.id, input);
}
