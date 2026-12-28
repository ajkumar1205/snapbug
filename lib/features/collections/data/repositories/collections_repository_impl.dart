import 'package:snapbug/core/utils/file_utils.dart';
import 'package:snapbug/features/collections/data/datasources/collections_local_datasource.dart';
import 'package:snapbug/features/collections/data/services/collection_export_service.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/domain/models/bug_issue.dart';
import 'package:snapbug/features/collections/domain/repositories/collections_repository.dart';
import 'package:uuid/uuid.dart';

class CollectionsRepositoryImpl implements CollectionsRepository {
  CollectionsRepositoryImpl(this._localDataSource, this._exportService);

  final CollectionsLocalDataSource _localDataSource;
  final CollectionExportService _exportService;
  final _uuid = const Uuid();

  @override
  Future<List<BugCollection>> getCollections() =>
      _localDataSource.getCollections();

  @override
  Future<BugCollection?> getCollectionById(String id) =>
      _localDataSource.getCollectionById(id);

  @override
  Future<BugCollection> createCollection({
    required String name,
    String packageName = '',
    String description = '',
    required int colorValue,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final collection = BugCollection(
      id: _uuid.v4(),
      name: name.trim(),
      packageName: packageName.trim(),
      description: description.trim(),
      colorValue: colorValue,
      createdAt: now,
      updatedAt: now,
    );
    await _localDataSource.insertCollection(collection);
    return collection;
  }

  @override
  Future<void> updateCollection(BugCollection collection) async {
    final updated = collection.copyWith(
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _localDataSource.updateCollection(updated);
  }

  @override
  Future<void> deleteCollection(String id) async {
    final issues = await _localDataSource.getIssuesByCollection(id);
    for (final issue in issues) {
      await FileUtils.safeDeleteIssueFolder(issue.id);
    }
    await _localDataSource.deleteCollection(id);
  }

  @override
  Future<List<BugIssue>> getIssuesByCollection(String collectionId) =>
      _localDataSource.getIssuesByCollection(collectionId);

  @override
  Future<BugIssue> createIssue(BugIssue issue) async {
    await _localDataSource.insertIssue(issue);
    await _localDataSource.touchCollection(
      issue.collectionId,
      DateTime.now().millisecondsSinceEpoch,
    );
    return issue;
  }

  @override
  Future<void> updateIssue(BugIssue issue) async {
    await _localDataSource.updateIssue(issue);
    await _localDataSource.touchCollection(
      issue.collectionId,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<void> deleteIssue(BugIssue issue) async {
    await _localDataSource.deleteIssue(issue.id);
    await FileUtils.safeDeleteIssueFolder(issue.id);
    await _localDataSource.touchCollection(
      issue.collectionId,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<String> exportCollectionZip(
    BugCollection collection,
    List<BugIssue> issues,
  ) {
    return _exportService.exportAsZip(collection, issues);
  }
}
