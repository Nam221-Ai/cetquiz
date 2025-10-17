// lib/services/firebase_service.dart
import 'package:cet177quiz/models/detail.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_database/firebase_database.dart';

class FirebaseService {
  final auth.FirebaseAuth _auth = auth.FirebaseAuth.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // ==================== AUTH ====================
  
  Future<User?> register(String email, String pwd, String name) async {
    try {
      print('📝 Creating auth user: $email');
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: pwd,
      );
      
      final uid = result.user!.uid;
      print('✓ Auth created, uid: $uid');
      
      final user = User(
        uid: uid,
        email: email,
        displayName: name,
        isAdmin: false,
        createdAt: DateTime.now(),
      );
      
      print('💾 Saving to database...');
      await _db.ref('users/$uid').set(user.toMap());
      print('✓ User saved to database');
      
      return user;
    } on auth.FirebaseAuthException catch (e) {
      print('❌ Auth error: ${e.message}');
      return null;
    } catch (e) {
      print('❌ Register error: $e');
      return null;
    }
  }

  Future<User?> login(String email, String pwd) async {
    try {
      print('🔐 Logging in: $email');
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: pwd,
      );
      
      final uid = result.user!.uid;
      print('✓ Auth success, uid: $uid');
      
      final snapshot = await _db.ref('users/$uid').get();
      if (!snapshot.exists) {
        print('❌ No user data in database');
        return null;
      }
      
      print('✓ Found user data');
      final data = snapshot.value;
      
      if (data is! Map) {
        print('❌ Invalid user data format');
        return null;
      }
      
      // Convert to Map<String, dynamic>
      final userData = Map<String, dynamic>.from(data);
      print('✓ User data converted');
      return User.fromMap(userData);
      
    } on auth.FirebaseAuthException catch (e) {
      print('❌ Auth error: ${e.message}');
      return null;
    } catch (e) {
      print('❌ Login error: $e');
      return null;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  // ==================== EXAMS ====================
  
  Future<bool> addExam(Exam exam) async {
    try {
      await _db.ref('exams/${exam.id}').set(exam.toMap());
      print('✓ Exam added');
      return true;
    } catch (e) {
      print('❌ Error adding exam: $e');
      return false;
    }
  }

  Future<List<Exam>> getExams() async {
    try {
      final snapshot = await _db.ref('exams').get();
      if (!snapshot.exists) {
        print('ℹ️ No exams found');
        return [];
      }
      
      final data = snapshot.value as Map;
      return data.entries.map((e) {
        final exam = Map<String, dynamic>.from(e.value as Map);
        return Exam.fromMap(e.key.toString(), exam);
      }).toList();
    } catch (e) {
      print('❌ Error getting exams: $e');
      return [];
    }
  }

  Future<Exam?> getExamById(String id) async {
    try {
      final snapshot = await _db.ref('exams/$id').get();
      if (!snapshot.exists) return null;
      
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return Exam.fromMap(id, data);
    } catch (e) {
      print('❌ Error getting exam: $e');
      return null;
    }
  }

  Future<bool> updateExam(String id, Exam exam) async {
    try {
      await _db.ref('exams/$id').set(exam.toMap());
      print('✓ Exam updated');
      return true;
    } catch (e) {
      print('❌ Error updating exam: $e');
      return false;
    }
  }

  Future<bool> deleteExam(String id) async {
    try {
      await _db.ref('exams/$id').remove();
      print('✓ Exam deleted');
      return true;
    } catch (e) {
      print('❌ Error deleting exam: $e');
      return false;
    }
  }

  // ==================== SCORES ====================
  
  Future<bool> saveScore(Score score) async {
    try {
      final key = _db.ref('scores').push().key;
      if (key == null) {
        print('❌ Failed to generate score ID');
        return false;
      }
      
      final scoreData = Score(
        id: key,
        userId: score.userId,
        examId: score.examId,
        examTitle: score.examTitle,
        score: score.score,
        totalQuestions: score.totalQuestions,
        completedAt: score.completedAt,
        userAnswers: score.userAnswers,
      );
      
      await _db.ref('scores/$key').set(scoreData.toMap());
      print('✓ Score saved');
      return true;
    } catch (e) {
      print('❌ Error saving score: $e');
      return false;
    }
  }

  Future<List<Score>> getUserScores(String uid) async {
    try {
      final snapshot = await _db.ref('scores').get();
      if (!snapshot.exists) {
        print('ℹ️ No scores found');
        return [];
      }
      
      final data = snapshot.value as Map;
      return data.entries
          .where((e) {
            final score = Map<String, dynamic>.from(e.value as Map);
            return score['userId'] == uid;
          })
          .map((e) {
            final score = Map<String, dynamic>.from(e.value as Map);
            return Score.fromMap(e.key.toString(), score);
          })
          .toList();
    } catch (e) {
      print('❌ Error getting user scores: $e');
      return [];
    }
  }

  Future<List<Score>> getAllScores() async {
    try {
      final snapshot = await _db.ref('scores').get();
      if (!snapshot.exists) return [];
      
      final data = snapshot.value as Map;
      return data.entries.map((e) {
        final score = Map<String, dynamic>.from(e.value as Map);
        return Score.fromMap(e.key.toString(), score);
      }).toList();
    } catch (e) {
      print('❌ Error getting all scores: $e');
      return [];
    }
  }

  // ==================== STATS ====================
  
  Future<int> getTotalUsers() async {
    try {
      final snapshot = await _db.ref('users').get();
      if (!snapshot.exists) return 0;
      return (snapshot.value as Map).length;
    } catch (e) {
      print('❌ Error getting total users: $e');
      return 0;
    }
  }

  Future<int> getTotalExams() async {
    try {
      final snapshot = await _db.ref('exams').get();
      if (!snapshot.exists) return 0;
      return (snapshot.value as Map).length;
    } catch (e) {
      print('❌ Error getting total exams: $e');
      return 0;
    }
  }

  Future<List<User>> getAllUsers() async {
    try {
      final snapshot = await _db.ref('users').get();
      if (!snapshot.exists) return [];
      
      final data = snapshot.value as Map;
      return data.entries.map((e) {
        final user = Map<String, dynamic>.from(e.value as Map);
        return User.fromMap(user);
      }).toList();
    } catch (e) {
      print('❌ Error getting all users: $e');
      return [];
    }
  }
}