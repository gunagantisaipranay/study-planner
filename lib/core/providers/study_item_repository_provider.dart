import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/study_tree/data/local/study_planner_database.dart';
import '../../features/study_tree/data/repositories/study_item_repository_impl.dart';
import '../../features/study_tree/domain/repositories/study_item_repository.dart';

final studyPlannerDatabaseProvider = Provider<StudyPlannerDatabase>((ref) {
  return StudyPlannerDatabase();
});

final studyItemRepositoryProvider = Provider<StudyItemRepository>((ref) {
  final database = ref.watch(studyPlannerDatabaseProvider);
  return StudyItemRepositoryImpl(database);
});
