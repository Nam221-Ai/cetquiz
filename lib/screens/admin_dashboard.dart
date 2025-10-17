// lib/screens/admin_dashboard.dart

// 1. เปลี่ยน import จาก firebase_auth มาเป็น model ของเรา
import 'package:cet177quiz/models/detail.dart'; 
import 'package:flutter/material.dart';
import 'package:cet177quiz/services/firebase_service.dart';
import 'package:cet177quiz/screens/exam_management.dart';
import 'package:cet177quiz/screens/score_summary_screen.dart';
import 'package:cet177quiz/screens/login_screen.dart';

class AdminDashboard extends StatefulWidget {
  final User user; 

  const AdminDashboard({Key? key, required this.user}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirebaseService firebaseService = FirebaseService();
  int totalUsers = 0;
  int totalExams = 0;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  void _loadStatistics() async {
    int users = await firebaseService.getTotalUsers();
    int exams = await firebaseService.getTotalExams();
    
    if (mounted) {
      setState(() {
        totalUsers = users;
        totalExams = exams;
      });
    }
  }

  void _logout() async {
    await firebaseService.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (Route<dynamic> route) => false,
      );
    }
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
            tooltip: 'Logout',
            icon: Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Admin Dashboard',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              // 3. ข้อมูลที่แสดงผลก็จะมาจาก Model ที่ถูกต้อง
              Text(
                'Welcome, ${widget.user.displayName}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 30),

              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      title: 'Users',
                      count: totalUsers.toString(),
                      icon: Icons.people,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: _buildStatCard(
                      title: 'Quizzes',
                      count: totalExams.toString(),
                      icon: Icons.quiz,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 30),

              // Menu Items
              Text(
                'Management',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 15),

              // Manage Quizzes
              _buildMenuCard(
                icon: Icons.edit,
                title: 'Manage Quizzes',
                subtitle: 'Create, edit, delete',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ExamManagement(),
                    ),
                  ).then((_) => _loadStatistics()); // Refresh stats when returning
                },
              ),
              SizedBox(height: 15),

              // View Statistics
              _buildMenuCard(
                icon: Icons.bar_chart,
                title: 'View Statistics',
                subtitle: 'Scores and performance',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ScoreSummaryScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // (โค้ดส่วน _buildStatCard และ _buildMenuCard เหมือนเดิม ไม่ต้องแก้ไข)

  Widget _buildStatCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    // ... โค้ดส่วนนี้เหมือนเดิม ...
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 10),
          Text(
            count,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    // ... โค้ดส่วนนี้เหมือนเดิม ...
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blue, size: 28),
            SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
          ],
        ),
      ),
    );
  }
}