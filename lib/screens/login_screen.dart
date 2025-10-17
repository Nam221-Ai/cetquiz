// lib/screens/login_screen.dart
import 'package:cet177quiz/models/detail.dart'; // <-- 1. เพิ่ม import สำหรับ User Model
import 'package:cet177quiz/screens/register.dart';
import 'package:flutter/material.dart';
import 'package:cet177quiz/services/firebase_service.dart';
import 'package:cet177quiz/screens/admin_dashboard.dart';
import 'package:cet177quiz/screens/user_dashboard.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FirebaseService firebaseService = FirebaseService();
  bool isLoading = false;
  String errorMessage = '';
  bool obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void handleLogin() async {
    // ... โค้ดส่วน handleLogin เหมือนเดิม ไม่ต้องแก้ไข ...
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      setState(() {
        errorMessage = 'กรุณากรอกอีเมลและรหัสผ่าน';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      var user = await firebaseService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      if (!mounted) return;

      if (user != null) {
        if (user.isAdmin) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => AdminDashboard(user: user)),
          );
        } else {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => UserDashboard(user: user)),
          );
        }
      } else {
        setState(() {
          errorMessage = 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'เกิดข้อผิดพลาด: $e';
      });
    } finally {
      if(mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // <-- 3. เพิ่มฟังก์ชันสำหรับสร้าง User จำลอง และนำทาง
  void _navigateToDashboardAsTest(bool asAdmin) {
    // สร้างข้อมูลผู้ใช้จำลองขึ้นมา
    final User dummyUser = User(
      uid: asAdmin ? 'test_admin_uid' : 'test_user_uid',
      email: asAdmin ? 'test@admin.com' : 'test@user.com',
      displayName: asAdmin ? 'Test Admin' : 'Test User',
      isAdmin: asAdmin,
      createdAt: DateTime.now(),
    );

    // นำทางไปยังหน้าที่ต้องการ
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => asAdmin
            ? AdminDashboard(user: dummyUser)
            : UserDashboard(user: dummyUser),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('CET QUIZ 177'),
        backgroundColor: Colors.blue,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Title
              Text(
                'Welcome',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                'Sign in to continue',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              SizedBox(height: 40),

              // Email & Password Fields...
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  hintText: 'Email',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Password',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(obscurePassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () {
                      setState(() {
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Error Message
              if (errorMessage.isNotEmpty)
                Text(errorMessage, style: TextStyle(color: Colors.red)),
              SizedBox(height: 20),

              // Login & Register Buttons...
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : handleLogin,
                  child: isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Login', style: TextStyle(color: Colors.white, fontSize: 16)),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                ),
              ),
              SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => RegisterScreen()),
                    );
                  },
                  child: Text('Create account'),
                ),
              ),
              SizedBox(height: 30),

              // <-- 4. เพิ่มปุ่มสำหรับทดสอบตรงนี้
              Text(
                '--- For Development Only ---',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => _navigateToDashboardAsTest(true), // ไปหน้า Admin
                  style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.red)),
                  child: Text('Enter as Admin (Test)', style: TextStyle(color: Colors.red)),
                ),
              ),
              SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => _navigateToDashboardAsTest(false), // ไปหน้า User
                  style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.green)),
                  child: Text('Enter as User (Test)', style: TextStyle(color: Colors.green)),
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}