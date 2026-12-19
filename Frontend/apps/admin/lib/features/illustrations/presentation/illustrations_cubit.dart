import 'package:pao_admin/features/catalog/domain/catalog_repository.dart';
import 'package:pao_admin/features/catalog/presentation/icon_picker.dart';
import 'package:pao_admin/features/illustrations/data/illustration_saver.dart';
import 'package:pao_admin/features/illustrations/domain/illustration_target.dart';
import 'package:pao_api/pao_api.dart';
import 'package:pao_core/pao_core.dart';

/// Loads the catalog for A20 and saves one illustration at a time.
class IllustrationsCubit extends LoadCubit<CatalogTree> {
  /// Creates the cubit; call [load] to start.
  IllustrationsCubit(this._repo) : super(_repo.tree);

  final CatalogRepository _repo;

  /// The repository, for the picker's library and uploads.
  CatalogRepository get repository => _repo;

  /// Saves [pick] as [target]'s illustration, then reloads the tree.
  Future<AppFailure?> save(
    CatalogTree tree,
    IllustrationTarget target,
    IconPick pick,
  ) async {
    final failure = await attempt(
      () => saveIllustration(_repo, tree, target, pick),
    );
    if (failure == null) await refresh();
    return failure;
  }
}
