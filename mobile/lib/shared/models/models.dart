class MentorStatus {
  const MentorStatus({required this.active, this.type, this.endsAt});

  final bool active;
  final String? type;
  final DateTime? endsAt;

  factory MentorStatus.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MentorStatus(active: false);
    return MentorStatus(
      active: json['active'] == true,
      type: json['type'] as String?,
      endsAt: json['endsAt'] == null ? null : DateTime.tryParse(json['endsAt'].toString()),
    );
  }

  Map<String, dynamic> toJson() => {
        'active': active,
        'type': type,
        'endsAt': endsAt?.toIso8601String(),
      };
}

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.birthDate,
    required this.xp,
    required this.level,
    required this.xpIntoLevel,
    required this.xpForNextLevel,
    required this.completedMissionsCount,
    required this.createdMissionsCount,
    required this.onboardingCompleted,
    required this.mentor,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String username;
  final String email;
  final String birthDate;
  final String? avatarUrl;
  final int xp;
  final int level;
  final int xpIntoLevel;
  final int xpForNextLevel;
  final int completedMissionsCount;
  final int createdMissionsCount;
  final bool onboardingCompleted;
  final MentorStatus mentor;

  String get firstName => name.split(' ').first;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      birthDate: json['birthDate'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      xp: (json['xp'] as num).toInt(),
      level: (json['level'] as num).toInt(),
      xpIntoLevel: (json['xpIntoLevel'] as num).toInt(),
      xpForNextLevel: (json['xpForNextLevel'] as num).toInt(),
      completedMissionsCount: (json['completedMissionsCount'] as num).toInt(),
      createdMissionsCount: (json['createdMissionsCount'] as num).toInt(),
      onboardingCompleted: json['onboardingCompleted'] == true,
      mentor: MentorStatus.fromJson(json['mentor'] as Map<String, dynamic>?),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'email': email,
        'birthDate': birthDate,
        'avatarUrl': avatarUrl,
        'xp': xp,
        'level': level,
        'xpIntoLevel': xpIntoLevel,
        'xpForNextLevel': xpForNextLevel,
        'completedMissionsCount': completedMissionsCount,
        'createdMissionsCount': createdMissionsCount,
        'onboardingCompleted': onboardingCompleted,
        'mentor': mentor.toJson(),
      };
}

class CategoryModel {
  const CategoryModel({required this.slug, required this.name, required this.description, required this.icon});

  final String slug;
  final String name;
  final String description;
  final String icon;

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        slug: json['slug'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        icon: json['icon'] as String? ?? 'shuffle',
      );
}

class MissionModel {
  const MissionModel({
    required this.id,
    required this.code,
    required this.label,
    required this.title,
    required this.description,
    required this.categorySlug,
    required this.categoryName,
    required this.categoryIcon,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.xpReward,
    required this.proofType,
    required this.requiresPhoto,
    required this.requiresGps,
    required this.source,
    required this.isMentorChallenge,
    this.assignmentId,
    this.latitude,
    this.longitude,
    this.radiusMeters,
    this.locationLabel,
    this.rules,
    this.assignmentStatus,
    this.reviewStatus,
    this.expiresAt,
    this.completionsCount = 0,
    this.averageRating,
    this.ratingCount = 0,
  });

  final String id;
  final String? assignmentId;
  final String code;
  final String label;
  final String title;
  final String description;
  final String categorySlug;
  final String categoryName;
  final String categoryIcon;
  final String difficulty;
  final int estimatedMinutes;
  final int xpReward;
  final String proofType;
  final bool requiresPhoto;
  final bool requiresGps;
  final double? latitude;
  final double? longitude;
  final int? radiusMeters;
  final String? locationLabel;
  final String source;
  final bool isMentorChallenge;
  final String? rules;
  final String? assignmentStatus;
  final String? reviewStatus;
  final DateTime? expiresAt;
  final int completionsCount;
  final double? averageRating;
  final int ratingCount;

  bool get hasTarget => latitude != null && longitude != null;

