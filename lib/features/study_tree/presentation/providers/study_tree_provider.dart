import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/study_item_repository_provider.dart';
import '../../domain/entities/study_item.dart';

class StudyTreeNode {
  const StudyTreeNode({
    required this.item,
    required this.children,
  });

  final StudyItem item;
  final List<StudyTreeNode> children;
}

final studyItemsProvider = FutureProvider<List<StudyItem>>((ref) async {
  final repository = ref.watch(studyItemRepositoryProvider);
  return repository.getAllStudyItems();
});

final studyTreeProvider = Provider<AsyncValue<List<StudyTreeNode>>>((ref) {
  final studyItemsAsync = ref.watch(studyItemsProvider);

  return studyItemsAsync.whenData(buildStudyTree);
});

List<StudyTreeNode> buildStudyTree(List<StudyItem> items) {
  final itemById = {for (final item in items) item.id: item};
  final childrenByParentId = <String, List<StudyItem>>{};
  final roots = <StudyItem>[];

  for (final item in items) {
    final parentId = item.parentId;
    if (parentId != null && itemById.containsKey(parentId)) {
      childrenByParentId.putIfAbsent(parentId, () => <StudyItem>[]).add(item);
    } else {
      roots.add(item);
    }
  }

  int compareByDisplayOrder(StudyItem a, StudyItem b) {
    final bySortOrder = a.sortOrder.compareTo(b.sortOrder);
    if (bySortOrder != 0) {
      return bySortOrder;
    }

    final byCreatedAt = a.createdAt.compareTo(b.createdAt);
    if (byCreatedAt != 0) {
      return byCreatedAt;
    }

    return a.id.compareTo(b.id);
  }

  StudyTreeNode buildNode(StudyItem item) {
    final children = List<StudyItem>.from(childrenByParentId[item.id] ?? const []);
    children.sort(compareByDisplayOrder);

    return StudyTreeNode(
      item: item,
      children: children.map(buildNode).toList(growable: false),
    );
  }

  roots.sort(compareByDisplayOrder);
  return roots.map(buildNode).toList(growable: false);
}
