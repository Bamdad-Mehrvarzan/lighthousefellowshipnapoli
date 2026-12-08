import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../data/repositories/church_repository.dart';
import 'home_state.dart';

final class HomeCubit extends Cubit<HomeState> {
  HomeCubit({required this._repository}) : super(const HomeState());

  final ChurchRepository _repository;

  Future<void> load(String languageCode, {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        state.status == HomeStatus.loaded &&
        state.loadedLanguageCode == languageCode) {
      return;
    }

    if (state.payload == null || state.loadedLanguageCode != languageCode) {
      emit(state.copyWith(status: HomeStatus.loading));
    }

    try {
      final result = await _repository.fetchHome(languageCode);
      emit(
        HomeState(
          status: HomeStatus.loaded,
          payload: result.data,
          isFromCache: result.isFromCache,
          loadedLanguageCode: languageCode,
        ),
      );
    } on ApiError catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}