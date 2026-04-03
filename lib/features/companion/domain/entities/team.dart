class Team {
  final String id;
  final String creatorId;
  final String creatorName;
  final String creatorAvatar;
  final String destination;
  final DateTime startDate;
  final int days;
  final int maxMembers;
  final int currentMembers;
  final String? budgetRange;
  final List<String> styleTags;
  final String description;
  final String? genderPreference;
  final TeamStatus status;
  final List<TeamMember> members;
  final String? relatedGuideId;
  final DateTime createdAt;

  const Team({
    required this.id,
    required this.creatorId,
    required this.creatorName,
    required this.creatorAvatar,
    required this.destination,
    required this.startDate,
    required this.days,
    required this.maxMembers,
    this.currentMembers = 1,
    this.budgetRange,
    this.styleTags = const [],
    required this.description,
    this.genderPreference,
    this.status = TeamStatus.recruiting,
    this.members = const [],
    this.relatedGuideId,
    required this.createdAt,
  });
}

enum TeamStatus { recruiting, full, traveling, finished }

class TeamMember {
  final String userId;
  final String nickname;
  final String avatar;
  final bool isCreator;
  final DateTime joinedAt;

  const TeamMember({
    required this.userId,
    required this.nickname,
    required this.avatar,
    this.isCreator = false,
    required this.joinedAt,
  });
}
