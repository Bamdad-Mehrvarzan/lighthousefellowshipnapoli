import 'package:equatable/equatable.dart';

import '../../../data/models/event_model.dart';

enum EventsStatus { initial, loading, loaded, failure }

final class EventsState extends Equatable {
  const EventsState({
    this.status = EventsStatus.initial,
    this.events = const [],
    this.selectedCategory,
    this.scope = EventScope.upcoming,
    this.selectedEventUuid,
    this.page = 1,
    this.hasNext = false,
    this.isLoadingMore = false,
    this.isFromCache = false,
    this.errorMessage,
    this.loadedLanguageCode,
  });

  final EventsStatus status;
  final List<EventModel> events;
  final EventCategory? selectedCategory;
  final EventScope scope;
  final String? selectedEventUuid;
  final int page;
  final bool hasNext;
  final bool isLoadingMore;
  final bool isFromCache;
  final String? errorMessage;
  final String? loadedLanguageCode;

  EventsState copyWith({
    EventsStatus? status,
    List<EventModel>? events,
    EventCategory? selectedCategory,
    bool clearCategory = false,
    EventScope? scope,
    String? selectedEventUuid,
    bool clearSelectedEvent = false,
    int? page,
    bool? hasNext,
    bool? isLoadingMore,
    bool? isFromCache,
    String? errorMessage,
    String? loadedLanguageCode,
  }) {
    return EventsState(
      status: status ?? this.status,
      events: events ?? this.events,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      scope: scope ?? this.scope,
      selectedEventUuid: clearSelectedEvent
          ? null
          : (selectedEventUuid ?? this.selectedEventUuid),
      page: page ?? this.page,
      hasNext: hasNext ?? this.hasNext,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: errorMessage,
      loadedLanguageCode: loadedLanguageCode ?? this.loadedLanguageCode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        events,
        selectedCategory,
        scope,
        selectedEventUuid,
        page,
        hasNext,
        isLoadingMore,
        isFromCache,
        errorMessage,
        loadedLanguageCode,
      ];
}