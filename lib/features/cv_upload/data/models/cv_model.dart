import 'package:hive/hive.dart';
import 'package:interview_ai/features/cv_upload/domain/entities/cv_entity.dart';

part 'cv_model.g.dart';

@HiveType(typeId: 0)
class CVModel extends CVEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String fileName;

  @HiveField(3)
  final String extractedText;

  @HiveField(4)
  final List<String> skills;

  @HiveField(5)
  final DateTime uploadedAt;

  const CVModel({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.extractedText,
    required this.skills,
    required this.uploadedAt,
  }) : super(
          id: id,
          userId: userId,
          fileName: fileName,
          extractedText: extractedText,
          skills: skills,
          uploadedAt: uploadedAt,
        );

  factory CVModel.fromEntity(CVEntity entity) {
    return CVModel(
      id: entity.id,
      userId: entity.userId,
      fileName: entity.fileName,
      extractedText: entity.extractedText,
      skills: entity.skills,
      uploadedAt: entity.uploadedAt,
    );
  }

  factory CVModel.fromJson(Map<String, dynamic> json) {
    return CVModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      fileName: json['file_name'] as String,
      extractedText: json['extracted_text'] as String,
      skills: List<String>.from(json['skills'] as List),
      uploadedAt: DateTime.parse(json['uploaded_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'file_name': fileName,
      'extracted_text': extractedText,
      'skills': skills,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }
}
