import 'package:snapbug/core/database/app_database.dart';
import 'package:snapbug/features/collections/domain/models/bug_collection.dart';
import 'package:snapbug/features/collections/domain/models/bug_issue.dart';

class CollectionsLocalDataSource {
  Future<List<BugCollection>> getCollections() async {
    final db = await AppDatabase.instance;
    final rows = await db.rawQuery('''
      SELECT c.*,
        COUNT(i.id) AS issue_count,
        SUM(CASE WHEN i.audio_path IS NOT NULL AND i.audio_path != '' THEN 1 ELSE 0 END) AS audio_count
      FROM collections c
      LEFT JOIN issues i ON i.collection_id = c.id
      GROUP BY c.id
      ORDER BY c.updated_at DESC
    ''');
    return rows.map(BugCollection.fromDbMap).toList();
  }

  Future<BugCollection?> getCollectionById(String id) async {
    final db = await AppDatabase.instance;
    final rows = await db.rawQuery('''
      SELECT c.*,
        COUNT(i.id) AS issue_count,
        SUM(CASE WHEN i.audio_path IS NOT NULL AND i.audio_path != '' THEN 1 ELSE 0 END) AS audio_count
      FROM collections c
      LEFT JOIN issues i ON i.collection_id = c.id
      WHERE c.id = ?
      GROUP BY c.id
      LIMIT 1
    ''', [id]);
    if (rows.isEmpty) return null;
    return BugCollection.fromDbMap(rows.first);
  }

  Future<void> insertCollection(BugCollection collection) async {
    final db = await AppDatabase.instance;
    await db.insert('collections', collection.toDbMap());
  }

  Future<void> updateCollection(BugCollection collection) async {
    final db = await AppDatabase.instance;
    await db.update(
      'collections',
      collection.toDbMap(),
      where: 'id = ?',
      whereArgs: [collection.id],
    );
  }

  Future<void> touchCollection(String collectionId, int timestamp) async {
    final db = await AppDatabase.instance;
    await db.update(
      'collections',
      {'updated_at': timestamp},
      where: 'id = ?',
      whereArgs: [collectionId],
    );
  }

  Future<void> deleteCollection(String id) async {
    final db = await AppDatabase.instance;
    await db.delete('collections', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<BugIssue>> getIssuesByCollection(String collectionId) async {
    final db = await AppDatabase.instance;
    final rows = await db.query(
      'issues',
      where: 'collection_id = ?',
      whereArgs: [collectionId],
      orderBy: 'created_at DESC',
    );
    return rows.map(BugIssue.fromDbMap).toList();
  }

  Future<void> insertIssue(BugIssue issue) async {
    final db = await AppDatabase.instance;
    await db.insert('issues', issue.toDbMap());
  }

  Future<void> updateIssue(BugIssue issue) async {
    final db = await AppDatabase.instance;
    await db.update(
      'issues',
      issue.toDbMap(),
      where: 'id = ?',
      whereArgs: [issue.id],
    );
  }

  Future<void> deleteIssue(String id) async {
    final db = await AppDatabase.instance;
    await db.delete('issues', where: 'id = ?', whereArgs: [id]);
  }
}
