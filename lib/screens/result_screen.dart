// lib/screens/result_screen.dart
import 'package:cet177quiz/models/detail.dart';
import 'package:flutter/material.dart';


class ResultScreen extends StatefulWidget {
  final Exam exam;
  final int score;
  final List<int> userAnswers;

  const ResultScreen({
    required this.exam,
    required this.score,
    required this.userAnswers,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late double percentage;

  @override
  void initState() {
    super.initState();
    percentage = (widget.score / widget.exam.questions.length) * 100;
  }

  String _getGrade() {
    if (percentage >= 90) return 'A';
    if (percentage >= 80) return 'B';
    if (percentage >= 70) return 'C';
    if (percentage >= 60) return 'D';
    return 'F';
  }

  Color _getScoreColor() {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    Color scoreColor = _getScoreColor();
    String grade = _getGrade();

    return Scaffold(
      appBar: AppBar(
        title: Text('CET QUIZ 177'),
        backgroundColor: Colors.blue,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Score Card
            Container(
              color: scoreColor.withOpacity(0.1),
              padding: EdgeInsets.all(30),
              child: Center(
                child: Column(
                  children: [
                    Text(
                      'Quiz Completed!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),

                    // Score Circle
                    Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scoreColor.withOpacity(0.2),
                        border: Border.all(color: scoreColor, width: 3),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: scoreColor,
                              ),
                            ),
                            Text(
                              'Grade: $grade',
                              style: TextStyle(
                                fontSize: 16,
                                color: scoreColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Score Summary
                    Text(
                      '${widget.score} out of ${widget.exam.questions.length}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Correct Answers: ${widget.score}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green,
                      ),
                    ),
                    Text(
                      'Incorrect Answers: ${widget.exam.questions.length - widget.score}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Exam Title
            Container(
              padding: EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.exam.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    widget.exam.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),

            // Answer Review
            Container(
              padding: EdgeInsets.symmetric(horizontal: 15),
              child: Text(
                'Answer Review',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 10),

            // Answers List
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 15),
              itemCount: widget.exam.questions.length,
              itemBuilder: (context, index) {
                return _buildAnswerReview(index);
              },
            ),

            SizedBox(height: 20),

            // Action Buttons
            Container(
              padding: EdgeInsets.all(15),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                      ),
                      child: Text(
                        'Back to Dashboard',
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
      ),
    );
  }

  Widget _buildAnswerReview(int index) {
    var question = widget.exam.questions[index];
    int userAnswer = widget.userAnswers[index];
    bool isCorrect = userAnswer == question.correctAnswer;
    bool isAnswered = userAnswer != -1;

    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: !isAnswered ? Colors.grey[300]! : isCorrect ? Colors.green : Colors.red,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(8),
        color: !isAnswered
            ? Colors.grey[50]
            : isCorrect
                ? Colors.green[50]
                : Colors.red[50],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Q${index + 1}: ${question.question}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: !isAnswered
                      ? Colors.grey[200]
                      : isCorrect
                          ? Colors.green[200]
                          : Colors.red[200],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  !isAnswered ? 'Unanswered' : isCorrect ? 'Correct' : 'Wrong',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: !isAnswered
                        ? Colors.grey[700]
                        : isCorrect
                            ? Colors.green[700]
                            : Colors.red[700],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          if (isAnswered) ...[
            Text(
              'Your Answer: ${question.options[userAnswer]}',
              style: TextStyle(
                fontSize: 12,
                color: isCorrect ? Colors.green[700] : Colors.red[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (!isCorrect && isAnswered) ...[
            SizedBox(height: 8),
            Text(
              'Correct Answer: ${question.options[question.correctAnswer]}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.green[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (question.explanation.isNotEmpty) ...[
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Explanation:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    question.explanation,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.blue[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}