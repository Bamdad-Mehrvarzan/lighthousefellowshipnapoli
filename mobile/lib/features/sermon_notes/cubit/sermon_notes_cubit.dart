import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../data/repositories/church_repository.dart';
import 'sermon_notes_state.dart';

final class SermonNotesCubit extends Cubit<SermonNotesState> {
  SermonNotesCubit({required this._repository})
      : super(const SermonNotesState());

  final ChurchRepository _repository;

  Future<void> load({
    required String languageCode,
    String? search,
    bool forceRefresh = false,
  }) async {
    final query = search ?? state.searchQuery;

    if (!forceRefresh &&
        search == null &&
        state.status == SermonNotesStatus.loaded &&
        state.loadedLanguageCode == languageCode) {
      return;
    }

    emit(
      state.copyWith(
        status: SermonNotesStatus.loading,
        searchQuery: query,
      ),
    );

    try {
      final result = await _repository.fetchSermonNotes(
        languageCode: languageCode,
        search: query,
      );
      final items = result.data.results;
      final preservedUuid = items.any((n) => n.uuid == state.selectedNoteUuid)
          ? state.selectedNoteUuid
          : (items.isNotEmpty ? items.first.uuid : null);

      emit(
        SermonNotesState(
          status: SermonNotesStatus.loaded,
          notes: items,
          searchQuery: query,
          selectedNoteUuid: preservedUuid,
          isFromCache: result.isFromCache,
          loadedLanguageCode: languageCode,
        ),
      );
    } on ApiError catch (e) {
      emit(
        state.copyWith(
          status: SermonNotesStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: SermonNotesStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  void selectNote(String uuid) {
    if (state.selectedNoteUuid == uuid) return;
    emit(state.copyWith(selectedNoteUuid: uuid));
  }
}