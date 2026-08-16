import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

import 'package:study_planner/features/study_tree/data/local/study_planner_database.dart';
import 'package:study_planner/features/study_tree/data/repositories/attachment_repository_impl.dart';
import 'package:study_planner/features/study_tree/data/repositories/study_item_repository_impl.dart';

void main() {
  Future<StudyPlannerDatabase> openTestDatabase() async {
    final database = StudyPlannerDatabase.forTesting(NativeDatabase.memory());
    return database;
  }

  test('creates an attachment', () async {
    final database = await openTestDatabase();
    final studyItemRepository = StudyItemRepositoryImpl(database);
    final attachmentRepository = AttachmentRepositoryImpl(database);

    final studyItem = await studyItemRepository.createStudyItem(title: 'Calculus');

    final created = await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Calculus.pdf',
      filePath: '/attachments/calculus.pdf',
      fileType: 'application/pdf',
      fileSize: 4096,
    );

    expect(created.id, isNonNegative);
    expect(created.studyItemId, studyItem.id);
    expect(created.fileName, 'Calculus.pdf');
    expect(created.fileType, 'application/pdf');
    expect(created.fileSize, 4096);

    await database.close();
  });

  test('retrieves an attachment by id', () async {
    final database = await openTestDatabase();
    final studyItemRepository = StudyItemRepositoryImpl(database);
    final attachmentRepository = AttachmentRepositoryImpl(database);

    final studyItem = await studyItemRepository.createStudyItem(title: 'Statistics');
    final created = await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Data.csv',
      filePath: '/attachments/data.csv',
      fileType: 'text/csv',
      fileSize: 1024,
    );

    final fetched = await attachmentRepository.getAttachment(created.id);

    expect(fetched != null, isTrue);
    expect(fetched!.id, created.id);
    expect(fetched.fileName, 'Data.csv');

    await database.close();
  });

  test('retrieves all attachments for a StudyItem', () async {
    final database = await openTestDatabase();
    final studyItemRepository = StudyItemRepositoryImpl(database);
    final attachmentRepository = AttachmentRepositoryImpl(database);

    final studyItem = await studyItemRepository.createStudyItem(title: 'Physics');
    await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Calculus.pdf',
      filePath: '/attachments/calculus.pdf',
      fileType: 'application/pdf',
      fileSize: 1024,
    );
    await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Formula Sheet.pdf',
      filePath: '/attachments/formula_sheet.pdf',
      fileType: 'application/pdf',
      fileSize: 2048,
    );

    final attachments = await attachmentRepository.getAttachmentsForStudyItem(
      studyItem.id,
    );

    expect(attachments.length, 2);
    expect(
      attachments.map((attachment) => attachment.fileName).toList(),
      ['Calculus.pdf', 'Formula Sheet.pdf'],
    );

    await database.close();
  });

  test('supports multiple attachments for one StudyItem', () async {
    final database = await openTestDatabase();
    final studyItemRepository = StudyItemRepositoryImpl(database);
    final attachmentRepository = AttachmentRepositoryImpl(database);

    final studyItem = await studyItemRepository.createStudyItem(title: 'Algebra');
    await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Algebra.pdf',
      filePath: '/attachments/algebra.pdf',
      fileType: 'application/pdf',
      fileSize: 900,
    );
    await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Important Problems.docx',
      filePath: '/attachments/problems.docx',
      fileType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      fileSize: 1700,
    );

    final attachments = await attachmentRepository.getAttachmentsForStudyItem(
      studyItem.id,
    );

    expect(attachments.length, 2);
    expect(
      attachments.map((attachment) => attachment.fileName),
      containsAll(['Algebra.pdf', 'Important Problems.docx']),
    );

    await database.close();
  });

  test('keeps attachments isolated by StudyItem', () async {
    final database = await openTestDatabase();
    final studyItemRepository = StudyItemRepositoryImpl(database);
    final attachmentRepository = AttachmentRepositoryImpl(database);

    final firstStudyItem = await studyItemRepository.createStudyItem(
      title: 'Biology',
    );
    final secondStudyItem = await studyItemRepository.createStudyItem(
      title: 'History',
    );

    await attachmentRepository.createAttachment(
      studyItemId: firstStudyItem.id,
      fileName: 'Biology.pdf',
      filePath: '/attachments/biology.pdf',
      fileType: 'application/pdf',
      fileSize: 500,
    );
    await attachmentRepository.createAttachment(
      studyItemId: secondStudyItem.id,
      fileName: 'Timeline.pdf',
      filePath: '/attachments/timeline.pdf',
      fileType: 'application/pdf',
      fileSize: 700,
    );

    final firstAttachments = await attachmentRepository.getAttachmentsForStudyItem(
      firstStudyItem.id,
    );
    final secondAttachments = await attachmentRepository.getAttachmentsForStudyItem(
      secondStudyItem.id,
    );

    expect(firstAttachments.length, 1);
    expect(secondAttachments.length, 1);
    expect(firstAttachments.single.studyItemId, firstStudyItem.id);
    expect(secondAttachments.single.studyItemId, secondStudyItem.id);

    await database.close();
  });

  test('deletes an attachment removes its database record', () async {
    final database = await openTestDatabase();
    final studyItemRepository = StudyItemRepositoryImpl(database);
    final attachmentRepository = AttachmentRepositoryImpl(database);

    final studyItem = await studyItemRepository.createStudyItem(title: 'Reading');
    final created = await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Notes.txt',
      filePath: '/attachments/notes.txt',
      fileType: 'text/plain',
      fileSize: 250,
    );

    await attachmentRepository.deleteAttachment(created.id);

    final fetched = await attachmentRepository.getAttachment(created.id);
    expect(fetched == null, isTrue);

    await database.close();
  });

  test('deleting a StudyItem cascades attachment rows', () async {
    final database = await openTestDatabase();
    final studyItemRepository = StudyItemRepositoryImpl(database);
    final attachmentRepository = AttachmentRepositoryImpl(database);

    final studyItem = await studyItemRepository.createStudyItem(title: 'Chemistry');
    final attachment = await attachmentRepository.createAttachment(
      studyItemId: studyItem.id,
      fileName: 'Formula Sheet.pdf',
      filePath: '/attachments/formula_sheet.pdf',
      fileType: 'application/pdf',
      fileSize: 1100,
    );

    await studyItemRepository.deleteStudyItem(studyItem.id);

    final remaining = await attachmentRepository.getAttachment(attachment.id);
    expect(remaining == null, isTrue);

    await database.close();
  });

  test('foreign keys remain enabled when reopening an existing schema-version-2 database',
      () async {
    final dbPath = p.join(
      Directory.systemTemp.path,
      'study_planner_fk_reopen_${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    final dbFile = File(dbPath);
    final originalExecutor = NativeDatabase(dbFile);
    final original = StudyPlannerDatabase.forTesting(originalExecutor);

    try {
      final repo = StudyItemRepositoryImpl(original);
      await repo.createStudyItem(title: 'Reopened subject');
      await original.close();

      final reopenedExecutor = NativeDatabase(dbFile);
      final reopened = StudyPlannerDatabase.forTesting(reopenedExecutor);
      try {
        await expectLater(
          () => reopened.into(reopened.attachmentTable).insert(
            AttachmentTableCompanion(
              studyItemId: const Value('missing-study-item-id'),
              fileName: const Value('ghost.txt'),
              filePath: const Value('/ghost.txt'),
              fileType: const Value('text/plain'),
              fileSize: const Value(12),
              createdAt: Value(DateTime.now()),
            ),
          ),
          throwsException,
        );
      } finally {
        await reopened.close();
        await reopenedExecutor.close();
      }
    } finally {
      await originalExecutor.close();
      if (dbFile.existsSync()) {
        dbFile.deleteSync();
      }
    }
  });

  test('migrates schema v1 to v2 without losing existing StudyItem data', () async {
    final dbPath = p.join(
      Directory.systemTemp.path,
      'study_planner_migration_${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    final dbFile = File(dbPath);

    final legacyDb = sqlite3.open(dbPath);
    try {
      legacyDb.execute('''
        CREATE TABLE study_item_table (
          id TEXT NOT NULL,
          parent_id TEXT,
          title TEXT NOT NULL,
          notes TEXT NOT NULL DEFAULT '',
          is_completed INTEGER NOT NULL DEFAULT 0 CHECK ("is_completed" IN (0, 1)),
          sort_order INTEGER NOT NULL DEFAULT 0,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          PRIMARY KEY (id),
          FOREIGN KEY (parent_id) REFERENCES study_item_table (id)
        );
      ''');

      legacyDb.execute(
        '''
        INSERT INTO study_item_table (
          id, parent_id, title, notes, is_completed, sort_order, created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          'legacy-1',
          null,
          'Legacy Mathematics',
          'Preserved data',
          0,
          1,
          DateTime(2024, 1, 1).millisecondsSinceEpoch,
          DateTime(2024, 1, 1).millisecondsSinceEpoch,
        ],
      );
    } finally {
      legacyDb.dispose();
    }

    final migratedDb = StudyPlannerDatabase.forTesting(NativeDatabase(dbFile));
    try {
      expect(migratedDb.schemaVersion, 2);

      final items = await migratedDb.getAllStudyItemRows();
      expect(items, hasLength(1));
      expect(items.single.id, 'legacy-1');
      expect(items.single.title, 'Legacy Mathematics');
      expect(items.single.notes, 'Preserved data');

      final attachments = await migratedDb.select(migratedDb.attachmentTable).get();
      expect(attachments, isEmpty);
    } finally {
      await migratedDb.close();
      if (dbFile.existsSync()) {
        dbFile.deleteSync();
      }
    }
  });
}
