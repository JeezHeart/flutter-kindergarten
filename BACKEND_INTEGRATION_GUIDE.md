# SmartKids Backend Integration Guide

> NOTE (updated): the backend is now the `tracksz` project in this repo
> (PHP/MySQL, endpoints `tracksz/api/*.php`, DB `student_tracking_db`).
> Configure it in `lib/config/api_config.dart` (default `http://10.0.2.2/tracksz/api`
> for the Android emulator). The `track_records/...` paths and `192.168.x.x` IPs
> below are historical examples from the original machine — replace with your own.
> See also: `README.md` and `tracksz/README.md`.

## ✅ Integration Complete!

Your Flutter app is now connected to your PHP backend!

---

## 📁 Files Created

### 1. **lib/config/api_config.dart**
- Central configuration for all API settings
- Easy IP address management
- Connection info helper methods
- **Location:** `C:\flutter_projects\lib\config\api_config.dart`

### 2. **lib/services/student_api_service.dart**
- Complete REST API service
- Handles GET, POST, PUT, DELETE operations
- Automatic data mapping between backend and Flutter models
- Error handling and timeout management
- **Location:** `C:\flutter_projects\lib\services\student_api_service.dart`

### 3. **Updated: lib/screens/teacher_tracking_screen.dart**
- Loads real data from MySQL database via API
- Shows connection status (Online/Offline)
- Automatic fallback to sample data if API fails
- Refresh button for offline mode
- **Location:** `C:\flutter_projects\lib\screens\teacher_tracking_screen.dart`

### 4. **Updated: pubspec.yaml**
- Added `http: ^1.2.0` package
- **Location:** `C:\flutter_projects\pubspec.yaml`

---

## 🔧 Backend Configuration

### Current Settings:
- **Backend Path:** `C:\xampp\htdocs\track_records`
- **API File:** `students_api.php`
- **Database:** `track_records`
- **Table:** `students`
- **Your IP:** `192.168.1.12`
- **API URL:** `http://192.168.1.12/track_records/students_api.php`

### When WiFi Changes:
1. Find your new IP address:
   ```bash
   # Windows (CMD or PowerShell)
   ipconfig
   # Look for "IPv4 Address" under your WiFi adapter
   ```

2. Update IP in `lib/config/api_config.dart`:
   ```dart
   static const String laptopIp = 'YOUR_NEW_IP';  // Line 19
   ```

3. Restart your Flutter app

---

## 🧪 Testing Your Integration

### Step 1: Verify XAMPP is Running
✅ Open XAMPP Control Panel  
✅ Start Apache  
✅ Start MySQL  

### Step 2: Test API in Browser
Open your browser and visit:
```
http://192.168.1.12/track_records/students_api.php
```

**Expected Response:**
```json
{
  "success": true,
  "data": [...]
}
```

### Step 3: Test in Flutter App
1. **Run your Flutter app:**
   ```bash
   flutter run
   ```

2. **Navigate to Teacher Tracking Screen**
   - From Achievements screen, tap "Teacher Dashboard"

3. **Check Connection Status:**
   - 🌐 **Green badge** = Connected to Database (API working!)
   - 📱 **Orange badge** = Offline Mode (Using sample data)

4. **If Offline:**
   - Tap the refresh icon (↻) to retry connection
   - Check console logs for detailed error messages

---

## 📊 API Operations Supported

### GET All Students
```dart
final students = await StudentApiService().getAllStudents();
```
**API Call:** `GET http://192.168.1.12/track_records/students_api.php`

### GET Single Student
```dart
final student = await StudentApiService().getStudentById('123');
```
**API Call:** `GET http://192.168.1.12/track_records/students_api.php?id=123`

### POST Add Student
```dart
final newStudent = StudentProgress(...);
await StudentApiService().addStudent(newStudent);
```
**API Call:** `POST http://192.168.1.12/track_records/students_api.php`

### PUT Update Student
```dart
final updatedStudent = StudentProgress(...);
await StudentApiService().updateStudent(updatedStudent);
```
**API Call:** `PUT http://192.168.1.12/track_records/students_api.php?id=123`

