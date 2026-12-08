import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_error.dart';
import '../../../data/models/prayer_request_model.dart';
import '../../../data/repositories/church_repository.dart';

enum PrayerSubmitStatus { idle, submitting, success, failure }

final class PrayerRequestState extends Equatable {
  const PrayerRequestState({
    this.status = PrayerSubmitStatus.idle,
    this.errorMessage,
  });

  final PrayerSubmitStatus status;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, errorMessage];
}

final class PrayerRequestCubit extends Cubit<PrayerRequestState> {
  PrayerRequestCubit({required this._repository})
      : super(const PrayerRequestState());

  final ChurchRepository _repository;

  Future<void> submit({
    required String languageCode,
    required PrayerRequestInput input,
  }) async {
    emit(const PrayerRequestState(status: PrayerSubmitStatus.submitting));
    try {
      await _repository.submitPrayerRequest(
        languageCode: languageCode,
        input: input,
      );
      emit(const PrayerRequestState(status: PrayerSubmitStatus.success));
    } on ApiError catch (e) {
      emit(
        PrayerRequestState(
          status: PrayerSubmitStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (e) {
      emit(
        PrayerRequestState(
          status: PrayerSubmitStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}