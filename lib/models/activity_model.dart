/// Activity Model - Represents a logged student activity
///
/// Backend table: activities (tracksz/api/activities.php)
/// Database table: activities

class Activity {
  final int id;
  final int studentId;
  final String activityType; // 'learn', 'play', 'songs', 'achievements'
  final String activityName;
  final int pointsEarned;
  final int timeSpent; // in minutes
  final double accuracy; // 0-100
  final DateTime activityDate;
  final String? notes;

  Activity({
    required this.id,
    required this.studentId,
    required this.activityType,
    required this.activityName,
    required this.pointsEarned,
    required this.timeSpent,
    required this.accuracy,
    required this.activityDate,
    this.notes,
  });

  /// Create from JSON (from API)
  factory Activity.fromJson(Map<String, dynamic> json) {
    return Activity(
      id: json['id'] ?? 0,
      studentId: json['student_id'] ?? 0,
      activityType: json['activity_type'] ?? 'learn',
      activityName: json['activity_name'] ?? '',
      pointsEarned: json['points_earned'] ?? 0,
      timeSpent: json['time_spent'] ?? 0,
      accuracy: (json['accuracy'] ?? 0).toDouble(),
      activityDate: DateTime.parse(json['activity_date'] ?? DateTime.now().toIso8601String()),
      notes: json['notes'],
    );
  }

  /// Convert to JSON (for API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'activity_type': activityType,
      'activity_name': activityName,
      'points_earned': pointsEarned,
      'time_spent': timeSpent,
      'accuracy': accuracy,
      'activity_date': activityDate.toIso8601String(),
      'notes': notes,
    };
  }

  /// Get emoji for activity type
  String get emoji {
    switch (activityType) {
      case 'learn':
        return '📚';
      case 'play':
        return '🎮';
      case 'songs':
        return '🎵';
      case 'achievements':
        return '🏆';
      default:
        return '📝';
    }
  }

  /// Get color for activity type
  String get colorHex {
    switch (activityType) {
      case 'learn':
        return '#4CAF50';
      case 'play':
        return '#2196F3';
      case 'songs':
        return '#9C27B0';
      case 'achievements':
        return '#FF9800';
      default:
        return '#999999';
    }
  }
}

/// Lesson Model - Represents available learning content
/// 
/// Database table: lessons

class Lesson {
  final int id;
  final String title;
  final String category; // 'learn', 'play', 'songs', 'achievements'
  final String description;
  final int pointsValue;
  final String difficulty; // 'easy', 'medium', 'hard'
  final int estimatedTime; // in minutes
  final bool isActive;

  Lesson({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.pointsValue,
    required this.difficulty,
    required this.estimatedTime,
    this.isActive = true,
  });

  /// Create from JSON
  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      category: json['category'] ?? 'learn',
      description: json['description'] ?? '',
      pointsValue: json['points_value'] ?? 10,
      difficulty: json['difficulty'] ?? 'easy',
      estimatedTime: json['estimated_time'] ?? 10,
      isActive: (json['is_active'] ?? 1) == 1,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'points_value': pointsValue,
      'difficulty': difficulty,
      'estimated_time': estimatedTime,
      'is_active': isActive ? 1 : 0,
    };
  }

  /// Get emoji for category
  String get emoji {
    switch (category) {
      case 'learn':
        return '📚';
      case 'play':
        return '🎮';
      case 'songs':
        return '🎵';
      case 'achievements':
        return '🏆';
      default:
        return '📝';
    }
  }

  /// Get difficulty color
  String get difficultyColor {
    switch (difficulty) {
      case 'easy':
        return '#4CAF50';
      case 'medium':
        return '#FF9800';
      case 'hard':
        return '#F44336';
      default:
        return '#999999';
    }
  }
}

/// Achievement Badge Model
/// 
/// Database table: achievements

class AchievementBadge {
  final int id;
  final String name;
  final String description;
  final String icon;
  final String category;
  final String requirementType; // 'points', 'activities', 'streak', 'perfect_score'
  final int requirementValue;
  final String badgeLevel; // 'bronze', 'silver', 'gold', 'platinum'
  final DateTime? earnedDate; // null if not earned yet

  AchievementBadge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.category,
    required this.requirementType,
    required this.requirementValue,
    required this.badgeLevel,
    this.earnedDate,
  });

  /// Create from JSON
  factory AchievementBadge.fromJson(Map<String, dynamic> json) {
    return AchievementBadge(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      icon: json['icon'] ?? '🏆',
      category: json['category'] ?? '',
      requirementType: json['requirement_type'] ?? 'points',
      requirementValue: json['requirement_value'] ?? 0,
      badgeLevel: json['badge_level'] ?? 'bronze',
      earnedDate: json['earned_date'] != null 
          ? DateTime.parse(json['earned_date'])
          : null,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'requirement_type': requirementType,
      'requirement_value': requirementValue,
      'badge_level': badgeLevel,
      'earned_date': earnedDate?.toIso8601String(),
    };
  }

  /// Check if achievement is earned
  bool get isEarned => earnedDate != null;

  /// Get badge level color
  String get levelColor {
    switch (badgeLevel) {
      case 'bronze':
        return '#CD7F32';
      case 'silver':
        return '#C0C0C0';
      case 'gold':
        return '#FFD700';
      case 'platinum':
        return '#E5E4E2';
      default:
        return '#999999';
    }
  }
}
