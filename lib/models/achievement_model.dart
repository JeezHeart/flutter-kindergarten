class Achievement {
  final String id;
  final String title;
  final String description;
  final String emoji;
  final String category;
  final int requiredCount;
  final int currentProgress;
  final bool isUnlocked;
  final DateTime? unlockedDate;
  final int points;
  final String difficulty; // 'easy', 'medium', 'hard'

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.category,
    required this.requiredCount,
    this.currentProgress = 0,
    this.isUnlocked = false,
    this.unlockedDate,
    this.points = 10,
    this.difficulty = 'easy',
  });

  double get progressPercentage => 
    requiredCount > 0 ? (currentProgress / requiredCount).clamp(0.0, 1.0) : 0.0;

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? emoji,
    String? category,
    int? requiredCount,
    int? currentProgress,
    bool? isUnlocked,
    DateTime? unlockedDate,
    int? points,
    String? difficulty,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      emoji: emoji ?? this.emoji,
      category: category ?? this.category,
      requiredCount: requiredCount ?? this.requiredCount,
      currentProgress: currentProgress ?? this.currentProgress,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedDate: unlockedDate ?? this.unlockedDate,
      points: points ?? this.points,
      difficulty: difficulty ?? this.difficulty,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'emoji': emoji,
      'category': category,
      'requiredCount': requiredCount,
      'currentProgress': currentProgress,
      'isUnlocked': isUnlocked,
      'unlockedDate': unlockedDate?.toIso8601String(),
      'points': points,
      'difficulty': difficulty,
    };
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      emoji: json['emoji'],
      category: json['category'],
      requiredCount: json['requiredCount'],
      currentProgress: json['currentProgress'] ?? 0,
      isUnlocked: json['isUnlocked'] ?? false,
      unlockedDate: json['unlockedDate'] != null 
        ? DateTime.parse(json['unlockedDate']) 
        : null,
      points: json['points'] ?? 10,
      difficulty: json['difficulty'] ?? 'easy',
    );
  }
}

class AchievementCategory {
  final String id;
  final String name;
  final String emoji;
  final String color;
  final List<Achievement> achievements;

  AchievementCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.achievements,
  });

  int get totalAchievements => achievements.length;
  int get unlockedCount => achievements.where((a) => a.isUnlocked).length;
  double get completionPercentage => 
    totalAchievements > 0 ? (unlockedCount / totalAchievements) : 0.0;
}
