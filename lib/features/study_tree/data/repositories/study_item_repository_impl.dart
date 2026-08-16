import 'dart:math';

import 'package:drift/drift.dart';

import '../../domain/entities/study_item.dart';
import '../../domain/repositories/study_item_repository.dart';
import '../local/study_planner_database.dart';

class StudyItemRepositoryImpl implements StudyItemRepository {
  StudyItemRepositoryImpl(this._database);

  final StudyPlannerDatabase _database;

  @override
  Future<StudyItem> createStudyItem({
    required String title,
    String? parentId,
    String notes = '',
    bool isCompleted = false,
    int sortOrder = 0,
  }) async {
    final createdAt = DateTime.now();
    final itemId = _generateId();

    final companion = StudyItemTableCompanion(
      id: Value(itemId),
      parentId: Value(parentId),
      title: Value(title),
      notes: Value(notes),
      isCompleted: Value(isCompleted),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(createdAt),
    );

    final row = await _database
        .into(_database.studyItemTable)
        .insertReturning(companion);
    return _mapRowToEntity(row);
  }

  @override
  Future<StudyItem?> getStudyItem(String id) async {
    final row = await _database.getStudyItemById(id);
    if (row == null) {
      return null;
    }
    return _mapRowToEntity(row);
  }

  @override
  Future<List<StudyItem>> getAllStudyItems() async {
    final rows = await _database.getAllStudyItemRows();
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<List<StudyItem>> getChildren(String parentId) async {
    final rows = await _database.getStudyItemsByParentId(parentId);
    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<StudyItem> updateStudyItem(StudyItem studyItem) async {
    final updatedAt = DateTime.now();
    final updatedItem = studyItem.copyWith(updatedAt: updatedAt);

    await (_database.update(
      _database.studyItemTable,
    )..where((tbl) => tbl.id.equals(updatedItem.id))).write(
      StudyItemTableCompanion(
        id: Value(updatedItem.id),
        parentId: Value(updatedItem.parentId),
        title: Value(updatedItem.title),
        notes: Value(updatedItem.notes),
        isCompleted: Value(updatedItem.isCompleted),
        sortOrder: Value(updatedItem.sortOrder),
        createdAt: Value(updatedItem.createdAt),
        updatedAt: Value(updatedItem.updatedAt),
      ),
    );

    return updatedItem;
  }

  @override
  Future<void> deleteStudyItem(String id) async {
    await (_database.delete(
      _database.studyItemTable,
    )..where((tbl) => tbl.id.equals(id))).go();
  }

  StudyItem _mapRowToEntity(StudyItemTableData row) {
    return StudyItem(
      id: row.id,
      parentId: row.parentId,
      title: row.title,
      notes: row.notes,
      isCompleted: row.isCompleted,
      sortOrder: row.sortOrder,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  String _generateId() {
    final random = Random();
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final suffix = random.nextInt(1 << 31);
    return '$timestamp-$suffix';
  }
}
