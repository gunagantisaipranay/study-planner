import '../entities/study_item.dart';

abstract class StudyItemRepository {
  Future<StudyItem> createStudyItem({
    required String title,
    String? parentId,
    String notes,
    bool isCompleted,
    int sortOrder,
  });

  Future<StudyItem?> getStudyItem(String id);

  Future<List<StudyItem>> getAllStudyItems();

  Future<List<StudyItem>> getChildren(String parentId);

  Future<StudyItem> updateStudyItem(StudyItem studyItem);

  Future<void> deleteStudyItem(String id);
}
