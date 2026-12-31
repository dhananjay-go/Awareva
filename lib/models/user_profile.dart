class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    this.points = 0,
    this.streakDays = 0,
    this.completedTopicIds = const [],
    this.quizScores = const {},
    this.lastActiveDate,
  });

  final String id;
  final String displayName;
  final int points;
  final int streakDays;
  final List<String> completedTopicIds;
  final Map<String, int> quizScores;
  final DateTime? lastActiveDate;

  UserProfile copyWith({
    String? id,
    String? displayName,
    int? points,
    int? streakDays,
    List<String>? completedTopicIds,
    Map<String, int>? quizScores,
    DateTime? lastActiveDate,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      points: points ?? this.points,
      streakDays: streakDays ?? this.streakDays,
      completedTopicIds: completedTopicIds ?? this.completedTopicIds,
      quizScores: quizScores ?? this.quizScores,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final rawScores = json['quizScores'] as Map<String, dynamic>? ?? {};
    return UserProfile(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      points: json['points'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 0,
      completedTopicIds: List<String>.from(
        json['completedTopicIds'] as List<dynamic>? ?? const [],
      ),
      quizScores: rawScores.map((key, value) => MapEntry(key, value as int)),
      lastActiveDate: json['lastActiveDate'] != null
          ? DateTime.tryParse(json['lastActiveDate'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'points': points,
      'streakDays': streakDays,
      'completedTopicIds': completedTopicIds,
      'quizScores': quizScores,
      'lastActiveDate': lastActiveDate?.toIso8601String(),
    };
  }
}
