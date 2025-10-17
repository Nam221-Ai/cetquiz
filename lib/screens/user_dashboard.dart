// lib/screens/user_dashboard.dart
import 'package:cet177quiz/models/detail.dart';
import 'package:flutter/material.dart';
import 'package:cet177quiz/services/firebase_service.dart';
import 'package:cet177quiz/screens/quiz_screen.dart';
import 'package:cet177quiz/screens/login_screen.dart';

class UserDashboard extends StatefulWidget {
  final User user;

  const UserDashboard({required this.user});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  final FirebaseService firebaseService = FirebaseService();
  List<Exam> exams = [];
  List<Score> scores = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
  try {
    List<Exam> loadedExams = await firebaseService.getExams();
    
    // ถ้ายังไม่มีข้อสอบ ให้เพิ่มตัวอย่าง
    if (loadedExams.isEmpty) {
      loadedExams = [
        Exam(
          id: 'exam_001',
          title: 'Flutter and Firebase Basics',
          description: 'แบบทดสอบเบื้องต้น',
          questions: [
            Question(
              id: '1',
              question: 'Flutter คืออะไร?',
              options: ['Framework สำหรับ Mobile', 'ภาษาโปรแกรมมิง', 'Database', 'Web Server'],
              correctAnswer: 0,
              explanation: 'Flutter คือ UI framework จากค่าย Google',
            ),
            Question(
              id: '2',
              question: 'ภาษาที่ใช้ในการเขียน Flutter คืออะไร?',
              options: ['JavaScript', 'Dart', 'Python', 'Java'],
              correctAnswer: 1,
              explanation: 'Flutter ใช้ภาษา Dart',
            ),
            Question(
              id: '3',
              question: 'Firebase Database ชนิดไหนใช้ใน Project นี้?',
              options: ['Cloud Firestore', 'Realtime Database', 'SQL Database', 'MongoDB'],
              correctAnswer: 1,
              explanation: 'ใช้ Firebase Realtime Database',
            ),
          ],
          createdAt: DateTime.now(),
        ),
      ];
    }
    
    List<Score> loadedScores = await firebaseService.getUserScores(widget.user.uid);
    
    setState(() {
      exams = loadedExams;
      scores = loadedScores;
      isLoading = false;
    });
  } catch (e) {
    setState(() {
      isLoading = false;
    });
  }
}

  void _startQuiz(Exam exam) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizScreen(
          exam: exam,
          user: widget.user,
          onQuizCompleted: () {
            _loadData(); // Reload scores
          },
        ),
      ),
    );
  }

  double _getAverageScore() {
    if (scores.isEmpty) return 0;
    double total = scores.fold(0, (sum, score) => sum + score.getPercentage());
    return total / scores.length;
  }

  void _logout() async {
    await firebaseService.logout();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CET QUIZ 177'),
        backgroundColor: Colors.blue,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Section
                  Container(
                    color: Colors.blue,
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          widget.user.displayName,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Stats Section
                  Container(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Statistics',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                title: 'Completed',
                                value: scores.length.toString(),
                                icon: Icons.done_all,
                                color: Colors.green,
                              ),
                            ),
                            SizedBox(width: 15),
                            Expanded(
                              child: _buildStatCard(
                                title: 'Average',
                                value: '${_getAverageScore().toStringAsFixed(1)}%',
                                icon: Icons.trending_up,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Available Quizzes Section
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Available Quizzes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),

                  // Quizzes List
                  if (exams.isEmpty)
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 20),
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('No quizzes available'),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      itemCount: exams.length,
                      itemBuilder: (context, index) {
                        return _buildQuizCard(exams[index]);
                      },
                    ),

                  SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizCard(Exam exam) {
    // Check if user already completed this exam
    Score? completedScore = scores.firstWhere(
      (score) => score.examId == exam.id,
      orElse: () => Score(
        id: '',
        userId: '',
        examId: '',
        examTitle: '',
        score: 0,
        totalQuestions: 0,
        completedAt: DateTime.now(),
        userAnswers: [],
      ),
    );

    bool isCompleted = completedScore.id.isNotEmpty;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(15),
        title: Text(
          exam.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            Text(
              exam.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.quiz, size: 14, color: Colors.blue),
                SizedBox(width: 5),
                Text(
                  '${exam.questions.length} questions',
                  style: TextStyle(fontSize: 12, color: Colors.blue),
                ),
              ],
            ),
            if (isCompleted) ...[
              SizedBox(height: 8),
              Text(
                'Score: ${completedScore.score}/${completedScore.totalQuestions} (${completedScore.getPercentage().toStringAsFixed(1)}%)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () => _startQuiz(exam),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            padding: EdgeInsets.symmetric(horizontal: 15),
          ),
          child: Text(
            isCompleted ? 'Retake' : 'Start',
            style: TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      ),
    );
  }
}