class StudentProgress {
  final String studentId;
  final String studentName;
  final DateTime lastActivity;
  final int totalPoints;
  final int currentLevel;
  final Map<String, CategoryProgress> categoryProgress;
  final List<String> unlockedAchievements;
  final int totalPlayTime; // in minutes
  final double overallProgress; // 0.0 to 1.0

  StudentProgress({
    required this.studentId,
    required this.studentName,
    required this.lastActivity,
    required this.totalPoints,
    required this.currentLevel,
    required this.categoryProgress,
    required this.unlockedAchievements,
    required this.totalPlayTime,
    required this.overallProgress,
  });

  factory StudentProgress.fromJson(Map<String, dynamic> json) {
    return StudentProgress(
      studentId: json['studentId'] ?? '',
      studentName: json['studentName'] ?? '',
      lastActivity: DateTime.parse(json['lastActivity'] ?? DateTime.now().toIso8601String()),
      totalPoints: json['totalPoints'] ?? 0,
      currentLevel: json['currentLevel'] ?? 1,
      categoryProgress: (json['categoryProgress'] as Map<String, dynamic>? ?? {})
          .map((key, value) => MapEntry(key, CategoryProgress.fromJson(value))),
      unlockedAchievements: List<String>.from(json['unlockedAchievements'] ?? []),
      totalPlayTime: json['totalPlayTime'] ?? 0,
      overallProgress: (json['overallProgress'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'lastActivity': lastActivity.toIso8601String(),
      'totalPoints': totalPoints,
      'currentLevel': currentLevel,
      'categoryProgress': categoryProgress.map((key, value) => MapEntry(key, value.toJson())),
      'unlockedAchievements': unlockedAchievements,
      'totalPlayTime': totalPlayTime,
      'overallProgress': overallProgress,
    };
  }
}

class CategoryProgress {
  final String categoryName;
  final int completedLessons;
  final int totalLessons;
  final double accuracy; // 0.0 to 1.0
  final DateTime lastAccessed;
  final int timeSpent; // in minutes
  final List<String> completedTopics;

  CategoryProgress({
    required this.categoryName,
    required this.completedLessons,
    required this.totalLessons,
    required this.accuracy,
    required this.lastAccessed,
    required this.timeSpent,
    required this.completedTopics,
  });

  double get progressPercentage => totalLessons > 0 ? completedLessons / totalLessons : 0.0;

  factory CategoryProgress.fromJson(Map<String, dynamic> json) {
    return CategoryProgress(
      categoryName: json['categoryName'] ?? '',
      completedLessons: json['completedLessons'] ?? 0,
      totalLessons: json['totalLessons'] ?? 0,
      accuracy: (json['accuracy'] ?? 0.0).toDouble(),
      lastAccessed: DateTime.parse(json['lastAccessed'] ?? DateTime.now().toIso8601String()),
      timeSpent: json['timeSpent'] ?? 0,
      completedTopics: List<String>.from(json['completedTopics'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'categoryName': categoryName,
      'completedLessons': completedLessons,
      'totalLessons': totalLessons,
      'accuracy': accuracy,
      'lastAccessed': lastAccessed.toIso8601String(),
      'timeSpent': timeSpent,
      'completedTopics': completedTopics,
    };
  }
}

class ClassroomStats {
  final int totalStudents;
  final double averageProgress;
  final int totalAchievements;
  final String mostPopularCategory;
  final double classAccuracy;
  final int totalClassTime; // in minutes

  ClassroomStats({
    required this.totalStudents,
    required this.averageProgress,
    required this.totalAchievements,
    required this.mostPopularCategory,
    required this.classAccuracy,
    required this.totalClassTime,
  });
}
