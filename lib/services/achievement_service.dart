import 'package:flutter/foundation.dart';
import '../models/achievement_model.dart';

class AchievementService extends ChangeNotifier {
  static final AchievementService _instance = AchievementService._internal();
  factory AchievementService() => _instance;
  AchievementService._internal();

  final List<Achievement> _achievements = [];
  final Map<String, int> _progressCounters = {};

  List<Achievement> get achievements => List.unmodifiable(_achievements);
  List<Achievement> get unlockedAchievements => 
    _achievements.where((a) => a.isUnlocked).toList();
  List<Achievement> get lockedAchievements => 
    _achievements.where((a) => !a.isUnlocked).toList();

  int get totalPoints => _achievements
    .where((a) => a.isUnlocked)
    .fold(0, (sum, achievement) => sum + achievement.points);

  void initialize() {
    _loadDefaultAchievements();
  }

  void _loadDefaultAchievements() {
    _achievements.clear();
    _achievements.addAll([
      // 📚 Alphabet Mastery
      Achievement(
        id: 'first_letter',
        title: 'First Letter',
        description: 'Complete your first alphabet lesson',
        emoji: '🅰️',
        category: 'alphabet',
        requiredCount: 1,
        points: 10,
        difficulty: 'easy',
      ),
      Achievement(
        id: 'vowel_master',
        title: 'Vowel Master',
        description: 'Learn all vowels (A, E, I, O, U)',
        emoji: '🔤',
        category: 'alphabet',
        requiredCount: 5,
        points: 25,
        difficulty: 'medium',
      ),
      Achievement(
        id: 'alphabet_explorer',
        title: 'Alphabet Explorer',
        description: 'Complete 10 alphabet lessons',
        emoji: '📝',
        category: 'alphabet',
        requiredCount: 10,
        points: 50,
        difficulty: 'medium',
      ),
      Achievement(
        id: 'letter_perfect',
        title: 'Letter Perfect',
        description: 'Complete all 26 letters',
        emoji: '🎯',
        category: 'alphabet',
        requiredCount: 26,
        points: 100,
        difficulty: 'hard',
      ),

      // 🎨 Color Expert
      Achievement(
        id: 'primary_colors',
        title: 'Primary Colors',
        description: 'Learn Red, Blue, Yellow',
        emoji: '🔴',
        category: 'colors',
        requiredCount: 3,
        points: 15,
        difficulty: 'easy',
      ),
      Achievement(
        id: 'rainbow_master',
        title: 'Rainbow Master',
        description: 'Complete all 10 color lessons',
        emoji: '🌈',
        category: 'colors',
        requiredCount: 10,
        points: 50,
        difficulty: 'medium',
      ),
      Achievement(
        id: 'color_mixer',
        title: 'Color Mixer',
        description: 'Learn about color combinations',
        emoji: '🎨',
        category: 'colors',
        requiredCount: 5,
        points: 35,
        difficulty: 'medium',
      ),

      // Special Achievements
      Achievement(
        id: 'avatar_master',
        title: 'Avatar Master',
        description: 'Select your first avatar',
        emoji: '🎭',
        category: 'special',
        requiredCount: 1,
        points: 5,
        difficulty: 'easy',
      ),
    ]);
  }

  // Track progress for different learning activities
  void trackAlphabetProgress(String letter) {
    _updateProgress('alphabet_lessons', 1);
    _updateProgress('vowel_lessons', _isVowel(letter) ? 1 : 0);
    _checkAndUnlockAchievements();
  }

  void trackColorProgress(String color) {
    _updateProgress('color_lessons', 1);
    if (['red', 'blue', 'yellow'].contains(color.toLowerCase())) {
      _updateProgress('primary_colors', 1);
    }
    // Track color combinations for Color Mixer achievement
    _updateProgress('color_combinations', 1);
    _checkAndUnlockAchievements();
  }

  void trackNumberProgress(int number) {
    _updateProgress('number_lessons', 1);
    _checkAndUnlockAchievements();
  }

  void trackShapeProgress(String shape) {
    _updateProgress('shape_lessons', 1);
    if (['circle', 'square', 'triangle'].contains(shape.toLowerCase())) {
      _updateProgress('basic_shapes', 1);
    }
    _checkAndUnlockAchievements();
  }

