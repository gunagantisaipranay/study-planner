import '../entities/attachment.dart';

abstract class AttachmentRepository {
  Future<Attachment> createAttachment({
    required String studyItemId,
    required String fileName,
    required String filePath,
    required String fileType,
    required int fileSize,
  });

  Future<Attachment?> getAttachment(int id);

  Future<List<Attachment>> getAttachmentsForStudyItem(String studyItemId);

  Future<void> deleteAttachment(int id);
}
