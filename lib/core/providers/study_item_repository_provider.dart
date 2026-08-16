import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/study_tree/data/repositories/study_item_repository_impl.dart';
import '../../features/study_tree/domain/repositories/study_item_repository.dart';
import 'study_planner_database_provider.dart';

final studyItemRepositoryProvider = Provider<StudyItemRepository>((ref) {
  final database = ref.watch(studyPlannerDatabaseProvider);
  return StudyItemRepositoryImpl(database);
});
