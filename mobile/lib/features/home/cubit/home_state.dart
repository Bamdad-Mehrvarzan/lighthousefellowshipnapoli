import 'package:equatable/equatable.dart';

import '../../../data/models/home_payload_model.dart';

enum HomeStatus { initial, loading, loaded, failure }

final class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.payload,
    this.isFromCache = false,
    this.errorMessage,
    this.loadedLanguageCode,
  });

  final HomeStatus status;
  final HomePayloadModel? payload;
  final bool isFromCache;
  final String? errorMessage;
  final String? loadedLanguageCode;

  HomeState copyWith({
    HomeStatus? status,
    HomePayloadModel? payload,
    bool? isFromCache,
    String? errorMessage,
    String? loadedLanguageCode,
  }) {
    return HomeState(
      status: status ?? this.status,
      payload: payload ?? this.payload,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: errorMessage,
      loadedLanguageCode: loadedLanguageCode ?? this.loadedLanguageCode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        payload,
        isFromCache,
        errorMessage,
        loadedLanguageCode,
      ];
}