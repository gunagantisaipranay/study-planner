import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/study_tree/data/local/study_planner_database.dart';

final studyPlannerDatabaseProvider = Provider<StudyPlannerDatabase>((ref) {
  return StudyPlannerDatabase();
});