  factory MissionModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>? ?? {};
    final location = json['location'] as Map<String, dynamic>?;
    return MissionModel(
      id: json['id'] as String,
      assignmentId: json['assignmentId'] as String?,
      code: json['code'] as String,
      label: json['label'] as String? ?? 'MISSÃO #${json['code']}',
      title: json['title'] as String,
      description: json['description'] as String,
      categorySlug: category['slug'] as String? ?? '',
      categoryName: category['name'] as String? ?? '',
      categoryIcon: category['icon'] as String? ?? 'shuffle',
      difficulty: json['difficulty'] as String,
      estimatedMinutes: (json['estimatedMinutes'] as num).toInt(),
      xpReward: (json['xpReward'] as num).toInt(),
      proofType: json['proofType'] as String,
      requiresPhoto: json['requiresPhoto'] == true,
      requiresGps: json['requiresGps'] == true,
      latitude: (location?['latitude'] as num?)?.toDouble(),
      longitude: (location?['longitude'] as num?)?.toDouble(),
      radiusMeters: (location?['radiusMeters'] as num?)?.toInt(),
      locationLabel: location?['label'] as String?,
      source: json['source'] as String? ?? 'SYSTEM',
      isMentorChallenge: json['isMentorChallenge'] == true,
      rules: json['rules'] as String?,
      assignmentStatus: json['assignmentStatus'] as String?,
      reviewStatus: json['reviewStatus'] as String?,
      expiresAt: json['expiresAt'] == null ? null : DateTime.tryParse(json['expiresAt'].toString()),
      completionsCount: (json['completionsCount'] as num?)?.toInt() ?? 0,
      averageRating: (json['averageRating'] as num?)?.toDouble(),
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'assignmentId': assignmentId,
        'code': code,
        'label': label,
        'title': title,
        'description': description,
        'category': {'slug': categorySlug, 'name': categoryName, 'icon': categoryIcon},
        'difficulty': difficulty,
        'estimatedMinutes': estimatedMinutes,
        'xpReward': xpReward,
        'proofType': proofType,
        'requiresPhoto': requiresPhoto,
        'requiresGps': requiresGps,
        'location': latitude == null && locationLabel == null
            ? null
            : {
                'latitude': latitude,
                'longitude': longitude,
                'radiusMeters': radiusMeters,
                'label': locationLabel,
              },
        'source': source,
        'isMentorChallenge': isMentorChallenge,
        'rules': rules,
        'assignmentStatus': assignmentStatus,
        'expiresAt': expiresAt?.toIso8601String(),
      };
}

class AchievementModel {
  const AchievementModel({
    required this.slug,
    required this.name,
    required this.description,
    required this.icon,
    required this.unlocked,
    this.xpBonus = 0,
    this.unlockedAt,
    this.exclusive = false,
    this.legends = const [],
  });

  final String slug;
  final String name;
  final String description;
  final String icon;
  final bool unlocked;
  final int xpBonus;
  final DateTime? unlockedAt;
  final bool exclusive;
  final List<String> legends;

  factory AchievementModel.fromJson(Map<String, dynamic> json) => AchievementModel(
        slug: json['slug'] as String,
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        icon: json['icon'] as String? ?? 'medal',
        unlocked: json['unlocked'] == true,
        xpBonus: (json['xpBonus'] as num?)?.toInt() ?? 0,
        unlockedAt: json['unlockedAt'] == null ? null : DateTime.tryParse(json['unlockedAt'].toString()),
        exclusive: json['exclusive'] == true,
        legends: ((json['legends'] as List?) ?? const [])
            .map((item) => (item as Map<String, dynamic>)['name'] as String? ?? '')
            .where((name) => name.isNotEmpty)
            .toList(),
      );
}

class HistoryItem {
  const HistoryItem({
    required this.id,
    required this.label,
    required this.missionTitle,
    required this.categoryName,
    required this.difficulty,
    required this.xpAwarded,
    required this.source,
    required this.completedAt,
  });

  final String id;
  final String label;
  final String missionTitle;
  final String categoryName;
  final String difficulty;
  final int xpAwarded;
  final String source;
  final DateTime completedAt;

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
        id: json['id'] as String,
        label: json['label'] as String,
        missionTitle: json['missionTitle'] as String,
        categoryName: json['categoryName'] as String,
        difficulty: json['difficulty'] as String,
        xpAwarded: (json['xpAwarded'] as num).toInt(),
        source: json['source'] as String? ?? 'SYSTEM',
        completedAt: DateTime.parse(json['completedAt'].toString()),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'missionTitle': missionTitle,
        'categoryName': categoryName,
        'difficulty': difficulty,
        'xpAwarded': xpAwarded,
        'source': source,
        'completedAt': completedAt.toIso8601String(),
      };
}

