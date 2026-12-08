import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../data/models/devotional_model.dart';
import '../../../data/repositories/church_repository.dart';
import 'grow_state.dart';

final class GrowCubit extends Cubit<GrowState> {
  GrowCubit({required this._repository}) : super(const GrowState());

  final ChurchRepository _repository;

  Future<void> load(String languageCode, {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        state.status == GrowStatus.loaded &&
        state.loadedLanguageCode == languageCode) {
      return;
    }

    if (state.todayDevotional == null && state.sermons.isEmpty) {
      emit(state.copyWith(status: GrowStatus.loading));
    }

    try {
      DevotionalModel? devotional;
      var anyFromCache = false;

      try {
        final devRes = await _repository.fetchTodayDevotional(languageCode);
        devotional = devRes.data;
        anyFromCache = anyFromCache || devRes.isFromCache;
      } on ApiError catch (e) {
        if (e.statusCode != 404) rethrow;
      }

      final sermonsRes = await _repository.fetchSermons(
        languageCode: languageCode,
        pageSize: 8,
      );
      anyFromCache = anyFromCache || sermonsRes.isFromCache;

      emit(
        GrowState(
          status: GrowStatus.loaded,
          todayDevotional: devotional,
          sermons: sermonsRes.data.results,
          isFromCache: anyFromCache,
          loadedLanguageCode: languageCode,
        ),
      );
    } on ApiError catch (e) {
      emit(
        state.copyWith(
          status: GrowStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: GrowStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}