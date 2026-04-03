import '../../domain/entities/user.dart';

class AuthRemoteDataSource {
  Future<User?> fetchCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const User(
      id: 'u001',
      nickname: '旅行家小明',
      avatar: 'https://picsum.photos/seed/user1/200/200',
      phone: '138****8888',
      bio: '世界那么大，我想去看看 🌍',
      city: '上海',
      level: 5,
      citiesVisited: 12,
      guidesCount: 3,
      followersCount: 1280,
      followingCount: 56,
      walletBalance: 356.50,
      travelTags: ['海岛控', '美食党', '摄影爱好者'],
      isVerified: true,
    );
  }

  Future<User?> login(String phone, String code) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (code == '1234') {
      return fetchCurrentUser();
    }
    return null;
  }

  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
