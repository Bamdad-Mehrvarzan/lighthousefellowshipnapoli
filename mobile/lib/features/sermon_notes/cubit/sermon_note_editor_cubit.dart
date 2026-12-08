import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../data/models/sermon_note_model.dart';
import '../../../data/repositories/church_repository.dart';

enum NoteEditorStatus { initial, loading, ready, failure }

final class SermonNoteEditorState extends Equatable {
  const SermonNoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.template,
    this.filledBlanks = const {},
    this.personalNotes = '',
    this.answersRevealed = false,
    this.isSaving = false,
    this.isFromCache = false,
    this.saveCounter = 0,
    this.resetCounter = 0,
    this.errorMessage,
  });

  final NoteEditorStatus status;
  final SermonNoteModel? template;
  final Map<String, String> filledBlanks;
  final String personalNotes;
  final bool answersRevealed;
  final bool isSaving;
  final bool isFromCache;
  final int saveCounter;
  final int resetCounter;
  final String? errorMessage;

  SermonNoteEditorState copyWith({
    NoteEditorStatus? status,
    SermonNoteModel? template,
    Map<String, String>? filledBlanks,
    String? personalNotes,
    bool? answersRevealed,
    bool? isSaving,
    bool? isFromCache,
    int? saveCounter,
    int? resetCounter,
    String? errorMessage,
  }) {
    return SermonNoteEditorState(
      status: status ?? this.status,
      template: template ?? this.template,
      filledBlanks: filledBlanks ?? this.filledBlanks,
      personalNotes: personalNotes ?? this.personalNotes,
      answersRevealed: answersRevealed ?? this.answersRevealed,
      isSaving: isSaving ?? this.isSaving,
      isFromCache: isFromCache ?? this.isFromCache,
      saveCounter: saveCounter ?? this.saveCounter,
      resetCounter: resetCounter ?? this.resetCounter,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        template,
        filledBlanks,
        personalNotes,
        answersRevealed,
        isSaving,
        isFromCache,
        saveCounter,
        resetCounter,
        errorMessage,
      ];
}

final class SermonNoteEditorCubit extends Cubit<SermonNoteEditorState> {
  SermonNoteEditorCubit({required this._repository})
      : super(const SermonNoteEditorState());

  final ChurchRepository _repository;

  Future<void> load({
    required String languageCode,
    required String templateUuid,
  }) async {
    final currentReset = state.resetCounter;
    emit(
      SermonNoteEditorState(
        status: NoteEditorStatus.loading,
        resetCounter: currentReset,
      ),
    );

    try {
      final result = await _repository.fetchSermonNoteDetail(
        languageCode: languageCode,
        uuid: templateUuid,
      );
      final draft = await _repository.loadUserNoteDraft(templateUuid);

      emit(
        SermonNoteEditorState(
          status: NoteEditorStatus.ready,
          template: result.data,
          filledBlanks: draft?.filledBlanks ?? const {},
          personalNotes: draft?.personalNotes ?? '',
          isFromCache: result.isFromCache,
          resetCounter: currentReset + 1,
        ),
      );
    } on ApiError catch (e) {
      emit(
        SermonNoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: e.message,
          resetCounter: currentReset,
        ),
      );
    } catch (e) {
      emit(
        SermonNoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: e.toString(),
          resetCounter: currentReset,
        ),
      );
    }
  }

  void updateBlank(String blankId, String value) {
    final updated = Map<String, String>.from(state.filledBlanks);
    updated[blankId] = value;
    emit(state.copyWith(filledBlanks: updated));
  }

  void updatePersonalNotes(String value) {
    emit(state.copyWith(personalNotes: value));
  }

  void toggleRevealAnswers() {
    final template = state.template;
    if (template == null) return;

    final nextReveal = !state.answersRevealed;
    if (nextReveal) {
      final filled = Map<String, String>.from(state.filledBlanks);
      for (final point in template.points) {
        for (final seg in point.segments) {
          if (seg is BlankNoteSegment &&
              (filled[seg.blankId]?.trim().isEmpty ?? true)) {
            filled[seg.blankId] = seg.answer;
          }
        }
      }
      emit(
        state.copyWith(
          answersRevealed: true,
          filledBlanks: filled,
          resetCounter: state.resetCounter + 1,
        ),
      );
    } else {
      emit(state.copyWith(answersRevealed: false));
    }
  }

  void clearBlanks() {
    emit(
      state.copyWith(
        filledBlanks: const {},
        answersRevealed: false,
        resetCounter: state.resetCounter + 1,
      ),
    );
  }

  Future<void> save() async {
    final template = state.template;
    if (template == null || state.isSaving) return;

    emit(state.copyWith(isSaving: true));
    await _repository.saveUserNoteDraft(
      templateUuid: template.uuid,
      filledBlanks: state.filledBlanks,
      personalNotes: state.personalNotes,
    );
    emit(
      state.copyWith(
        isSaving: false,
        saveCounter: state.saveCounter + 1,
      ),
    );
  }
}