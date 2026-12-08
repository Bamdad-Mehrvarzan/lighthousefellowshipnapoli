import 'package:equatable/equatable.dart';

import '../../../data/models/church_info_model.dart';

enum ChurchInfoStatus { initial, loading, loaded, failure }

final class ChurchInfoState extends Equatable {
  const ChurchInfoState({
    this.status = ChurchInfoStatus.initial,
    this.bundle,
    this.isFromCache = false,
    this.errorMessage,
    this.loadedLanguageCode,
  });

  final ChurchInfoStatus status;
  final ChurchInfoBundleModel? bundle;
  final bool isFromCache;
  final String? errorMessage;
  final String? loadedLanguageCode;

  ChurchInfoState copyWith({
    ChurchInfoStatus? status,
    ChurchInfoBundleModel? bundle,
    bool? isFromCache,
    String? errorMessage,
    String? loadedLanguageCode,
  }) {
    return ChurchInfoState(
      status: status ?? this.status,
      bundle: bundle ?? this.bundle,
      isFromCache: isFromCache ?? this.isFromCache,
      errorMessage: errorMessage,
      loadedLanguageCode: loadedLanguageCode ?? this.loadedLanguageCode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        bundle,
        isFromCache,
        errorMessage,
        loadedLanguageCode,
      ];
}