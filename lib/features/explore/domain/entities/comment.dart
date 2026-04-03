class Comment {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String content;
  final int likeCount;
  final DateTime createdAt;
  final List<Comment> replies;

  const Comment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.content,
    this.likeCount = 0,
    required this.createdAt,
    this.replies = const [],
  });
}
