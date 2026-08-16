import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'study_item_table.dart';

part 'study_planner_database.g.dart';

@DriftDatabase(tables: [StudyItemTable])
class StudyPlannerDatabase extends _$StudyPlannerDatabase {
  StudyPlannerDatabase() : super(_openConnection());

  StudyPlannerDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  Future<StudyItemTableData?> getStudyItemById(String id) {
    return (select(
      studyItemTable,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
  }

  Future<List<StudyItemTableData>> getStudyItemsByParentId(String parentId) {
    return (select(studyItemTable)
          ..where((tbl) => tbl.parentId.equals(parentId))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.sortOrder),
            (tbl) => OrderingTerm.asc(tbl.createdAt),
          ]))
        .get();
  }

  Future<List<StudyItemTableData>> getAllStudyItemRows() {
    return (select(studyItemTable)..orderBy([
          (tbl) => OrderingTerm.asc(tbl.parentId),
          (tbl) => OrderingTerm.asc(tbl.sortOrder),
          (tbl) => OrderingTerm.asc(tbl.createdAt),
        ]))
        .get();
  }

  static LazyDatabase _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dir.path, 'study_planner.db');
      return NativeDatabase(File(dbPath));
    });
  }
}
