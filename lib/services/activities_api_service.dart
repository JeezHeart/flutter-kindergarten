import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/activity_model.dart';

/// Activities API Service - Handles activity tracking REST API calls
///
/// Connects to the tracksz backend (see lib/config/api_config.dart).
/// Database: student_tracking_db.activities table
///
/// Supports:
/// - Log new activity
/// - Get student activities
/// - Get available lessons
/// - Get achievements
/// - Get student achievements

class ActivitiesApiService {
  // Singleton pattern
  static final ActivitiesApiService _instance = ActivitiesApiService._internal();
  factory ActivitiesApiService() => _instance;
  ActivitiesApiService._internal();

  /// API URL for activities (tracksz/api/activities.php)
  static String get activitiesApiUrl => ApiConfig.activitiesApiUrl;

  /// Headers for JSON requests
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ============================================================================
  // POST - Log Activity
  // ============================================================================
  
  /// Log a new activity for a student
  /// 
  /// This will:
  /// - Save activity to database
  /// - Update student progress
  /// - Check and award achievements
  /// 
  /// Returns: true if successful
  Future<bool> logActivity({
    required int studentId,
    required String activityType,
    required String activityName,
    required int pointsEarned,
    required int timeSpent,
    required double accuracy,
    String? notes,
  }) async {
    try {
      print('📝 Logging activity: $activityName for student $studentId');

      final response = await http.post(
        Uri.parse(activitiesApiUrl),
        headers: _headers,
        body: jsonEncode({
          'log_activity': true,
          'student_id': studentId,
          'activity_type': activityType,
          'activity_name': activityName,
          'points_earned': pointsEarned,
          'time_spent': timeSpent,
          'accuracy': accuracy,
          'notes': notes,
        }),
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
      );

      print('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        
        if (jsonResponse['success'] == true) {
          print('✅ Activity logged successfully');
          return true;
        } else {
          print('❌ Error: ${jsonResponse['message']}');
          return false;
        }
      }
      
      return false;
    } catch (e) {
      print('❌ Error logging activity: $e');
      return false;
    }
  }

  // ============================================================================
  // GET - Student Activities
  // ============================================================================
  
  /// Get all activities for a specific student
  /// Returns: List of Activity objects
  Future<List<Activity>> getStudentActivities(int studentId) async {
    try {
      print('📡 Fetching activities for student $studentId');

      final response = await http.get(
        Uri.parse('$activitiesApiUrl?student_id=$studentId'),
        headers: _headers,
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
      );

      print('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        final activities = jsonList.map((json) => Activity.fromJson(json)).toList();
        
        print('✅ Loaded ${activities.length} activities');
        return activities;
      }
      
      return [];
    } catch (e) {
      print('❌ Error fetching activities: $e');
      return [];
    }
  }

  // ============================================================================
  // GET - Lessons
  // ============================================================================
  
  /// Get all available lessons
  /// 
  /// Optional: filter by category
  /// - category: 'learn', 'play', 'songs', 'achievements', or null for all
  Future<List<Lesson>> getLessons({String? category}) async {
    try {
      print('📡 Fetching lessons${category != null ? " for $category" : ""}');

      String url = '$activitiesApiUrl?lessons=true';
      if (category != null) {
        url += '&category=$category';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
      );

      print('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        final lessons = jsonList.map((json) => Lesson.fromJson(json)).toList();
        
        print('✅ Loaded ${lessons.length} lessons');
        return lessons;
      }
      
      return [];
    } catch (e) {
      print('❌ Error fetching lessons: $e');
      return [];
    }
  }

  // ============================================================================
  // GET - Achievements
  // ============================================================================
  
  /// Get all available achievements
  Future<List<AchievementBadge>> getAllAchievements() async {
    try {
      print('📡 Fetching all achievements');

      final response = await http.get(
        Uri.parse('$activitiesApiUrl?achievements=true'),
        headers: _headers,
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
      );

      print('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        final achievements = jsonList.map((json) => AchievementBadge.fromJson(json)).toList();
        
        print('✅ Loaded ${achievements.length} achievements');
        return achievements;
      }
      
      return [];
    } catch (e) {
      print('❌ Error fetching achievements: $e');
      return [];
    }
  }

  /// Get student's earned achievements
  Future<List<AchievementBadge>> getStudentAchievements(int studentId) async {
    try {
      print('📡 Fetching achievements for student $studentId');

      final response = await http.get(
        Uri.parse('$activitiesApiUrl?student_achievements=$studentId'),
        headers: _headers,
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
      );

      print('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        final achievements = jsonList.map((json) => AchievementBadge.fromJson(json)).toList();
        
        print('✅ Loaded ${achievements.length} earned achievements');
        return achievements;
      }
      
      return [];
    } catch (e) {
      print('❌ Error fetching student achievements: $e');
      return [];
    }
  }

  // ============================================================================
  // DELETE - Activity
  // ============================================================================
  
  /// Delete an activity (admin/teacher only)
  Future<bool> deleteActivity(int activityId) async {
    try {
      print('🗑️ Deleting activity $activityId');

      final response = await http.delete(
        Uri.parse(activitiesApiUrl),
        headers: _headers,
        body: jsonEncode({
          'id': activityId,
        }),
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
      );

      print('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        
        if (jsonResponse['success'] == true) {
          print('✅ Activity deleted');
          return true;
        }
      }
      
      return false;
    } catch (e) {
      print('❌ Error deleting activity: $e');
      return false;
    }
  }

  // ============================================================================
  // HELPER - Get Activity Statistics
  // ============================================================================
  
  /// Get activity statistics for a student
  /// Returns summary data for dashboards/reports
  Future<Map<String, dynamic>> getActivityStats(int studentId) async {
    final activities = await getStudentActivities(studentId);
    
    if (activities.isEmpty) {
      return {
        'totalActivities': 0,
        'totalPoints': 0,
        'totalTime': 0,
        'averageAccuracy': 0.0,
        'categoryCounts': {
          'learn': 0,
          'play': 0,
          'songs': 0,
          'achievements': 0,
        },
      };
    }

    // Calculate statistics
    final totalActivities = activities.length;
    final totalPoints = activities.fold<int>(0, (sum, a) => sum + a.pointsEarned);
    final totalTime = activities.fold<int>(0, (sum, a) => sum + a.timeSpent);
    final averageAccuracy = activities.fold<double>(0.0, (sum, a) => sum + a.accuracy) / totalActivities;

    // Count by category
    final categoryCounts = {
      'learn': activities.where((a) => a.activityType == 'learn').length,
      'play': activities.where((a) => a.activityType == 'play').length,
      'songs': activities.where((a) => a.activityType == 'songs').length,
      'achievements': activities.where((a) => a.activityType == 'achievements').length,
    };

    return {
      'totalActivities': totalActivities,
      'totalPoints': totalPoints,
      'totalTime': totalTime,
      'averageAccuracy': averageAccuracy,
      'categoryCounts': categoryCounts,
      'recentActivities': activities.take(5).toList(),
    };
  }

  // ============================================================================
  // CONNECTION TEST
  // ============================================================================
  
  /// Test connection to activities API
  Future<bool> testConnection() async {
    try {
      print('🔍 Testing activities API connection');

      final response = await http.get(
        Uri.parse('$activitiesApiUrl?lessons=true'),
        headers: _headers,
      ).timeout(Duration(seconds: 5));

      print('📥 Test response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        print('✅ Activities API is reachable!');
        return true;
      }
      
      return false;
    } catch (e) {
      print('❌ Activities API connection failed: $e');
      return false;
    }
  }
}
