// lib/screens/score_summary_screen.dart
import 'package:cet177quiz/models/detail.dart';
import 'package:flutter/material.dart';
import 'package:cet177quiz/services/firebase_service.dart';

class ScoreSummaryScreen extends StatefulWidget {
  @override
  State<ScoreSummaryScreen> createState() => _ScoreSummaryScreenState();
}

class _ScoreSummaryScreenState extends State<ScoreSummaryScreen> {
  final FirebaseService firebaseService = FirebaseService();
  List<Score> allScores = [];
  List<User> allUsers = [];
  bool isLoading = true;
  String selectedExamFilter = 'All';
  List<String> examFilters = ['All'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    try {
      List<Score> scores = await firebaseService.getAllScores();
      List<User> users = await firebaseService.getAllUsers();

      // Get unique exam titles for filter
      Set<String> exams = {'All'};
      for (var score in scores) {
        exams.add(score.examTitle);
      }

      setState(() {
        allScores = scores;
        allUsers = users;
        examFilters = exams.toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  String _getUserName(String userId) {
    try {
      User user = allUsers.firstWhere((u) => u.uid == userId);
      return user.displayName;
    } catch (e) {
      return 'Unknown User';
    }
  }

  List<Score> _getFilteredScores() {
    if (selectedExamFilter == 'All') {
      return allScores;
    }
    return allScores.where((score) => score.examTitle == selectedExamFilter).toList();
  }

  double _getAverageScore(List<Score> scores) {
    if (scores.isEmpty) return 0;
    double total = scores.fold(0, (sum, score) => sum + score.getPercentage());
    return total / scores.length;
  }

  double _getHighestScore(List<Score> scores) {
    if (scores.isEmpty) return 0;
    return scores.map((s) => s.getPercentage()).reduce((a, b) => a > b ? a : b);
  }

  double _getLowestScore(List<Score> scores) {
    if (scores.isEmpty) return 0;
    return scores.map((s) => s.getPercentage()).reduce((a, b) => a < b ? a : b);
  }

  @override
  Widget build(BuildContext context) {
    List<Score> filteredScores = _getFilteredScores();
    double avgScore = _getAverageScore(filteredScores);
    double highestScore = _getHighestScore(filteredScores);
    double lowestScore = _getLowestScore(filteredScores);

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
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Score Statistics',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Total Submissions: ${filteredScores.length}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Filter Dropdown
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: DropdownButton<String>(
                      value: selectedExamFilter,
                      isExpanded: true,
                      items: examFilters.map((exam) {
                        return DropdownMenuItem(
                          value: exam,
                          child: Text(exam),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedExamFilter = value ?? 'All';
                        });
                      },
                    ),
                  ),
                  SizedBox(height: 20),

                  // Statistics Cards
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                title: 'Average',
                                value: '${avgScore.toStringAsFixed(1)}%',
                                icon: Icons.trending_up,
                                color: Colors.blue,
                              ),
                            ),
                            SizedBox(width: 15),
                            Expanded(
                              child: _buildStatCard(
                                title: 'Highest',
                                value: '${highestScore.toStringAsFixed(1)}%',
                                icon: Icons.arrow_upward,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                title: 'Lowest',
                                value: '${lowestScore.toStringAsFixed(1)}%',
                                icon: Icons.arrow_downward,
                                color: Colors.red,
                              ),
                            ),
                            SizedBox(width: 15),
                            Expanded(
                              child: _buildStatCard(
                                title: 'Total Users',
                                value: allUsers.length.toString(),
                                icon: Icons.people,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),

                  // Scores List
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Detailed Results',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: 15),

                  if (filteredScores.isEmpty)
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 20),
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text('No scores available'),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filteredScores.length,
                      itemBuilder: (context, index) {
                        return _buildScoreCard(filteredScores[index]);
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
              fontSize: 18,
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

  Widget _buildScoreCard(Score score) {
    Color statusColor = score.getPercentage() >= 60 ? Colors.green : Colors.red;
    String userName = _getUserName(score.userId);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(15),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      score.examTitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.3)),
                ),
                child: Text(
                  '${score.getPercentage().toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Score: ${score.score}/${score.totalQuestions}',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                'Completed: ${_formatDate(score.completedAt)}',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}