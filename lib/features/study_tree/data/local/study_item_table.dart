import 'package:drift/drift.dart';

class StudyItemTable extends Table {
  TextColumn get id => text()();

  TextColumn get parentId =>
      text().nullable().references(StudyItemTable, #id)();

  TextColumn get title => text()();

  TextColumn get notes => text().withDefault(const Constant(''))();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
