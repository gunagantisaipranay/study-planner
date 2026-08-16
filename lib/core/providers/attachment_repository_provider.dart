import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/study_tree/data/repositories/attachment_repository_impl.dart';
import '../../features/study_tree/domain/repositories/attachment_repository.dart';
import 'study_planner_database_provider.dart';

final attachmentRepositoryProvider = Provider<AttachmentRepository>((ref) {
  final database = ref.watch(studyPlannerDatabaseProvider);
  return AttachmentRepositoryImpl(database);
});