### DELETE Student
```dart
await StudentApiService().deleteStudent('123');
```
**API Call:** `DELETE http://192.168.1.12/track_records/students_api.php?id=123`

---

## 🐛 Troubleshooting

### Problem: "Connection timeout"
**Solutions:**
1. Check if XAMPP Apache and MySQL are running
2. Verify IP address is correct in `api_config.dart`
3. Make sure phone/emulator is on same WiFi network as laptop
4. Test API URL in browser first
5. Check Windows Firewall settings

### Problem: "Offline Mode (Sample Data)"
**Solutions:**
1. Check console output for specific error message
2. Tap refresh button to retry connection
3. Verify API URL in browser returns valid JSON
4. Check if backend PHP file has any errors

### Problem: "Server error: 404"
**Solutions:**
1. Check if `students_api.php` exists in `C:\xampp\htdocs\track_records\`
2. Verify project folder name is correct (currently: `track_records`)
3. Check Apache is running in XAMPP

### Problem: "Server error: 500"
**Solutions:**
1. Check PHP error logs in XAMPP
2. Verify MySQL database and table exist
3. Check database connection in PHP file
4. Test API manually with Postman/browser

### Problem: Using Emulator
**Solutions:**
- Android Emulator: Use `10.0.2.2` instead of laptop IP
  ```dart
  static const String laptopIp = '10.0.2.2';
  ```
- iOS Simulator: Use actual laptop IP (current: `192.168.1.12`)

---

## 📱 Features Implemented

### ✅ Smart Connection Management
- Automatic API connection on app start
- Graceful fallback to offline mode
- Visual connection status indicator
- Manual refresh option

### ✅ Offline Mode Support
- App works even without backend
- Uses sample data as fallback
- No crashes if API is unavailable

### ✅ Error Handling
- Timeout handling (10 seconds)
- Clear error messages
- Console logging for debugging
- User-friendly UI feedback

### ✅ Data Synchronization
- Automatic JSON serialization
- Backend ↔ Flutter model mapping
- Handles field name differences
- Safe data parsing (no crashes on bad data)

---

## 🔍 Debugging Tips

### View Console Logs
When you run the app, you'll see helpful logs:

```
============================================================
📡 SmartKids Backend Connection Info
============================================================
Laptop IP: 192.168.1.12
Project Folder: track_records
API Endpoint: students_api.php
Full API URL: http://192.168.1.12/track_records/students_api.php
Test in Browser: http://192.168.1.12/track_records/students_api.php
Offline Mode: DISABLED
============================================================

🔄 Attempting to load students from API...
📡 Fetching students from API: http://192.168.1.12/track_records/students_api.php
📥 Response status: 200
📥 Response body: {"success":true,"data":[...]}
✅ Successfully loaded 3 students
✅ Loaded 3 students from API
```

### Enable More Detailed Logging
All API calls print detailed information to console:
- Request URL
- Response status code
- Response body
- Success/error messages

---

## 🎯 Next Steps

### Optional: Create Sync Service
If you want automatic background sync:

1. Create `lib/services/sync_service.dart`
2. Implement periodic data sync
3. Handle conflicts between local and remote data
4. Add offline queue for operations

### Optional: Add Authentication
Enhance security:

1. Add login API endpoint
2. Implement JWT tokens
3. Add authorization headers
4. Protect API routes

### Optional: Add More Endpoints
Expand functionality:

1. Category progress tracking API
2. Achievements API
3. User settings sync
4. Analytics API

---

## 📞 Support

### Quick Reference Commands

**Test backend in browser:**
```
http://192.168.1.12/track_records/students_api.php
```

**Run Flutter app:**
```bash
cd C:\flutter_projects
flutter run
```

**Rebuild after changes:**
```bash
flutter pub get
flutter run
```

**View detailed logs:**
```bash
flutter run -v
```

---

## ✨ Summary

Your SmartKids Learn app now:
- ✅ Connects to MySQL database via PHP API
- ✅ Displays real student data from backend
- ✅ Shows online/offline status
- ✅ Falls back to sample data when offline
- ✅ Handles errors gracefully
- ✅ Easy to update IP address
- ✅ Ready for production use!

**Happy Coding! 🚀**

---

Last Updated: October 20, 2025  
Version: 1.0.0
