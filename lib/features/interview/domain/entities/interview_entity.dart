import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

class InterviewEntity extends Equatable {
  final String id;
  final String userId;
  final String cvId;
  final List<InterviewQuestionEntity> questions;
  final List<InterviewMessageEntity> messages;
  final DateTime createdAt;
  final InterviewStatus status;

  const InterviewEntity({
    required this.id,
    required this.userId,
    required this.cvId,
    required this.questions,
    required this.messages,
    required this.createdAt,
    required this.status,
  });

  @override
  List<Object> get props => [id, userId, cvId, questions, messages, createdAt, status];

  InterviewEntity copyWith({
    String? id,
    String? userId,
    String? cvId,
    List<InterviewQuestionEntity>? questions,
    List<InterviewMessageEntity>? messages,
    DateTime? createdAt,
    InterviewStatus? status,
  }) {
    return InterviewEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      cvId: cvId ?? this.cvId,
      questions: questions ?? this.questions,
      messages: messages ?? this.messages,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
    );
  }
}

class InterviewQuestionEntity extends Equatable {
  final String id;
  final String text;
  final QuestionType type;
  final List<String>? options; // For multiple choice questions

  const InterviewQuestionEntity({
    required this.id,
    required this.text,
    this.type = QuestionType.text,
    this.options,
  });

  @override
  List<Object?> get props => [id, text, type, options];
}

class InterviewMessageEntity extends Equatable {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? feedback;

  const InterviewMessageEntity({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.feedback,
  });

  @override
  List<Object?> get props => [id, text, isUser, timestamp, feedback];
}

@HiveType(typeId: 3)
enum InterviewStatus {
  @HiveField(0)
  inProgress,

  @HiveField(1)
  completed,
}

@HiveType(typeId: 4)
enum QuestionType {
  @HiveField(0)
  text,

  @HiveField(1)
  multipleChoice,
}
