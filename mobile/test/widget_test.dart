import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:lighthousefellowshipnapoli/core/localization/supported_languages.dart';
import 'package:lighthousefellowshipnapoli/core/network/api_error.dart';
import 'package:lighthousefellowshipnapoli/data/models/home_payload_model.dart';
import 'package:lighthousefellowshipnapoli/data/models/sermon_note_model.dart';
import 'package:lighthousefellowshipnapoli/data/repositories/church_repository.dart';
import 'package:lighthousefellowshipnapoli/features/home/cubit/home_cubit.dart';
import 'package:lighthousefellowshipnapoli/features/home/cubit/home_state.dart';

final class _MockChurchRepository extends Mock implements ChurchRepository {}

void main() {
  group('AppLanguage', () {
    test('resolves supported locales and falls back to English', () {
      expect(AppLanguage.fromCode('it-IT').code, 'it');
      expect(AppLanguage.fromCode('fr').code, 'fr');
      expect(AppLanguage.fromCode('es_ES').code, 'es');
      expect(AppLanguage.fromCode('de').code, 'en');
      expect(AppLanguage.fromCode(null).code, 'en');
    });
  });

  group('SermonNoteModel', () {
    test('parses text and blank segments with strong typing', () {
      final model = SermonNoteModel.fromJson({
        'uuid': '11111111-1111-1111-1111-111111111111',
        'speaker_name': 'Pastor Joe Benecasa',
        'service_date': '2026-12-06',
        'scripture_reference': 'Hebrews 11:1-6',
        'title': 'Walking in Faith',
        'subtitle': 'Sunday Notes',
        'points_count': 1,
        'resolved_language': 'en',
        'points': [
          {
            'order': 1,
            'segments': [
              {'type': 'text', 'value': 'Faith is '},
              {
                'type': 'blank',
                'blank_id': 'p1_b1',
                'answer': 'trusting',
                'hint_length': 8,
              },
              {'type': 'text', 'value': '.'},
            ],
          },
        ],
      });

      expect(model.points.length, 1);
      final segments = model.points.first.segments;
      expect(segments[0], isA<TextNoteSegment>());
      expect(segments[1], isA<BlankNoteSegment>());
      expect((segments[1] as BlankNoteSegment).blankId, 'p1_b1');
    });
  });

  group('HomeCubit', () {
    late _MockChurchRepository repository;

    setUp(() {
      repository = _MockChurchRepository();
    });

    blocTest<HomeCubit, HomeState>(
      'emits loading then loaded on successful fetch',
      build: () {
        when(() => repository.fetchHome('en')).thenAnswer(
          (_) async => const CachedResult(
            data: HomePayloadModel(
              language: 'en',
              upcomingEvents: [],
              latestSermons: [],
            ),
            isFromCache: false,
          ),
        );
        return HomeCubit(repository: repository);
      },
      act: (cubit) => cubit.load('en'),
      expect: () => const [
        HomeState(status: HomeStatus.loading),
        HomeState(
          status: HomeStatus.loaded,
          payload: HomePayloadModel(
            language: 'en',
            upcomingEvents: [],
            latestSermons: [],
          ),
          isFromCache: false,
          loadedLanguageCode: 'en',
        ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits loading then failure on ApiError',
      build: () {
        when(() => repository.fetchHome('it')).thenThrow(
          const ApiError(code: 'network_error', message: 'Offline'),
        );
        return HomeCubit(repository: repository);
      },
      act: (cubit) => cubit.load('it'),
      expect: () => const [
        HomeState(status: HomeStatus.loading),
        HomeState(status: HomeStatus.failure, errorMessage: 'Offline'),
      ],
    );
  });
}