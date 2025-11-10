import 'package:hive/hive.dart';
import 'package:interview_ai/features/interview/domain/entities/interview_entity.dart';

part 'interview_model.g.dart';

@HiveType(typeId: 1)
class InterviewModel extends InterviewEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String cvId;

  @HiveField(3)
  final List<InterviewQuestionModel> questions;

  @HiveField(4)
  final List<InterviewMessageModel> messages;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final InterviewStatus status;

  const InterviewModel({
    required this.id,
    required this.userId,
    required this.cvId,
    required this.questions,
    required this.messages,
    required this.createdAt,
    required this.status,
  }) : super(
          id: id,
          userId: userId,
          cvId: cvId,
          questions: questions,
          messages: messages,
          createdAt: createdAt,
          status: status,
        );

  factory InterviewModel.fromEntity(InterviewEntity entity) {
    return InterviewModel(
      id: entity.id,
      userId: entity.userId,
      cvId: entity.cvId,
      questions: entity.questions
          .map((q) => InterviewQuestionModel.fromEntity(q))
          .toList(),
      messages: entity.messages
          .map((msg) => InterviewMessageModel.fromEntity(msg))
          .toList(),
      createdAt: entity.createdAt,
      status: entity.status,
    );
  }

  factory InterviewModel.fromJson(Map<String, dynamic> json) {
    return InterviewModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      cvId: json['cv_id'] as String,
      questions: (json['questions'] as List<dynamic>)
          .map((q) => InterviewQuestionModel(
                id: q['id'] as String,
                text: q['text'] as String,
                type: q['type'] == 'multiple_choice'
                    ? QuestionType.multipleChoice
                    : QuestionType.text,
                options: q['options'] != null
                    ? List<String>.from(q['options'] as List)
                    : null,
              ))
          .toList(),
      messages: (json['messages'] as List<dynamic>)
          .map((m) => InterviewMessageModel(
                id: m['id'] as String,
                text: m['text'] as String,
                isUser: m['is_user'] as bool,
                timestamp: DateTime.parse(m['timestamp'] as String),
                feedback: m['feedback'] as String?,
              ))
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
      status: json['status'] == 'completed'
          ? InterviewStatus.completed
          : InterviewStatus.inProgress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'cv_id': cvId,
      'questions': questions
          .map((q) => {
                'id': q.id,
                'text': q.text,
                'type': q.type.name,
                'options': q.options,
              })
          .toList(),
      'messages': messages
          .map((m) => {
                'id': m.id,
                'text': m.text,
                'is_user': m.isUser,
                'timestamp': m.timestamp.toIso8601String(),
                'feedback': m.feedback,
              })
          .toList(),
      'created_at': createdAt.toIso8601String(),
      'status': status.name,
    };
  }
}

@HiveType(typeId: 5)
class InterviewQuestionModel extends InterviewQuestionEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final QuestionType type;

  @HiveField(3)
  final List<String>? options;

  const InterviewQuestionModel({
    required this.id,
    required this.text,
    this.type = QuestionType.text,
    this.options,
  }) : super(
          id: id,
          text: text,
          type: type,
          options: options,
        );

  factory InterviewQuestionModel.fromEntity(InterviewQuestionEntity entity) {
    return InterviewQuestionModel(
      id: entity.id,
      text: entity.text,
      type: entity.type,
      options: entity.options,
    );
  }
}

@HiveType(typeId: 2)
class InterviewMessageModel extends InterviewMessageEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final bool isUser;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final String? feedback;

  const InterviewMessageModel({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.feedback,
  }) : super(
          id: id,
          text: text,
          isUser: isUser,
          timestamp: timestamp,
          feedback: feedback,
        );

  factory InterviewMessageModel.fromEntity(InterviewMessageEntity entity) {
    return InterviewMessageModel(
      id: entity.id,
      text: entity.text,
      isUser: entity.isUser,
      timestamp: entity.timestamp,
      feedback: entity.feedback,
    );
  }
}
