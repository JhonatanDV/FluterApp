import 'package:equatable/equatable.dart';

class EvaluationEntity extends Equatable {
  final String id;
  final String userId;
  final String interviewId;
  final List<String> strengths;
  final List<String> weaknesses;
  final List<String> recommendations;
  final double overallScore;
  final DateTime createdAt;

  const EvaluationEntity({
    required this.id,
    required this.userId,
    required this.interviewId,
    required this.strengths,
    required this.weaknesses,
    required this.recommendations,
    required this.overallScore,
    required this.createdAt,
  });

  @override
  List<Object> get props => [
        id,
        userId,
        interviewId,
        strengths,
        weaknesses,
        recommendations,
        overallScore,
        createdAt,
      ];
}
