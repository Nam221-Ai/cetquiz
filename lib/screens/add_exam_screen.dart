// lib/screens/add_exam_screen.dart
import 'package:cet177quiz/models/detail.dart';
import 'package:flutter/material.dart';
import 'package:cet177quiz/services/firebase_service.dart';

class AddExamScreen extends StatefulWidget {
  final Exam? exam;

  const AddExamScreen({this.exam});

  @override
  State<AddExamScreen> createState() => _AddExamScreenState();
}

class _AddExamScreenState extends State<AddExamScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final FirebaseService firebaseService = FirebaseService();
  
  List<Question> questions = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.exam != null) {
      titleController.text = widget.exam!.title;
      descriptionController.text = widget.exam!.description;
      questions = widget.exam!.questions;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _addQuestion() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddQuestionScreen(
          onQuestionAdded: (question) {
            setState(() {
              questions.add(question);
            });
          },
        ),
      ),
    );
  }

  void _editQuestion(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddQuestionScreen(
          question: questions[index],
          onQuestionAdded: (question) {
            setState(() {
              questions[index] = question;
            });
          },
        ),
      ),
    );
  }

  void _deleteQuestion(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Question'),
        content: Text('Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                questions.removeAt(index);
              });
              Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _saveExam() async {
    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter exam title')),
      );
      return;
    }

    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please add at least one question')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      String examId = widget.exam?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
      
      Exam newExam = Exam(
        id: examId,
        title: titleController.text,
        description: descriptionController.text,
        questions: questions,
        createdAt: widget.exam?.createdAt ?? DateTime.now(),
      );

      bool success;
      if (widget.exam != null) {
        success = await firebaseService.updateExam(examId, newExam);
      } else {
        success = await firebaseService.addExam(newExam);
      }

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.exam != null ? 'Exam updated successfully' : 'Exam created successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save exam'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              widget.exam != null ? 'Edit Exam' : 'Create New Exam',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),

            // Exam Title Input
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Exam Title',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            SizedBox(height: 15),

            // Exam Description Input
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            SizedBox(height: 20),

            // Questions Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Questions (${questions.length})',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _addQuestion,
                  icon: Icon(Icons.add),
                  label: Text('Add Question'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),

            // Questions List
            if (questions.isEmpty)
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text('No questions added yet'),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  return _buildQuestionCard(index);
                },
              ),
            SizedBox(height: 20),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isLoading ? null : _saveExam,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                child: isLoading
                    ? CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      )
                    : Text(
                        'Save Exam',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(int index) {
    Question q = questions[index];
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Q${index + 1}: ${q.question}',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.blue, size: 18),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                    onTap: () => _editQuestion(index),
                  ),
                  PopupMenuItem(
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red, size: 18),
                        SizedBox(width: 10),
                        Text('Delete'),
                      ],
                    ),
                    onTap: () => _deleteQuestion(index),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Options: ${q.options.length}',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
          SizedBox(height: 4),
          Text(
            'Answer: ${q.options[q.correctAnswer]}',
            style: TextStyle(fontSize: 11, color: Colors.green),
          ),
        ],
      ),
    );
  }
}

// Add Question Dialog
class AddQuestionScreen extends StatefulWidget {
  final Question? question;
  final Function(Question) onQuestionAdded;

  const AddQuestionScreen({
    this.question,
    required this.onQuestionAdded,
  });

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  late TextEditingController questionController;
  late List<TextEditingController> optionControllers;
  late TextEditingController explanationController;
  int correctAnswerIndex = 0;

  @override
  void initState() {
    super.initState();
    questionController = TextEditingController(
      text: widget.question?.question ?? '',
    );
    optionControllers = List.generate(
      4,
      (i) => TextEditingController(
        text: widget.question?.options[i] ?? '',
      ),
    );
    explanationController = TextEditingController(
      text: widget.question?.explanation ?? '',
    );
    correctAnswerIndex = widget.question?.correctAnswer ?? 0;
  }

  @override
  void dispose() {
    questionController.dispose();
    for (var controller in optionControllers) {
      controller.dispose();
    }
    explanationController.dispose();
    super.dispose();
  }

  void _saveQuestion() {
    if (questionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter question')),
      );
      return;
    }

    for (var controller in optionControllers) {
      if (controller.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please fill all options')),
        );
        return;
      }
    }

    Question question = Question(
      id: widget.question?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      question: questionController.text,
      options: optionControllers.map((c) => c.text).toList(),
      correctAnswer: correctAnswerIndex,
      explanation: explanationController.text,
    );

    widget.onQuestionAdded(question);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CET QUIZ 177'),
        backgroundColor: Colors.blue,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.question != null ? 'Edit Question' : 'Add Question',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            // Question Input
            TextField(
              controller: questionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Question',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            SizedBox(height: 15),

            // Options
            Text('Options', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SizedBox(height: 10),
            ...List.generate(
              4,
              (i) => Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: optionControllers[i],
                        decoration: InputDecoration(
                          labelText: 'Option ${i + 1}',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Radio(
                      value: i,
                      groupValue: correctAnswerIndex,
                      onChanged: (value) {
                        setState(() => correctAnswerIndex = value ?? 0);
                      },
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 15),

            // Explanation
            TextField(
              controller: explanationController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Explanation',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            SizedBox(height: 20),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveQuestion,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: Text('Save Question', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}