class PriceModel {
  const PriceModel({required this.amountCents, required this.label});
  final int amountCents;
  final String label;

  factory PriceModel.fromJson(Map<String, dynamic> json) => PriceModel(
        amountCents: (json['amountCents'] as num).toInt(),
        label: json['label'] as String,
      );
}

class AppConfigModel {
  const AppConfigModel({
    required this.skipPrice,
    required this.mentorPremiumPrice,
    required this.mentorLotteryPercent,
    required this.userMissionCreationEnabled,
    required this.videoProofEnabled,
    required this.paymentProvider,
    required this.xp,
  });

  final PriceModel skipPrice;
  final PriceModel mentorPremiumPrice;
  final int mentorLotteryPercent;
  final bool userMissionCreationEnabled;
  final bool videoProofEnabled;
  final String paymentProvider;
  final Map<String, int> xp;

  factory AppConfigModel.fromJson(Map<String, dynamic> json) => AppConfigModel(
        skipPrice: PriceModel.fromJson(json['skipPrice'] as Map<String, dynamic>),
        mentorPremiumPrice: PriceModel.fromJson(json['mentorPremiumPrice'] as Map<String, dynamic>),
        mentorLotteryPercent: (json['mentorLotteryPercent'] as num).toInt(),
        userMissionCreationEnabled: json['userMissionCreationEnabled'] == true,
        videoProofEnabled: json['videoProofEnabled'] == true,
        paymentProvider: json['paymentProvider'] as String? ?? 'mock',
        xp: (json['xp'] as Map<String, dynamic>).map((key, value) => MapEntry(key, (value as num).toInt())),
      );
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.readAt,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get unread => readAt == null;

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        type: json['type'] as String,
        createdAt: DateTime.parse(json['createdAt'].toString()),
        readAt: json['readAt'] == null ? null : DateTime.tryParse(json['readAt'].toString()),
      );
}

class PublicUser {
  const PublicUser({
    required this.id,
    required this.name,
    required this.username,
    required this.level,
    required this.xp,
    required this.completedMissionsCount,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String username;
  final String? avatarUrl;
  final int level;
  final int xp;
  final int completedMissionsCount;

  String get firstName => name.split(' ').first;

  factory PublicUser.fromJson(Map<String, dynamic> json) => PublicUser(
        id: json['id'] as String,
        name: json['name'] as String,
        username: json['username'] as String,
        avatarUrl: json['avatarUrl'] as String?,
        level: (json['level'] as num).toInt(),
        xp: (json['xp'] as num).toInt(),
        completedMissionsCount: (json['completedMissionsCount'] as num).toInt(),
      );
}

class CompletionResult {
  const CompletionResult({
    required this.xpAwarded,
    required this.user,
    required this.unlocked,
    required this.title,
    this.completionId,
    this.pendingReview = false,
  });

  final int xpAwarded;
  final UserModel user;
  final List<AchievementModel> unlocked;
  final String title;
  final String? completionId;
  final bool pendingReview;

  factory CompletionResult.fromJson(Map<String, dynamic> json) {
    final completion = json['completion'] as Map<String, dynamic>? ?? {};
    return CompletionResult(
      xpAwarded: (json['xpAwarded'] as num).toInt(),
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      unlocked: ((json['unlockedAchievements'] as List?) ?? [])
          .map((item) => AchievementModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      title: completion['missionTitle'] as String? ?? 'Missão',
      completionId: completion['id'] as String?,
      pendingReview: json['pendingReview'] == true,
    );
  }
}

class PaymentModel {
  const PaymentModel({required this.id, required this.status, required this.label, required this.provider});

  final String id;
  final String status;
  final String label;
  final String provider;

  factory PaymentModel.fromJson(Map<String, dynamic> json) => PaymentModel(
        id: json['id'] as String,
        status: json['status'] as String,
        label: json['label'] as String,
        provider: json['provider'] as String? ?? 'MOCK',
      );
}
