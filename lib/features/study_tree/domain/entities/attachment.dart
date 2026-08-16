class Attachment {
  const Attachment({
    required this.id,
    required this.studyItemId,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.fileSize,
    required this.createdAt,
  });

  final int id;
  final String studyItemId;
  final String fileName;
  final String filePath;
  final String fileType;
  final int fileSize;
  final DateTime createdAt;

  Attachment copyWith({
    int? id,
    String? studyItemId,
    String? fileName,
    String? filePath,
    String? fileType,
    int? fileSize,
    DateTime? createdAt,
  }) {
    return Attachment(
      id: id ?? this.id,
      studyItemId: studyItemId ?? this.studyItemId,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileType: fileType ?? this.fileType,
      fileSize: fileSize ?? this.fileSize,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }

    return other is Attachment &&
        other.id == id &&
        other.studyItemId == studyItemId &&
        other.fileName == fileName &&
        other.filePath == filePath &&
        other.fileType == fileType &&
        other.fileSize == fileSize &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      studyItemId,
      fileName,
      filePath,
      fileType,
      fileSize,
      createdAt,
    );
  }
}
