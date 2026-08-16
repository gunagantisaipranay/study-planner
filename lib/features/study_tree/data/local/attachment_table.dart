import 'package:drift/drift.dart';

import 'study_item_table.dart';

class AttachmentTable extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get studyItemId =>
      text().references(StudyItemTable, #id, onDelete: KeyAction.cascade)();

  TextColumn get fileName => text()();

  TextColumn get filePath => text()();

  TextColumn get fileType => text()();

  IntColumn get fileSize => integer()();

  DateTimeColumn get createdAt => dateTime()();
}
