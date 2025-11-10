import 'package:equatable/equatable.dart';

class CVEntity extends Equatable {
  final String id;
  final String userId;
  final String fileName;
  final String extractedText;
  final List<String> skills;
  final DateTime uploadedAt;

  const CVEntity({
    required this.id,
    required this.userId,
    required this.fileName,
    required this.extractedText,
    required this.skills,
    required this.uploadedAt,
  });

  @override
  List<Object> get props => [id, userId, fileName, extractedText, skills, uploadedAt];
}
