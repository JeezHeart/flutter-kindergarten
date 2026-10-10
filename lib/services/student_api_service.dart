import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/student_progress_model.dart';

/// Student API Service - Handles all REST API calls to PHP backend
///
/// Connects to the tracksz backend (see lib/config/api_config.dart).
/// Database: student_tracking_db.students table
///
/// Supports:
/// - GET all students
/// - POST add new student
/// - PUT update student
/// - DELETE student

class StudentApiService {
  // Singleton pattern - only one instance throughout the app
  static final StudentApiService _instance = StudentApiService._internal();
  factory StudentApiService() => _instance;
  StudentApiService._internal();

  /// Headers for JSON requests
  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ============================================================================
  // GET - Fetch All Students
  // ============================================================================
  
  /// Fetch all students from database
  /// Returns: List of StudentProgress objects
  /// Throws: Exception if API call fails
  Future<List<StudentProgress>> getAllStudents() async {
    try {
      print('📡 Fetching students from API: ${ApiConfig.studentsApiUrl}');
      
      // Make GET request to API
      final response = await http.get(
        Uri.parse(ApiConfig.studentsApiUrl),
        headers: _headers,
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
        onTimeout: () {
          throw TimeoutException('Connection timeout. Check if XAMPP is running.');
        },
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      // Check if request was successful
      if (response.statusCode == 200) {
        // Parse JSON response
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        
        if (jsonResponse['success'] == true) {
          // Convert JSON array to List<StudentProgress>
          final List<dynamic> studentsJson = jsonResponse['data'] ?? [];
          final List<StudentProgress> students = studentsJson
              .map((json) => _mapBackendToModel(json))
              .toList();
          
          print('✅ Successfully loaded ${students.length} students');
          return students;
        } else {
          throw Exception(jsonResponse['message'] ?? 'Failed to load students');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching students: $e');
      rethrow;
    }
  }

  // ============================================================================
  // POST - Add New Student
  // ============================================================================
  
  /// Add a new student to database
  /// Returns: Created StudentProgress object
  /// Throws: Exception if API call fails
  Future<StudentProgress> addStudent(StudentProgress student) async {
    try {
      print('📡 Adding new student: ${student.studentName}');
      
      // Convert model to backend format
      final Map<String, dynamic> studentData = _mapModelToBackend(student);
      
      // Make POST request to API
      final response = await http.post(
        Uri.parse(ApiConfig.studentsApiUrl),
        headers: _headers,
        body: jsonEncode(studentData),
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
        onTimeout: () {
          throw TimeoutException('Connection timeout. Check if XAMPP is running.');
        },
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      // Check if request was successful
      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        
        if (jsonResponse['success'] == true) {
          print('✅ Student added successfully');
          
          // Return the created student (with ID from database)
          if (jsonResponse['data'] != null) {
            return _mapBackendToModel(jsonResponse['data']);
          } else {
            // If API doesn't return data, return the original with updated timestamp
            return student;
          }
        } else {
          throw Exception(jsonResponse['message'] ?? 'Failed to add student');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error adding student: $e');
      rethrow;
    }
  }

  // ============================================================================
  // PUT - Update Student
  // ============================================================================
  
  /// Update existing student in database
  /// Returns: Updated StudentProgress object
  /// Throws: Exception if API call fails
  Future<StudentProgress> updateStudent(StudentProgress student) async {
    try {
      print('📡 Updating student: ${student.studentName} (ID: ${student.studentId})');
      
      // Convert model to backend format
      final Map<String, dynamic> studentData = _mapModelToBackend(student);
      
      // Make PUT request to API with student ID in URL
      final response = await http.put(
        Uri.parse('${ApiConfig.studentsApiUrl}?id=${student.studentId}'),
        headers: _headers,
        body: jsonEncode(studentData),
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
        onTimeout: () {
          throw TimeoutException('Connection timeout. Check if XAMPP is running.');
        },
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      // Check if request was successful
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        
        if (jsonResponse['success'] == true) {
          print('✅ Student updated successfully');
          
          // Return the updated student
          if (jsonResponse['data'] != null) {
            return _mapBackendToModel(jsonResponse['data']);
          } else {
            return student;
          }
        } else {
          throw Exception(jsonResponse['message'] ?? 'Failed to update student');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error updating student: $e');
      rethrow;
    }
  }

  // ============================================================================
  // DELETE - Remove Student
  // ============================================================================
  
  /// Delete student from database
  /// Returns: true if successful
  /// Throws: Exception if API call fails
  Future<bool> deleteStudent(String studentId) async {
    try {
      print('📡 Deleting student ID: $studentId');
      
      // Make DELETE request to API with student ID in URL
      final response = await http.delete(
        Uri.parse('${ApiConfig.studentsApiUrl}?id=$studentId'),
        headers: _headers,
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
        onTimeout: () {
          throw TimeoutException('Connection timeout. Check if XAMPP is running.');
        },
      );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      // Check if request was successful
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        
        if (jsonResponse['success'] == true) {
          print('✅ Student deleted successfully');
          return true;
        } else {
          throw Exception(jsonResponse['message'] ?? 'Failed to delete student');
        }
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error deleting student: $e');
      rethrow;
    }
  }

  // ============================================================================
  // GET - Fetch Single Student (Optional)
  // ============================================================================
  
  /// Fetch a single student by ID
  /// Returns: StudentProgress object
  /// Throws: Exception if API call fails
  Future<StudentProgress?> getStudentById(String studentId) async {
    try {
      print('📡 Fetching student ID: $studentId');
      
      final response = await http.get(
        Uri.parse('${ApiConfig.studentsApiUrl}?id=$studentId'),
        headers: _headers,
      ).timeout(
        Duration(seconds: ApiConfig.timeoutSeconds),
        onTimeout: () {
          throw TimeoutException('Connection timeout. Check if XAMPP is running.');
        },
      );

      print('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        
        if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
          print('✅ Student found');
          return _mapBackendToModel(jsonResponse['data']);
        }
      }
      
      return null;
    } catch (e) {
      print('❌ Error fetching student: $e');
      return null;
    }
  }

  // ============================================================================
  // HELPER METHODS - Data Mapping
  // ============================================================================
  
  /// Map backend JSON data to StudentProgress model
  /// Handles any field name differences between backend and Flutter model
  StudentProgress _mapBackendToModel(Map<String, dynamic> json) {
    try {
      // Parse category progress from JSON string if needed
      Map<String, CategoryProgress> categoryProgress = {};
      
      if (json['category_progress'] != null) {
        if (json['category_progress'] is String) {
          // If it's a JSON string, parse it
          final categoryData = jsonDecode(json['category_progress']);
          categoryProgress = (categoryData as Map<String, dynamic>)
              .map((key, value) => MapEntry(key, CategoryProgress.fromJson(value)));
        } else if (json['category_progress'] is Map) {
          // If it's already a map
          categoryProgress = (json['category_progress'] as Map<String, dynamic>)
              .map((key, value) => MapEntry(key, CategoryProgress.fromJson(value)));
        }
      }

      // Parse unlocked achievements from JSON string if needed
      List<String> unlockedAchievements = [];
      if (json['unlocked_achievements'] != null) {
        if (json['unlocked_achievements'] is String) {
          unlockedAchievements = List<String>.from(jsonDecode(json['unlocked_achievements']));
        } else if (json['unlocked_achievements'] is List) {
          unlockedAchievements = List<String>.from(json['unlocked_achievements']);
        }
      }

      return StudentProgress(
        studentId: json['id']?.toString() ?? json['student_id']?.toString() ?? '',
        studentName: json['student_name'] ?? json['name'] ?? '',
        lastActivity: _parseDateTime(json['last_activity']),
        totalPoints: _parseInt(json['total_points']),
        currentLevel: _parseInt(json['current_level']),
        categoryProgress: categoryProgress,
        unlockedAchievements: unlockedAchievements,
        totalPlayTime: _parseInt(json['total_play_time']),
        overallProgress: _parseDouble(json['overall_progress']),
      );
    } catch (e) {
      print('⚠️ Error mapping backend data to model: $e');
      print('⚠️ JSON: $json');
      rethrow;
    }
  }

  /// Map StudentProgress model to backend format
  /// Converts data to match your PHP API expectations
  Map<String, dynamic> _mapModelToBackend(StudentProgress student) {
    return {
      'id': student.studentId,
      'student_name': student.studentName,
      'last_activity': student.lastActivity.toIso8601String(),
      'total_points': student.totalPoints,
      'current_level': student.currentLevel,
      'category_progress': jsonEncode(
        student.categoryProgress.map((key, value) => MapEntry(key, value.toJson()))
      ),
      'unlocked_achievements': jsonEncode(student.unlockedAchievements),
      'total_play_time': student.totalPlayTime,
      'overall_progress': student.overallProgress,
    };
  }

  // ============================================================================
  // UTILITY METHODS - Safe Parsing
  // ============================================================================
  
  /// Safely parse string to DateTime
  DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  /// Safely parse to int
  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Safely parse to double
  double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // ============================================================================
  // CONNECTION TEST
  // ============================================================================
  
  /// Test connection to backend API
  /// Returns: true if API is reachable, false otherwise
  Future<bool> testConnection() async {
    try {
      print('🔍 Testing connection to: ${ApiConfig.studentsApiUrl}');
      
      final response = await http.get(
        Uri.parse(ApiConfig.studentsApiUrl),
        headers: _headers,
      ).timeout(
        Duration(seconds: 5),
        onTimeout: () {
          throw TimeoutException('Connection timeout');
        },
      );

      print('📥 Test response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        print('✅ Connection successful!');
        return true;
      } else {
        print('⚠️ Server responded with status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Connection failed: $e');
      print('💡 Make sure:');
      print('   1. XAMPP Apache and MySQL are running');
      print('   2. The base URL is correct (see lib/config/api_config.dart)');
      print('   3. Phone/emulator is on same WiFi network');
      print('   4. Test URL in browser: ${ApiConfig.testUrl}');
      return false;
    }
  }
}
