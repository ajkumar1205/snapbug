import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/domain/models/bug_issue.dart';

abstract class CollectionsRepository {
  Future<List<BugCollection>> getCollections();
  Future<BugCollection?> getCollectionById(String id);
  Future<BugCollection> createCollection({
    required String name,
    String packageName = '',
    String description = '',
    required int colorValue,
  });
  Future<void> updateCollection(BugCollection collection);
  Future<void> deleteCollection(String id);

  Future<List<BugIssue>> getIssuesByCollection(String collectionId);
  Future<BugIssue> createIssue(BugIssue issue);
  Future<void> updateIssue(BugIssue issue);
  Future<void> deleteIssue(BugIssue issue);

  Future<String> exportCollectionZip(BugCollection collection, List<BugIssue> issues);
}
