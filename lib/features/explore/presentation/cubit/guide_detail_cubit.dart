import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_guide_detail.dart';
import '../../domain/usecases/get_comments.dart';
import 'guide_detail_state.dart';

class GuideDetailCubit extends Cubit<GuideDetailState> {
  final GetGuideDetail _getGuideDetail;
  final GetComments _getComments;

  GuideDetailCubit({
    required GetGuideDetail getGuideDetail,
    required GetComments getComments,
  })  : _getGuideDetail = getGuideDetail,
        _getComments = getComments,
        super(GuideDetailInitial());

  Future<void> load(String guideId) async {
    emit(GuideDetailLoading());
    try {
      final guide = await _getGuideDetail(guideId);
      if (guide == null) {
        emit(GuideDetailNotFound());
        return;
      }
      final comments = await _getComments(guideId);
      emit(GuideDetailLoaded(guide: guide, comments: comments));
    } catch (e) {
      emit(GuideDetailError(e.toString()));
    }
  }
}
