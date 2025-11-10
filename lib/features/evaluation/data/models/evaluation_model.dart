import 'package:hive/hive.dart';
import 'package:interview_ai/features/evaluation/domain/entities/evaluation_entity.dart';

part 'evaluation_model.g.dart';

@HiveType(typeId: 4)
class EvaluationModel extends EvaluationEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String interviewId;

  @HiveField(3)
  final List<String> strengths;

  @HiveField(4)
  final List<String> weaknesses;

  @HiveField(5)
  final List<String> recommendations;

  @HiveField(6)
  final double overallScore;

  @HiveField(7)
  final DateTime createdAt;

  const EvaluationModel({
    required this.id,
    required this.userId,
    required this.interviewId,
    required this.strengths,
    required this.weaknesses,
    required this.recommendations,
    required this.overallScore,
    required this.createdAt,
  }) : super(
          id: id,
          userId: userId,
          interviewId: interviewId,
          strengths: strengths,
          weaknesses: weaknesses,
          recommendations: recommendations,
          overallScore: overallScore,
          createdAt: createdAt,
        );

  factory EvaluationModel.fromEntity(EvaluationEntity entity) {
    return EvaluationModel(
      id: entity.id,
      userId: entity.userId,
      interviewId: entity.interviewId,
      strengths: entity.strengths,
      weaknesses: entity.weaknesses,
      recommendations: entity.recommendations,
      overallScore: entity.overallScore,
      createdAt: entity.createdAt,
    );
  }

  factory EvaluationModel.fromJson(Map<String, dynamic> json) {
    return EvaluationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      interviewId: json['interview_id'] as String,
      strengths: List<String>.from(json['strengths'] as List),
      weaknesses: List<String>.from(json['weaknesses'] as List),
      recommendations: List<String>.from(json['recommendations'] as List),
      overallScore: (json['overall_score'] as num).toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'interview_id': interviewId,
      'strengths': strengths,
      'weaknesses': weaknesses,
      'recommendations': recommendations,
      'overall_score': overallScore,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
