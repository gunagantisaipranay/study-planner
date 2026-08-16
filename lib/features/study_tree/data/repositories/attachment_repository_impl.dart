import 'package:drift/drift.dart';

import '../../domain/entities/attachment.dart';
import '../../domain/repositories/attachment_repository.dart';
import '../local/study_planner_database.dart';

class AttachmentRepositoryImpl implements AttachmentRepository {
  AttachmentRepositoryImpl(this._database);

  final StudyPlannerDatabase _database;

  @override
  Future<Attachment> createAttachment({
    required String studyItemId,
    required String fileName,
    required String filePath,
    required String fileType,
    required int fileSize,
  }) async {
    final createdAt = DateTime.now();

    final companion = AttachmentTableCompanion(
      studyItemId: Value(studyItemId),
      fileName: Value(fileName),
      filePath: Value(filePath),
      fileType: Value(fileType),
      fileSize: Value(fileSize),
      createdAt: Value(createdAt),
    );

    final row = await _database.into(_database.attachmentTable).insertReturning(
      companion,
    );
    return _mapRowToEntity(row);
  }

  @override
  Future<Attachment?> getAttachment(int id) async {
    final row = await (_database.select(_database.attachmentTable)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();

    if (row == null) {
      return null;
    }
    return _mapRowToEntity(row);
  }

  @override
  Future<List<Attachment>> getAttachmentsForStudyItem(
    String studyItemId,
  ) async {
    final rows = await (_database.select(_database.attachmentTable)
          ..where((tbl) => tbl.studyItemId.equals(studyItemId))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.createdAt),
          ]))
        .get();

    return rows.map(_mapRowToEntity).toList();
  }

  @override
  Future<void> deleteAttachment(int id) async {
    await (_database.delete(_database.attachmentTable)
          ..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  Attachment _mapRowToEntity(AttachmentTableData row) {
    return Attachment(
      id: row.id,
      studyItemId: row.studyItemId,
      fileName: row.fileName,
      filePath: row.filePath,
      fileType: row.fileType,
      fileSize: row.fileSize,
      createdAt: row.createdAt,
    );
  }
}
