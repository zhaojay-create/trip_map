import '../../domain/entities/guide.dart';
import '../../domain/entities/comment.dart';

sealed class GuideDetailState {}

final class GuideDetailInitial extends GuideDetailState {}

final class GuideDetailLoading extends GuideDetailState {}

final class GuideDetailLoaded extends GuideDetailState {
  final Guide guide;
  final List<Comment> comments;

  GuideDetailLoaded({required this.guide, required this.comments});
}

final class GuideDetailNotFound extends GuideDetailState {}

final class GuideDetailError extends GuideDetailState {
  final String message;
  GuideDetailError(this.message);
}
