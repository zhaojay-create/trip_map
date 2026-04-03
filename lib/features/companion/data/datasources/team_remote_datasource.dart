import '../../domain/entities/team.dart';

class TeamRemoteDataSource {
  Future<List<Team>> fetchTeams({String? destination, String? style}) async {
    await Future.delayed(const Duration(milliseconds: 500));
    var result = List<Team>.from(_mockTeams);
    if (destination != null && destination.isNotEmpty) {
      result = result.where((t) => t.destination.contains(destination)).toList();
    }
    if (style != null && style.isNotEmpty) {
      result = result.where((t) => t.styleTags.contains(style)).toList();
    }
    return result;
  }

  Future<Team?> fetchTeamById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _mockTeams.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> applyToJoin(String teamId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  // ── Mock Data ──────────────────────────────────────────────────────

  static final List<Team> _mockTeams = [
    Team(
      id: 't001', creatorId: 'u020', creatorName: '阳光少年',
      creatorAvatar: 'https://picsum.photos/seed/tc1/100/100',
      destination: '大理',
      startDate: DateTime.now().add(const Duration(days: 14)), days: 5,
      maxMembers: 4, currentMembers: 2, budgetRange: '2000-3000',
      styleTags: ['深度游', '摄影团'],
      description: '计划环洱海骑行，看苍山日落，寻找大理的慢生活。希望找到志同道合的小伙伴一起！',
      genderPreference: '不限', status: TeamStatus.recruiting,
      members: [
        TeamMember(userId: 'u020', nickname: '阳光少年', avatar: 'https://picsum.photos/seed/tc1/100/100', isCreator: true, joinedAt: DateTime.now().subtract(const Duration(days: 3))),
        TeamMember(userId: 'u021', nickname: '云端漫步', avatar: 'https://picsum.photos/seed/tc2/100/100', joinedAt: DateTime.now().subtract(const Duration(days: 1))),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    Team(
      id: 't002', creatorId: 'u022', creatorName: '美食猎人',
      creatorAvatar: 'https://picsum.photos/seed/tc3/100/100',
      destination: '成都',
      startDate: DateTime.now().add(const Duration(days: 7)), days: 3,
      maxMembers: 3, currentMembers: 1, budgetRange: '1500-2500',
      styleTags: ['美食之旅', '打卡型'],
      description: '一起去成都吃火锅！计划打卡各大网红美食店，顺便逛逛宽窄巷子和熊猫基地。',
      genderPreference: '不限', status: TeamStatus.recruiting,
      members: [
        TeamMember(userId: 'u022', nickname: '美食猎人', avatar: 'https://picsum.photos/seed/tc3/100/100', isCreator: true, joinedAt: DateTime.now().subtract(const Duration(days: 5))),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Team(
      id: 't003', creatorId: 'u023', creatorName: '拍照达人',
      creatorAvatar: 'https://picsum.photos/seed/tc4/100/100',
      destination: '三亚',
      startDate: DateTime.now().add(const Duration(days: 21)), days: 4,
      maxMembers: 5, currentMembers: 3, budgetRange: '3000-5000',
      styleTags: ['摄影团', '海岛控'],
      description: '三亚海岛摄影之旅，带上相机记录最美的碧海蓝天！需要有一定摄影基础的小伙伴。',
      genderPreference: '不限', status: TeamStatus.recruiting,
      members: [
        TeamMember(userId: 'u023', nickname: '拍照达人', avatar: 'https://picsum.photos/seed/tc4/100/100', isCreator: true, joinedAt: DateTime.now().subtract(const Duration(days: 7))),
        TeamMember(userId: 'u024', nickname: '镜头记录', avatar: 'https://picsum.photos/seed/tc5/100/100', joinedAt: DateTime.now().subtract(const Duration(days: 5))),
        TeamMember(userId: 'u025', nickname: '光影旅人', avatar: 'https://picsum.photos/seed/tc6/100/100', joinedAt: DateTime.now().subtract(const Duration(days: 2))),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
    ),
    Team(
      id: 't004', creatorId: 'u026', creatorName: '穷游背包客',
      creatorAvatar: 'https://picsum.photos/seed/tc7/100/100',
      destination: '西安',
      startDate: DateTime.now().add(const Duration(days: 10)), days: 3,
      maxMembers: 4, currentMembers: 4, budgetRange: '1000-2000',
      styleTags: ['穷游', '深度游'],
      description: '西安历史文化之旅，兵马俑、华清池、回民街，用最少的钱玩最多的地方！',
      status: TeamStatus.full,
      members: [
        TeamMember(userId: 'u026', nickname: '穷游背包客', avatar: 'https://picsum.photos/seed/tc7/100/100', isCreator: true, joinedAt: DateTime.now().subtract(const Duration(days: 10))),
        TeamMember(userId: 'u027', nickname: '省钱达人', avatar: 'https://picsum.photos/seed/tc8/100/100', joinedAt: DateTime.now().subtract(const Duration(days: 8))),
        TeamMember(userId: 'u028', nickname: '历史迷', avatar: 'https://picsum.photos/seed/tc9/100/100', joinedAt: DateTime.now().subtract(const Duration(days: 6))),
        TeamMember(userId: 'u029', nickname: '小小探险家', avatar: 'https://picsum.photos/seed/tc10/100/100', joinedAt: DateTime.now().subtract(const Duration(days: 3))),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
  ];
}
