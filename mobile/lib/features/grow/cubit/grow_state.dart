import 'package:equatable/equatable.dart';

import '../../../data/models/devotional_model.dart';
import '../../../data/models/sermon_model.dart';

enum GrowStatus { initial, loading, loaded, failure }

final class GrowState extends Equatable {
  const GrowState({
    this.status = GrowStatus.initial,
    this.todayDevotional,
    this.sermons = const [],
    this.isFromCache = false,
    this.errorMessage,
    this.loadedLanguageCode,
  });

  final GrowStatus status;
  final DevotionalModel? todayDevotional;
  final List<SermonModel> sermons;
  final bool isFromCache;
  final String? errorMessage;
  final String? loadedLanguageCode;

  GrowState copyWith({
    GrowStatus? status,
    DevotionalModel? todayDevotional,
    List<SermonModel>? sermons,
    bool? isFromCache,
    String? errorMessage,
    String? loadedLanguageCode,
  }) {
    return GrowState(
      status: status ?? this.status,
      todayDevotional: todayDevotional ?? this.todayDevotional,
      sermons: sermons ?? this.sermons,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: errorMessage,
      loadedLanguageCode: loadedLanguageCode ?? this.loadedLanguageCode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        todayDevotional,
        sermons,
        isFromCache,
        errorMessage,
        loadedLanguageCode,
      ];
}