import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../data/models/event_model.dart';
import '../../../data/repositories/church_repository.dart';
import 'events_state.dart';

final class EventsCubit extends Cubit<EventsState> {
  EventsCubit({required this._repository}) : super(const EventsState());

  final ChurchRepository _repository;

  Future<void> load({
    required String languageCode,
    EventCategory? category,
    bool updateCategory = false,
    EventScope? scope,
    bool forceRefresh = false,
  }) async {
    final nextCategory = updateCategory ? category : state.selectedCategory;
    final nextScope = scope ?? state.scope;

    if (!forceRefresh &&
        !updateCategory &&
        scope == null &&
        state.status == EventsStatus.loaded &&
        state.loadedLanguageCode == languageCode) {
      return;
    }

    emit(
      state.copyWith(
        status: EventsStatus.loading,
        selectedCategory: nextCategory,
        clearCategory: nextCategory == null,
        scope: nextScope,
      ),
    );

    try {
      final result = await _repository.fetchEvents(
        languageCode: languageCode,
        category: nextCategory,
        scope: nextScope,
        page: 1,
      );
      final items = result.data.results;
      emit(
        EventsState(
          status: EventsStatus.loaded,
          events: items,
          selectedCategory: nextCategory,
          scope: nextScope,
          selectedEventUuid: items.isNotEmpty ? items.first.uuid : null,
          page: result.data.page,
          hasNext: result.data.hasNext,
          isFromCache: result.isFromCache,
          loadedLanguageCode: languageCode,
        ),
      );
    } on ApiError catch (e) {
      emit(
        state.copyWith(
          status: EventsStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: EventsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> loadMore(String languageCode) async {
    if (!state.hasNext || state.isLoadingMore) return;
    emit(state.copyWith(isLoadingMore: true));

    try {
      final result = await _repository.fetchEvents(
        languageCode: languageCode,
        category: state.selectedCategory,
        scope: state.scope,
        page: state.page + 1,
      );
      emit(
        state.copyWith(
          events: [...state.events, ...result.data.results],
          page: result.data.page,
          hasNext: result.data.hasNext,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  void selectEvent(String uuid) {
    if (state.selectedEventUuid == uuid) return;
    emit(state.copyWith(selectedEventUuid: uuid));
  }
}