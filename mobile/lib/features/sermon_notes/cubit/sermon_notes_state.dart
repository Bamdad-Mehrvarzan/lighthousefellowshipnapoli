import 'package:equatable/equatable.dart';

import '../../../data/models/sermon_note_model.dart';

enum SermonNotesStatus { initial, loading, loaded, failure }

final class SermonNotesState extends Equatable {
  const SermonNotesState({
    this.status = SermonNotesStatus.initial,
    this.notes = const [],
    this.searchQuery = '',
    this.selectedNoteUuid,
    this.isFromCache = false,
    this.errorMessage,
    this.loadedLanguageCode,
  });

  final SermonNotesStatus status;
  final List<SermonNoteModel> notes;
  final String searchQuery;
  final String? selectedNoteUuid;
  final bool isFromCache;
  final String? errorMessage;
  final String? loadedLanguageCode;

  SermonNotesState copyWith({
    SermonNotesStatus? status,
    List<SermonNoteModel>? notes,
    String? searchQuery,
    String? selectedNoteUuid,
    bool? isFromCache,
    String? errorMessage,
    String? loadedLanguageCode,
  }) {
    return SermonNotesState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedNoteUuid: selectedNoteUuid ?? this.selectedNoteUuid,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: errorMessage,
      loadedLanguageCode: loadedLanguageCode ?? this.loadedLanguageCode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        notes,
        searchQuery,
        selectedNoteUuid,
        isFromCache,
        errorMessage,
        loadedLanguageCode,
      ];
}