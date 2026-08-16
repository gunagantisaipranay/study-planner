// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:study_planner/core/providers/study_item_repository_provider.dart';
import 'package:study_planner/features/study_tree/domain/entities/study_item.dart';
import 'package:study_planner/features/study_tree/domain/repositories/study_item_repository.dart';

import 'package:study_planner/app/app.dart';

class _WidgetTestStudyItemRepository implements StudyItemRepository {
  @override
  Future<List<StudyItem>> getAllStudyItems() async => [];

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

void main() {
  testWidgets('study planner app shell renders', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyItemRepositoryProvider.overrideWithValue(
            _WidgetTestStudyItemRepository(),
          ),
        ],
        child: const StudyPlannerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Study Planner'), findsWidgets);
    expect(find.text('No study items yet.'), findsOneWidget);
  });
}
