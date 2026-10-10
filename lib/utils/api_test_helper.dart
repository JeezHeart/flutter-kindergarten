import 'package:flutter/material.dart';
import '../config/api_config.dart';
import '../services/student_api_service.dart';
import '../models/student_progress_model.dart';

/// API Test Helper - Use this to quickly test your backend connection
/// 
/// Usage:
/// 1. Import this file in any screen
/// 2. Call ApiTestHelper.showTestDialog(context)
/// 3. Test your connection with one tap!

class ApiTestHelper {
  static final StudentApiService _apiService = StudentApiService();

  /// Show test dialog with connection test button
  static void showTestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🧪 API Connection Test'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Backend Configuration:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                _buildInfoRow('Base URL', ApiConfig.baseUrl),
                _buildInfoRow('Students API', ApiConfig.studentsApiUrl),
                _buildInfoRow('Activities API', ApiConfig.activitiesApiUrl),
                const Divider(height: 20),
                const Text(
                  'API URL:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                SelectableText(
                  ApiConfig.studentsApiUrl,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'monospace',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  '💡 Tip: Copy this URL and test it in your browser first!',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                Navigator.of(context).pop();
                await testConnection(context);
              },
              icon: const Icon(Icons.science),
              label: const Text('Test Connection'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF58CC02),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Test API connection
  static Future<void> testConnection(BuildContext context) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Testing connection...'),
            ],
          ),
        );
      },
    );

    try {
      // Test connection
      final isConnected = await _apiService.testConnection();
      
      // Close loading dialog
      Navigator.of(context).pop();

      if (isConnected) {
        // Try to fetch students
        try {
          final students = await _apiService.getAllStudents();
          _showSuccessDialog(context, students.length);
        } catch (e) {
          _showPartialSuccessDialog(context, e.toString());
        }
      } else {
        _showErrorDialog(context, 'Connection failed. Check console for details.');
      }
    } catch (e) {
      Navigator.of(context).pop();
      _showErrorDialog(context, e.toString());
    }
  }

  /// Show success dialog
  static void _showSuccessDialog(BuildContext context, int studentCount) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF58CC02), size: 30),
              SizedBox(width: 10),
              Text('✅ Connection Successful!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Flutter app is successfully connected to your backend!',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              _buildInfoRow('API URL', ApiConfig.studentsApiUrl),
              _buildInfoRow('Students Found', '$studentCount'),
              _buildInfoRow('Database', 'student_tracking_db'),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF58CC02).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF58CC02)),
                ),
                child: const Text(
                  '🎉 Everything is working perfectly!\nYou can now use the Teacher Tracking screen to view real data.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Awesome!'),
            ),
          ],
        );
      },
    );
  }

  /// Show partial success (connected but no data)
  static void _showPartialSuccessDialog(BuildContext context, String error) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.orange, size: 30),
              SizedBox(width: 10),
              Text('⚠️ Partial Success'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('API is reachable, but there was an issue fetching data:'),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  error,
                  style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                '💡 Possible issues:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Text('• Database table might be empty'),
              const Text('• PHP API might have errors'),
              const Text('• JSON format might be incorrect'),
              const SizedBox(height: 10),
              const Text(
                'Check PHP error logs in XAMPP.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  /// Show error dialog
  static void _showErrorDialog(BuildContext context, String error) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error, color: Colors.red, size: 30),
              SizedBox(width: 10),
              Text('❌ Connection Failed'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Could not connect to backend:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    error,
                    style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  '🔧 Troubleshooting Steps:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text('1. Check if XAMPP Apache is running'),
                const Text('2. Check if MySQL is running'),
                const Text('3. Verify base URL in lib/config/api_config.dart'),
                const Text('4. Test API URL in browser first'),
                const Text('5. Check Windows Firewall settings'),
                const Text('6. Ensure phone/emulator on same WiFi'),
                const SizedBox(height: 10),
                const Divider(),
                const Text(
                  'Test URL in Browser:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                SelectableText(
                  ApiConfig.testUrl,
                  style: const TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                testConnection(context);
              },
              child: const Text('Retry'),
            ),
          ],
        );
      },
    );
  }

  /// Helper to build info rows
  static Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// Print connection info to console
  static void printConnectionInfo() {
    ApiConfig.printConnectionInfo();
  }

  /// Create a sample student for testing POST
  static StudentProgress createSampleStudent() {
    return StudentProgress(
      studentId: DateTime.now().millisecondsSinceEpoch.toString(),
      studentName: 'Test Student',
      lastActivity: DateTime.now(),
      totalPoints: 100,
      currentLevel: 1,
      categoryProgress: {
        'Alphabet': CategoryProgress(
          categoryName: 'Alphabet',
          completedLessons: 5,
          totalLessons: 26,
          accuracy: 0.85,
          lastAccessed: DateTime.now(),
          timeSpent: 15,
          completedTopics: ['A-F'],
        ),
      },
      unlockedAchievements: ['first_letter'],
      totalPlayTime: 15,
      overallProgress: 0.2,
    );
  }
}
