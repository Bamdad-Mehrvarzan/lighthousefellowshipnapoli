import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../data/repositories/church_repository.dart';
import 'church_info_state.dart';

final class ChurchInfoCubit extends Cubit<ChurchInfoState> {
  ChurchInfoCubit({required this._repository})
      : super(const ChurchInfoState());

  final ChurchRepository _repository;

  Future<void> load(String languageCode, {bool forceRefresh = false}) async {
    if (!forceRefresh &&
        state.status == ChurchInfoStatus.loaded &&
        state.loadedLanguageCode == languageCode) {
      return;
    }

    if (state.bundle == null || state.loadedLanguageCode != languageCode) {
      emit(state.copyWith(status: ChurchInfoStatus.loading));
    }

    try {
      final result = await _repository.fetchChurchInfo(languageCode);
      emit(
        ChurchInfoState(
          status: ChurchInfoStatus.loaded,
          bundle: result.data,
          isFromCache: result.isFromCache,
          loadedLanguageCode: languageCode,
        ),
      );
    } on ApiError catch (e) {
      emit(
        state.copyWith(
          status: ChurchInfoStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ChurchInfoStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}