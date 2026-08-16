import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:study_planner/features/study_tree/data/local/study_planner_database.dart';
import 'package:study_planner/features/study_tree/data/repositories/study_item_repository_impl.dart';

void main() {
  late StudyPlannerDatabase database;
  late StudyItemRepositoryImpl repository;

  setUp(() {
    database = StudyPlannerDatabase.forTesting(NativeDatabase.memory());
    repository = StudyItemRepositoryImpl(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('creates a root StudyItem', () async {
    final created = await repository.createStudyItem(
      title: 'Mathematics',
      notes: 'Core subject',
      isCompleted: false,
      sortOrder: 0,
    );

    expect(created.id, isNotEmpty);
    expect(created.parentId, isNull);
    expect(created.title, 'Mathematics');
    expect(created.notes, 'Core subject');
    expect(created.isCompleted, isFalse);
    expect(created.sortOrder, 0);
  });

  test('creates a child StudyItem using parentId', () async {
    final parent = await repository.createStudyItem(title: 'Physics');
    final child = await repository.createStudyItem(
      title: 'Mechanics',
      parentId: parent.id,
      sortOrder: 1,
    );

    expect(child.parentId, parent.id);
    expect(child.title, 'Mechanics');
  });

  test('retrieves a StudyItem by id', () async {
    final created = await repository.createStudyItem(title: 'Chemistry');
    final fetched = await repository.getStudyItem(created.id);

    expect(fetched, isNotNull);
    expect(fetched!.id, created.id);
    expect(fetched.title, 'Chemistry');
  });

  test('retrieves children of a parent', () async {
    final parent = await repository.createStudyItem(title: 'Biology');
    await repository.createStudyItem(
      title: 'Botany',
      parentId: parent.id,
      sortOrder: 0,
    );
    await repository.createStudyItem(
      title: 'Zoology',
      parentId: parent.id,
      sortOrder: 1,
    );

    final children = await repository.getChildren(parent.id);

    expect(children.length, 2);
    expect(children.map((item) => item.title).toList(), ['Botany', 'Zoology']);
  });

  test('updates title', () async {
    final created = await repository.createStudyItem(title: 'Old title');
    final updated = created.copyWith(title: 'New title');
    final saved = await repository.updateStudyItem(updated);

    expect(saved.title, 'New title');
    final fetched = await repository.getStudyItem(created.id);
    expect(fetched!.title, 'New title');
  });

  test('updates notes', () async {
    final created = await repository.createStudyItem(title: 'Algebra');
    final updated = created.copyWith(notes: 'Practice matrices');
    final saved = await repository.updateStudyItem(updated);

    expect(saved.notes, 'Practice matrices');
    final fetched = await repository.getStudyItem(created.id);
    expect(fetched!.notes, 'Practice matrices');
  });

  test('updates completion state', () async {
    final created = await repository.createStudyItem(title: 'Revision');
    final updated = created.copyWith(isCompleted: true);
    final saved = await repository.updateStudyItem(updated);

    expect(saved.isCompleted, isTrue);
    final fetched = await repository.getStudyItem(created.id);
    expect(fetched!.isCompleted, isTrue);
  });

  test('deletes an individual StudyItem', () async {
    final created = await repository.createStudyItem(title: 'To delete');
    await repository.deleteStudyItem(created.id);

    final fetched = await repository.getStudyItem(created.id);
    expect(fetched, isNull);
  });

  test('verifies parent-child relationships', () async {
    final subject = await repository.createStudyItem(title: 'Mathematics');
    final child = await repository.createStudyItem(
      title: 'Calculus',
      parentId: subject.id,
      sortOrder: 2,
    );

    expect(child.parentId, subject.id);
    final allItems = await repository.getAllStudyItems();
    expect(allItems.where((item) => item.parentId == subject.id).length, 1);
  });

  test('persists sortOrder', () async {
    final parent = await repository.createStudyItem(title: 'English');
    final first = await repository.createStudyItem(
      title: 'Grammar',
      parentId: parent.id,
      sortOrder: 1,
    );
    final second = await repository.createStudyItem(
      title: 'Writing',
      parentId: parent.id,
      sortOrder: 2,
    );

    final children = await repository.getChildren(parent.id);
    expect(children.map((item) => item.id), [first.id, second.id]);
    expect(children.first.sortOrder, 1);
    expect(children.last.sortOrder, 2);
  });
}
