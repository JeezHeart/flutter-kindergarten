import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class User {
  final String name;
  final int age;
  final String avatar;
  final String kinderLevel;
  final DateTime loginTime;

  User({
    required this.name,
    required this.age,
    required this.avatar,
    required this.kinderLevel,
    required this.loginTime,
  });
}

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  User? _currentUser;
  bool _isLoggedIn = false;

  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  // Load saved user data when app starts
  Future<void> loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    
    if (isLoggedIn) {
      final name = prefs.getString('userName') ?? '';
      final age = prefs.getInt('userAge') ?? 0;
      final avatar = prefs.getString('userAvatar') ?? '';
      final kinderLevel = prefs.getString('userKinderLevel') ?? 'Kinder 1';
      final loginTimeStr = prefs.getString('loginTime');
      
      if (name.isNotEmpty && age > 0) {
        _currentUser = User(
          name: name,
          age: age,
          avatar: avatar,
          kinderLevel: kinderLevel,
          loginTime: loginTimeStr != null ? DateTime.parse(loginTimeStr) : DateTime.now(),
        );
        _isLoggedIn = true;
        notifyListeners();
      }
    }
  }

  // Save user data to device storage
  Future<void> _saveUserData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userName', user.name);
    await prefs.setInt('userAge', user.age);
    await prefs.setString('userAvatar', user.avatar);
    await prefs.setString('userKinderLevel', user.kinderLevel);
    await prefs.setString('loginTime', user.loginTime.toIso8601String());
  }

  // Simple login method (in a real app, this would connect to a backend)
  Future<bool> login(String name, String age, {String? avatar}) async {
    if (name.trim().isEmpty || age.trim().isEmpty) {
      return false;
    }

    int? ageInt = int.tryParse(age.trim());
    if (ageInt == null || ageInt < 3 || ageInt > 12) {
      return false;
    }

    // Use provided avatar or generate a simple one based on name
    String userAvatar = avatar ?? _generateAvatar(name);

    _currentUser = User(
      name: name.trim(),
      age: ageInt,
      avatar: userAvatar,
      kinderLevel: 'Kinder 1',
      loginTime: DateTime.now(),
    );

    _isLoggedIn = true;

    // Save to device storage
    await _saveUserData(_currentUser!);

    notifyListeners();
    return true;
  }

  // Update user profile fields
  Future<void> updateUser({String? name, int? age, String? avatar, String? kinderLevel}) async {
    if (_currentUser == null) return;
    _currentUser = User(
      name: name?.trim().isNotEmpty == true ? name!.trim() : _currentUser!.name,
      age: age ?? _currentUser!.age,
      avatar: avatar ?? _currentUser!.avatar,
      kinderLevel: kinderLevel ?? _currentUser!.kinderLevel,
      loginTime: _currentUser!.loginTime,
    );
    
    // Save updated data
    await _saveUserData(_currentUser!);
    
    notifyListeners();
  }

  Future<void> logout() async {
    // Clear saved data
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    _currentUser = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  String _generateAvatar(String name) {
    // Generate avatar based on name initials
    List<String> words = name.split(' ');
    if (words.length >= 2) {
      return '${words[0][0].toUpperCase()}${words[1][0].toUpperCase()}';
    } else {
      return name[0].toUpperCase();
    }
  }

  String get greeting {
    if (_currentUser == null) return 'Hello!';
    
    int hour = DateTime.now().hour;
    String timeGreeting;
    if (hour < 12) {
      timeGreeting = 'Good Morning';
    } else if (hour < 17) {
      timeGreeting = 'Good Afternoon';
    } else {
      timeGreeting = 'Good Evening';
    }
    
    return '$timeGreeting, ${_currentUser!.name}! You are ${_currentUser!.age} years old! 🌟';
  }
}
