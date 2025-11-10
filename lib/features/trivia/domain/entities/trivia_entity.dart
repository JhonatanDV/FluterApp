class TriviaQuestion {
  final String id;
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final String category;
  final int difficulty; // 1-5

  const TriviaQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.category,
    required this.difficulty,
  });

  factory TriviaQuestion.fromJson(Map<String, dynamic> json) {
    return TriviaQuestion(
      id: json['id'] as String,
      question: json['question'] as String,
      options: List<String>.from(json['options'] as List),
      correctAnswer: json['correctAnswer'] as String,
      explanation: json['explanation'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'category': category,
      'difficulty': difficulty,
    };
  }
}

class TriviaSession {
  final String id;
  final List<TriviaQuestion> questions;
  final int currentQuestionIndex;
  final int score;
  final bool isCompleted;
  final DateTime startedAt;
  final DateTime? completedAt;

  const TriviaSession({
    required this.id,
    required this.questions,
    this.currentQuestionIndex = 0,
    this.score = 0,
    this.isCompleted = false,
    required this.startedAt,
    this.completedAt,
  });

  TriviaSession copyWith({
    String? id,
    List<TriviaQuestion>? questions,
    int? currentQuestionIndex,
    int? score,
    bool? isCompleted,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return TriviaSession(
      id: id ?? this.id,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
      isCompleted: isCompleted ?? this.isCompleted,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