  void trackGameWin() {
    _updateProgress('game_wins', 1);
    _checkAndUnlockAchievements();
  }

  void trackDailyStreak(int streakDays) {
    _progressCounters['daily_streak'] = streakDays;
    _checkAndUnlockAchievements();
  }

  void trackAvatarSelection() {
    _updateProgress('avatar_selected', 1);
    _checkAndUnlockAchievements();
  }

  void trackLevelUp(int level) {
    _progressCounters['current_level'] = level;
    _checkAndUnlockAchievements();
  }

  void _updateProgress(String key, int increment) {
    _progressCounters[key] = (_progressCounters[key] ?? 0) + increment;
  }

  void _checkAndUnlockAchievements() {
    for (var achievement in _achievements) {
      if (!achievement.isUnlocked) {
        int currentProgress = _getCurrentProgress(achievement);
        
        // Update progress
        int index = _achievements.indexOf(achievement);
        _achievements[index] = achievement.copyWith(
          currentProgress: currentProgress,
        );

        // Check if achievement should be unlocked
        if (currentProgress >= achievement.requiredCount) {
          _unlockAchievement(achievement.id);
        }
      }
    }
    notifyListeners();
  }

  int _getCurrentProgress(Achievement achievement) {
    switch (achievement.id) {
      case 'first_letter':
      case 'alphabet_explorer':
      case 'letter_perfect':
        return _progressCounters['alphabet_lessons'] ?? 0;
      case 'vowel_master':
        return _progressCounters['vowel_lessons'] ?? 0;
      case 'primary_colors':
        return _progressCounters['primary_colors'] ?? 0;
      case 'rainbow_master':
        return _progressCounters['color_lessons'] ?? 0;
      case 'color_mixer':
        return _progressCounters['color_combinations'] ?? 0;
      case 'avatar_master':
        return _progressCounters['avatar_selected'] ?? 0;
      default:
        return 0;
    }
  }

  void _unlockAchievement(String achievementId) {
    int index = _achievements.indexWhere((a) => a.id == achievementId);
    if (index != -1 && !_achievements[index].isUnlocked) {
      _achievements[index] = _achievements[index].copyWith(
        isUnlocked: true,
        unlockedDate: DateTime.now(),
      );
      
      // Show achievement notification (you can implement this)
      _showAchievementNotification(_achievements[index]);
    }
  }

  void _showAchievementNotification(Achievement achievement) {
    // This could trigger a popup or notification in the UI
    print('🎉 Achievement Unlocked: ${achievement.title}');
  }

  bool _isVowel(String letter) {
    return ['a', 'e', 'i', 'o', 'u'].contains(letter.toLowerCase());
  }

  List<AchievementCategory> getAchievementCategories() {
    Map<String, List<Achievement>> categorizedAchievements = {};
    
    for (var achievement in _achievements) {
      if (!categorizedAchievements.containsKey(achievement.category)) {
        categorizedAchievements[achievement.category] = [];
      }
      categorizedAchievements[achievement.category]!.add(achievement);
    }

    return categorizedAchievements.entries.map((entry) {
      return AchievementCategory(
        id: entry.key,
        name: _getCategoryName(entry.key),
        emoji: _getCategoryEmoji(entry.key),
        color: _getCategoryColor(entry.key),
        achievements: entry.value,
      );
    }).toList();
  }

  String _getCategoryName(String categoryId) {
    switch (categoryId) {
      case 'alphabet': return 'Alphabet Mastery';
      case 'colors': return 'Color Expert';
      case 'special': return 'Special';
      default: return 'Other';
    }
  }

  String _getCategoryEmoji(String categoryId) {
    switch (categoryId) {
      case 'alphabet': return '📚';
      case 'colors': return '🎨';
      case 'special': return '⭐';
      default: return '🏆';
    }
  }

  String _getCategoryColor(String categoryId) {
    switch (categoryId) {
      case 'alphabet': return '0xFF4CAF50';
      case 'colors': return '0xFFFF9800';
      case 'special': return '0xFF9C27B0';
      default: return '0xFF607D8B';
    }
  }
}
