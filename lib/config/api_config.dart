/// API Configuration for the tracksz PHP backend.
///
/// Backend: the `tracksz` project in this repo (PHP + MySQL via XAMPP).
/// Endpoints: <baseUrl>/api/students.php, achievements.php, activities.php,
///            progress.php, dashboard.php (see tracksz/README.md).
///
/// How to connect:
/// - Android emulator:  http://10.0.2.2/tracksz/api
/// - iOS simulator:     http://localhost/tracksz/api
/// - Physical device:   http://<your-computer-ip>/tracksz/api
///   (find it with `ipconfig`, look for "IPv4 Address"; phone and PC must
///   share the same WiFi; allow Apache through Windows Firewall).
///
/// The dev API key is seeded by tracksz/database/setup.sql.
/// Replace it before any shared/production use.

class ApiConfig {
  // ============================================================================
  // EDIT THIS FOR YOUR MACHINE
  // ============================================================================
  /// Base URL of the tracksz API (no trailing slash).
  /// Default targets the Android emulator. Change to your LAN IP for devices.
  static const String baseUrl = 'http://10.0.2.2/tracksz/api';

  /// DEV-ONLY API key (must match the `api_keys` table in your local DB).
  static const String apiKey = 'dev_key_replace_before_production_7f3a9c2e5b1d8f4a';

  // ============================================================================
  // ENDPOINTS (match tracksz/api/*.php)
  // ============================================================================
  static String get studentsApiUrl => '$baseUrl/students.php';
  static String get achievementsApiUrl => '$baseUrl/achievements.php';
  static String get activitiesApiUrl => '$baseUrl/activities.php';
  static String get progressApiUrl => '$baseUrl/progress.php';
  static String get dashboardApiUrl => '$baseUrl/dashboard.php';

  // ============================================================================
  // CONNECTION SETTINGS
  // ============================================================================
  /// Timeout duration for API requests (in seconds)
  static const int timeoutSeconds = 10;

  /// Enable/disable offline mode
  static const bool offlineMode = false;

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Test if API is reachable
  /// Returns the test URL you can paste in browser to verify
  static String get testUrl => studentsApiUrl;

  /// Get connection info for debugging
  static Map<String, String> getConnectionInfo() {
    return {
      'Base URL': baseUrl,
      'Students API': studentsApiUrl,
      'Test in Browser': testUrl,
      'Offline Mode': offlineMode ? 'ENABLED' : 'DISABLED',
    };
  }

  /// Print connection info to console (useful for debugging)
  static void printConnectionInfo() {
    print('\n' + '=' * 60);
    print('tracksz Backend Connection Info');
    print('=' * 60);
    getConnectionInfo().forEach((key, value) {
      print('$key: $value');
    });
    print('=' * 60 + '\n');
  }
}

// ============================================================================
// QUICK REFERENCE
// ============================================================================
//
// Backend setup:
// 1. Install XAMPP, copy the `tracksz` folder to C:/xampp/htdocs/tracksz
// 2. Import tracksz/database/setup.sql in phpMyAdmin
// 3. Copy tracksz/config/config.example.php to tracksz/config/config.php
// 4. Verify in browser: http://localhost/tracksz/api/dashboard.php (after login)
//    or test_api page: http://localhost/tracksz/test_api.html
//
// Troubleshooting:
// - Make sure XAMPP Apache and MySQL are running
// - Test URL in browser first before running the app
// - Phone/emulator must be on the same network as the PC for LAN IPs
// - For the Android emulator use 10.0.2.2 instead of localhost or LAN IP
// - Check Windows Firewall if connection fails
// ============================================================================
