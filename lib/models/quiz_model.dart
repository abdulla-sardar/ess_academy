class QuizModel {
  final String id;
  final String courseId;
  final String title;
  final String description;
  final List<QuizQuestion> questions;
  final int duration; // بالدقائق
  final int passingScore;
  final bool isPublished;
  final DateTime? createdAt;

  QuizModel({required this.id, required this.courseId, required this.title, required this.description, required this.questions, this.duration = 30, this.passingScore = 60, this.isPublished = false, this.createdAt});

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    return QuizModel(
      id: json['id'] ?? '', courseId: json['courseId'] ?? '', title: json['title'] ?? '',
      description: json['description'] ?? '',
      questions: (json['questions'] as List<dynamic>? ?? []).map((q) => QuizQuestion.fromJson(q)).toList(),
      duration: json['duration'] ?? 30, passingScore: json['passingScore'] ?? 60,
      isPublished: json['isPublished'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'courseId': courseId, 'title': title, 'description': description,
    'questions': questions.map((q) => q.toJson()).toList(),
    'duration': duration, 'passingScore': passingScore,
    'isPublished': isPublished, 'createdAt': createdAt?.toIso8601String(),
  };
}

class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;

  QuizQuestion({required this.id, required this.question, required this.options, required this.correctIndex, this.explanation});

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] ?? '', question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctIndex: json['correctIndex'] ?? 0, explanation: json['explanation'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'question': question, 'options': options,
    'correctIndex': correctIndex, 'explanation': explanation,
  };
}
