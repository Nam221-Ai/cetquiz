// lib/models/user.dart
class User {
  final String uid;
  final String email;
  final String displayName;
  final bool isAdmin;
  final DateTime createdAt;

  User({
    required this.uid,
    required this.email,
    required this.displayName,
    this.isAdmin = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'isAdmin': isAdmin,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      isAdmin: map['isAdmin'] ?? false,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

// lib/models/question.dart
class Question {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer; // 0-3 index
  final String explanation;

  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
    };
  }

  factory Question.fromMap(String id, Map<String, dynamic> map) {
    return Question(
      id: id,
      question: map['question'] ?? '',
      options: List<String>.from(map['options'] ?? []),
      correctAnswer: map['correctAnswer'] ?? 0,
      explanation: map['explanation'] ?? '',
    );
  }
}

// lib/models/exam.dart
class Exam {
  final String id;
  final String title;
  final String description;
  final List<Question> questions;
  final DateTime createdAt;

  Exam({
    required this.id,
    required this.title,
    required this.description,
    required this.questions,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'questions': questions.map((q) => q.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Exam.fromMap(String id, Map<String, dynamic> map) {
    List<Question> questions = [];
    if (map['questions'] != null) {
      (map['questions'] as List).forEach((q) {
        questions.add(Question.fromMap(q['id'] ?? '', q));
      });
    }
    return Exam(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      questions: questions,
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

// lib/models/score.dart
class Score {
  final String id;
  final String userId;
  final String examId;
  final String examTitle;
  final int score;
  final int totalQuestions;
  final DateTime completedAt;
  final List<int> userAnswers; // บันทึกคำตอบของผู้ใช้

  Score({
    required this.id,
    required this.userId,
    required this.examId,
    required this.examTitle,
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
    required this.userAnswers,
  });

  double getPercentage() {
    return (score / totalQuestions) * 100;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'examId': examId,
      'examTitle': examTitle,
      'score': score,
      'totalQuestions': totalQuestions,
      'completedAt': completedAt.toIso8601String(),
      'userAnswers': userAnswers,
    };
  }

  factory Score.fromMap(String id, Map<String, dynamic> map) {
    return Score(
      id: id,
      userId: map['userId'] ?? '',
      examId: map['examId'] ?? '',
      examTitle: map['examTitle'] ?? '',
      score: map['score'] ?? 0,
      totalQuestions: map['totalQuestions'] ?? 0,
      completedAt: DateTime.parse(map['completedAt'] ?? DateTime.now().toIso8601String()),
      userAnswers: List<int>.from(map['userAnswers'] ?? []),
    );
  }
}