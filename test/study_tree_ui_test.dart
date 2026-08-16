import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_planner/core/providers/study_item_repository_provider.dart';
import 'package:study_planner/features/study_tree/domain/entities/study_item.dart';
import 'package:study_planner/features/study_tree/domain/repositories/study_item_repository.dart';
import 'package:study_planner/features/study_tree/presentation/screens/study_tree_screen.dart';

class _FakeStudyItemRepository implements StudyItemRepository {
  _FakeStudyItemRepository({
    required this._loadItems,
  });

  final Future<List<StudyItem>> Function() _loadItems;

  @override
  Future<List<StudyItem>> getAllStudyItems() {
    return _loadItems();
  }

  @override
  Future<StudyItem> createStudyItem({
    required String title,
    String? parentId,
    String notes = '',
    bool isCompleted = false,
    int sortOrder = 0,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteStudyItem(String id) {
    throw UnimplementedError();
  }

  @override
  Future<List<StudyItem>> getChildren(String parentId) {
    throw UnimplementedError();
  }

  @override
  Future<StudyItem?> getStudyItem(String id) {
    throw UnimplementedError();
  }

  @override
  Future<StudyItem> updateStudyItem(StudyItem studyItem) {
    throw UnimplementedError();
  }
}

StudyItem _item({
  required String id,
  String? parentId,
  required String title,
  required bool isCompleted,
  int sortOrder = 0,
}) {
  final now = DateTime(2024, 1, 1);
  return StudyItem(
    id: id,
    parentId: parentId,
    title: title,
    notes: '',
    isCompleted: isCompleted,
    sortOrder: sortOrder,
    createdAt: now,
    updatedAt: now,
  );
}

Widget _testApp(StudyItemRepository repository) {
  return ProviderScope(
    overrides: [
      studyItemRepositoryProvider.overrideWithValue(repository),
    ],
    child: const MaterialApp(home: StudyTreeScreen()),
  );
}

void main() {
  testWidgets('empty database displays the empty state', (tester) async {
    final repository = _FakeStudyItemRepository(loadItems: () async => []);

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('study-tree-empty-state')), findsOneWidget);
    expect(find.text('No study items yet.'), findsOneWidget);
  });

  testWidgets('multiple root StudyItems are displayed', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => [
        _item(id: 'root-1', title: 'Engineering Mathematics', isCompleted: false),
        _item(id: 'root-2', title: 'Physics', isCompleted: false),
        _item(id: 'root-3', title: 'Computer Networks', isCompleted: false),
      ],
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Engineering Mathematics'), findsOneWidget);
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Computer Networks'), findsOneWidget);
  });

  testWidgets('child StudyItems appear under their correct parent', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => [
        _item(id: 'root-a', title: 'A', isCompleted: false),
        _item(id: 'child-b', parentId: 'root-a', title: 'B', isCompleted: false),
      ],
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('study-tree-expander-root-a')), findsOneWidget);
    expect(find.text('B'), findsNothing);

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();

    expect(find.text('B'), findsOneWidget);
  });

  testWidgets('nested hierarchy works beyond one level', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => [
        _item(id: 'A', title: 'A', isCompleted: false),
        _item(id: 'B', parentId: 'A', title: 'B', isCompleted: false),
        _item(id: 'C', parentId: 'B', title: 'C', isCompleted: false),
        _item(id: 'D', parentId: 'C', title: 'D', isCompleted: false),
      ],
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();

    expect(find.text('D'), findsOneWidget);
  });

  testWidgets('a parent with children can be expanded and collapsed', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => [
        _item(id: 'parent', title: 'Parent', isCompleted: false),
        _item(id: 'child', parentId: 'parent', title: 'Child', isCompleted: false),
      ],
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Child'), findsNothing);

    await tester.tap(find.text('Parent'));
    await tester.pumpAndSettle();
    expect(find.text('Child'), findsOneWidget);

    await tester.tap(find.text('Parent'));
    await tester.pumpAndSettle();
    expect(find.text('Child'), findsNothing);
  });

  testWidgets('leaf nodes do not behave as expandable nodes', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => [
        _item(id: 'leaf', title: 'Leaf Node', isCompleted: false),
      ],
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('study-tree-leaf-leaf')), findsOneWidget);
    expect(find.byKey(const ValueKey('study-tree-expander-leaf')), findsNothing);
  });

  testWidgets('completed StudyItems display their completed state', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => [
        _item(id: 'done', title: 'Completed Task', isCompleted: true),
      ],
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    final checkbox = tester.widget<Checkbox>(
      find.byKey(const ValueKey('study-tree-checkbox-done')),
    );
    expect(checkbox.value, isTrue);

    final text = tester.widget<Text>(
      find.byKey(const ValueKey('study-tree-title-done')),
    );
    expect(text.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('incomplete StudyItems display their incomplete state', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => [
        _item(id: 'todo', title: 'Incomplete Task', isCompleted: false),
      ],
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    final checkbox = tester.widget<Checkbox>(
      find.byKey(const ValueKey('study-tree-checkbox-todo')),
    );
    expect(checkbox.value, isFalse);

    final text = tester.widget<Text>(
      find.byKey(const ValueKey('study-tree-title-todo')),
    );
    expect(text.style?.decoration, isNot(TextDecoration.lineThrough));
  });

  testWidgets('loading state is handled', (tester) async {
    final completer = Completer<List<StudyItem>>();
    final repository = _FakeStudyItemRepository(
      loadItems: () => completer.future,
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pump();

    expect(find.byKey(const ValueKey('study-tree-loading-state')), findsOneWidget);

    completer.complete([]);
    await tester.pumpAndSettle();
  });

  testWidgets('repository errors produce an error state', (tester) async {
    final repository = _FakeStudyItemRepository(
      loadItems: () async => Future<List<StudyItem>>.error(Exception('boom')),
    );

    await tester.pumpWidget(_testApp(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('study-tree-error-state')), findsOneWidget);
    expect(find.text('Unable to load study items.'), findsOneWidget);
  });
}
