// lib/screens/quiz_screen.dart
import 'package:cet177quiz/models/detail.dart';
import 'package:flutter/material.dart';
import 'package:cet177quiz/services/firebase_service.dart';
import 'package:cet177quiz/screens/result_screen.dart';

class QuizScreen extends StatefulWidget {
  final Exam exam;
  final User user;
  final VoidCallback onQuizCompleted;

  const QuizScreen({
    required this.exam,
    required this.user,
    required this.onQuizCompleted,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<int> userAnswers;
  int currentQuestionIndex = 0;
  bool isSubmitting = false;
  final FirebaseService firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
    userAnswers = List<int>.filled(widget.exam.questions.length, -1);
    
    // เพิ่มข้อสอบตัวอย่างถ้ายังไม่มี
    if (widget.exam.questions.isEmpty) {
      _addSampleQuestions();
    }
  }

  void _addSampleQuestions() {
    // เพิ่มข้อสอบตัวอย่าง 3 ข้อ
    final sampleQuestions = [
      Question(
        id: '1',
        question: 'Flutter คืออะไร?',
        options: [
          'Framework สำหรับพัฒนา Mobile App',
          'ภาษาโปรแกรมมิง',
          'Database',
          'Web Server',
        ],
        correctAnswer: 0,
        explanation: 'Flutter คือ UI framework จากค่าย Google สำหรับพัฒนา Mobile Application บน iOS และ Android',
      ),
      Question(
        id: '2',
        question: 'ภาษาที่ใช้ในการเขียน Flutter คืออะไร?',
        options: [
          'JavaScript',
          'Dart',
          'Python',
          'Java',
        ],
        correctAnswer: 1,
        explanation: 'Flutter ใช้ภาษา Dart ซึ่งพัฒนาโดย Google',
      ),
      Question(
        id: '3',
        question: 'Firebase Database ชนิดไหนใช้ใน Project นี้?',
        options: [
          'Cloud Firestore',
          'Realtime Database',
          'SQL Database',
          'MongoDB',
        ],
        correctAnswer: 1,
        explanation: 'Project นี้ใช้ Firebase Realtime Database เพื่อเก็บข้อมูลผู้ใช้ ข้อสอบ และคะแนน',
      ),
    ];

    setState(() {
      widget.exam.questions.addAll(sampleQuestions);
      userAnswers = List<int>.filled(widget.exam.questions.length, -1);
    });
  }

  void _selectAnswer(int optionIndex) {
    setState(() {
      userAnswers[currentQuestionIndex] = optionIndex;
    });
  }

  void _nextQuestion() {
    if (currentQuestionIndex < widget.exam.questions.length - 1) {
      setState(() {
        currentQuestionIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() {
        currentQuestionIndex--;
      });
    }
  }

  void _submitQuiz() async {
    // Calculate score
    int score = 0;
    for (int i = 0; i < widget.exam.questions.length; i++) {
      if (userAnswers[i] == widget.exam.questions[i].correctAnswer) {
        score++;
      }
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      // Save score to Firebase
      Score scoreRecord = Score(
        id: '',
        userId: widget.user.uid,
        examId: widget.exam.id,
        examTitle: widget.exam.title,
        score: score,
        totalQuestions: widget.exam.questions.length,
        completedAt: DateTime.now(),
        userAnswers: userAnswers,
      );

      bool success = await firebaseService.saveScore(scoreRecord);

      if (success) {
        widget.onQuizCompleted();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              exam: widget.exam,
              score: score,
              userAnswers: userAnswers,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save score'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  void _showSubmitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Submit Quiz?'),
        content: Text('Are you sure you want to submit? You cannot change your answers after submission.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _submitQuiz();
            },
            child: Text('Submit', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var currentQuestion = widget.exam.questions[currentQuestionIndex];
    bool isAnswered = userAnswers[currentQuestionIndex] != -1;

    return Scaffold(
      appBar: AppBar(
        title: Text('CET QUIZ 177'),
        backgroundColor: Colors.blue,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Progress Bar
          LinearProgressIndicator(
            value: (currentQuestionIndex + 1) / widget.exam.questions.length,
            minHeight: 8,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          ),

          // Question Counter
          Container(
            padding: EdgeInsets.all(15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Question ${currentQuestionIndex + 1}/${widget.exam.questions.length}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isAnswered ? Colors.green[100] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isAnswered ? 'Answered' : 'Unanswered',
                    style: TextStyle(
                      fontSize: 12,
                      color: isAnswered ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Question and Options
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question
                  Text(
                    currentQuestion.question,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 25),

                  // Options
                  ...List.generate(
                    currentQuestion.options.length,
                    (index) => _buildOptionButton(
                      index,
                      currentQuestion.options[index],
                      userAnswers[currentQuestionIndex] == index,
                    ),
                  ),

                  SizedBox(height: 20),

                  // Explanation (if answered)
                  if (isAnswered)
                    Container(
                      padding: EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explanation',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            currentQuestion.explanation,
                            style: TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Navigation Buttons
          Container(
            padding: EdgeInsets.all(15),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: currentQuestionIndex == 0 ? null : _previousQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: Text('Previous', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: currentQuestionIndex == widget.exam.questions.length - 1
                            ? null
                            : _nextQuestion,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                        ),
                        child: Text('Next', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : _showSubmitConfirmation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: isSubmitting
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Submit Quiz',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(int index, String option, bool isSelected) {
    return GestureDetector(
      onTap: () => _selectAnswer(index),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue[50] : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.grey,
                  width: 2,
                ),
                color: isSelected ? Colors.blue : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(Icons.check, color: Colors.white, size: 14)
                  : SizedBox(),
            ),
            SizedBox(width: 15),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}