import 'package:flutter/material.dart';

class GamificationService extends ChangeNotifier {
  static final GamificationService _instance = GamificationService._internal();
  factory GamificationService() => _instance;
  GamificationService._internal();

  // User progress data
  int _totalPoints = 0;
  int _currentStreak = 0;
  int _longestStreak = 0;
  int _lessonsCompleted = 0;
  int _currentLevel = 1;
  int _experiencePoints = 0;
  int _hearts = 5;
  int _maxHearts = 5;
  DateTime? _lastActivityDate;

  // Getters
  int get totalPoints => _totalPoints;
  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;
  int get lessonsCompleted => _lessonsCompleted;
  int get currentLevel => _currentLevel;
  int get experiencePoints => _experiencePoints;
  int get hearts => _hearts;
  int get maxHearts => _maxHearts;
  DateTime? get lastActivityDate => _lastActivityDate;

  // Level requirements (XP needed for each level)
  final List<int> _levelRequirements = [
    0, 100, 250, 500, 800, 1200, 1700, 2300, 3000, 4000, // Levels 1-10
    5000, 6500, 8000, 10000, 12500, 15000, 18000, 22000, 27000, 32000, // Levels 11-20
  ];

  // Achievements
  final Map<String, bool> _achievements = {
    'first_lesson': false,
    'streak_3': false,
    'streak_7': false,
    'streak_30': false,
    'level_5': false,
    'level_10': false,
    'points_1000': false,
    'points_5000': false,
    'perfect_lesson': false,
    'speed_demon': false,
  };

  // Get current level progress
  double get levelProgress {
    if (_currentLevel >= _levelRequirements.length) return 1.0;
    
    int currentLevelXP = _levelRequirements[_currentLevel - 1];
    int nextLevelXP = _levelRequirements[_currentLevel];
    int progressXP = _experiencePoints - currentLevelXP;
    int levelXPNeeded = nextLevelXP - currentLevelXP;
    
    return (progressXP / levelXPNeeded).clamp(0.0, 1.0);
  }

  // Get XP needed for next level
  int get xpNeededForNextLevel {
    if (_currentLevel >= _levelRequirements.length) return 0;
    return _levelRequirements[_currentLevel] - _experiencePoints;
  }

  // Add points and update streak
  void addPoints(int points, {bool isCorrect = true}) {
    _totalPoints += points;
    _experiencePoints += points;
    
    if (isCorrect) {
      _currentStreak++;
      if (_currentStreak > _longestStreak) {
        _longestStreak = _currentStreak;
      }
    } else {
      _currentStreak = 0;
      _hearts = (_hearts - 1).clamp(0, _maxHearts);
    }
    
    _checkLevelUp();
    _checkAchievements();
    _lastActivityDate = DateTime.now();
    notifyListeners();
  }

  // Complete a lesson
  void completeLesson({int bonusPoints = 0, bool perfect = false}) {
    _lessonsCompleted++;
    _totalPoints += 100 + bonusPoints;
    _experiencePoints += 100 + bonusPoints;
    
    if (perfect) {
      _totalPoints += 50;
      _experiencePoints += 50;
      _achievements['perfect_lesson'] = true;
    }
    
    _checkLevelUp();
    _checkAchievements();
    _lastActivityDate = DateTime.now();
    notifyListeners();
  }

  // Check for level up
  void _checkLevelUp() {
    while (_currentLevel < _levelRequirements.length && 
           _experiencePoints >= _levelRequirements[_currentLevel]) {
      _currentLevel++;
      // Level up bonus (removed gems)
      _hearts = _maxHearts; // Restore hearts on level up
    }
  }

  // Check achievements
  void _checkAchievements() {
    // First lesson
    if (_lessonsCompleted >= 1 && !_achievements['first_lesson']!) {
      _achievements['first_lesson'] = true;
    }
    
    // Streak achievements
    if (_currentStreak >= 3 && !_achievements['streak_3']!) {
      _achievements['streak_3'] = true;
    }
    if (_currentStreak >= 7 && !_achievements['streak_7']!) {
      _achievements['streak_7'] = true;
    }
    if (_currentStreak >= 30 && !_achievements['streak_30']!) {
      _achievements['streak_30'] = true;
    }
    
    // Level achievements
    if (_currentLevel >= 5 && !_achievements['level_5']!) {
      _achievements['level_5'] = true;
    }
    if (_currentLevel >= 10 && !_achievements['level_10']!) {
      _achievements['level_10'] = true;
    }
    
    // Points achievements
    if (_totalPoints >= 1000 && !_achievements['points_1000']!) {
      _achievements['points_1000'] = true;
    }
    if (_totalPoints >= 5000 && !_achievements['points_5000']!) {
      _achievements['points_5000'] = true;
    }
  }

  // Use hearts
  bool useHeart() {
    if (_hearts > 0) {
      _hearts--;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Restore hearts (simplified - no gem cost)
  void restoreHearts() {
    _hearts = _maxHearts;
    notifyListeners();
  }

  // Get achievement status
  bool hasAchievement(String achievement) {
    return _achievements[achievement] ?? false;
  }

  // Get all achievements
  Map<String, bool> get allAchievements => Map.from(_achievements);

  // Get completed achievements count
  int get completedAchievementsCount {
    return _achievements.values.where((completed) => completed).length;
  }

  // Get total achievements count
  int get totalAchievementsCount => _achievements.length;

  // Get achievement progress
  double get achievementProgress {
    return completedAchievementsCount / totalAchievementsCount;
  }

  // Get streak status
  String getStreakStatus() {
    if (_currentStreak == 0) {
      return 'Start your streak!';
    } else if (_currentStreak < 3) {
      return 'Keep it up!';
    } else if (_currentStreak < 7) {
      return 'Great streak!';
    } else if (_currentStreak < 30) {
      return 'Amazing streak!';
    } else {
      return 'Legendary streak!';
    }
  }

  // Get level title
  String getLevelTitle() {
    if (_currentLevel <= 5) {
      return 'Beginner';
    } else if (_currentLevel <= 10) {
      return 'Explorer';
    } else if (_currentLevel <= 15) {
      return 'Adventurer';
    } else if (_currentLevel <= 20) {
      return 'Master';
    } else {
      return 'Legend';
    }
  }

  // Reset daily progress (called at midnight)
  void resetDailyProgress() {
    DateTime now = DateTime.now();
    if (_lastActivityDate == null || 
        _lastActivityDate!.day != now.day) {
      _currentStreak = 0;
      _hearts = _maxHearts;
      notifyListeners();
    }
  }
}