class StudyItem {
  const StudyItem({
    required this.id,
    this.parentId,
    required this.title,
    required this.notes,
    required this.isCompleted,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? parentId;
  final String title;
  final String notes;
  final bool isCompleted;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  StudyItem copyWith({
    String? id,
    String? parentId,
    String? title,
    String? notes,
    bool? isCompleted,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return StudyItem(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is StudyItem &&
        other.id == id &&
        other.parentId == parentId &&
        other.title == title &&
        other.notes == notes &&
        other.isCompleted == isCompleted &&
        other.sortOrder == sortOrder &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      parentId,
      title,
      notes,
      isCompleted,
      sortOrder,
      createdAt,
      updatedAt,
    );
  }
}
