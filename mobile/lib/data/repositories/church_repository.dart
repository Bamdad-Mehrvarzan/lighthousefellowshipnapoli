import '../../core/network/api_client.dart';
import '../../core/network/api_error.dart';
import '../../core/network/json_types.dart';
import '../../core/network/paginated_response.dart';
import '../../core/storage/local_database.dart';
import '../models/church_info_model.dart';
import '../models/devotional_model.dart';
import '../models/event_model.dart';
import '../models/home_payload_model.dart';
import '../models/prayer_request_model.dart';
import '../models/sermon_model.dart';
import '../models/sermon_note_model.dart';

final class CachedResult<T> {
  const CachedResult({
    required this.data,
    required this.isFromCache,
  });

  final T data;
  final bool isFromCache;
}

class ChurchRepository {
  ChurchRepository({
    required ApiClient apiClient,
    required LocalDatabase localDatabase,
  })  : _api = apiClient,
        _db = localDatabase;

  final ApiClient _api;
  final LocalDatabase _db;

  Future<CachedResult<T>> _fetchWithOfflineFallback<T>({
    required String cacheKey,
    required Future<JsonMap> Function() fetcher,
    required T Function(JsonMap) parser,
  }) async {
    try {
      final json = await fetcher();
      await _db.putCache(cacheKey, json);
      return CachedResult(data: parser(json), isFromCache: false);
    } on ApiError {
      final cached = await _db.getCache(cacheKey);
      if (cached != null) {
        return CachedResult(data: parser(cached), isFromCache: true);
      }
      rethrow;
    }
  }

  Future<CachedResult<HomePayloadModel>> fetchHome(String languageCode) {
    return _fetchWithOfflineFallback(
      cacheKey: 'home_$languageCode',
      fetcher: () => _api.getJson(languageCode: languageCode, endpoint: 'home'),
      parser: HomePayloadModel.fromJson,
    );
  }

  Future<CachedResult<ChurchInfoBundleModel>> fetchChurchInfo(String languageCode) {
    return _fetchWithOfflineFallback(
      cacheKey: 'info_$languageCode',
      fetcher: () => _api.getJson(languageCode: languageCode, endpoint: 'info'),
      parser: ChurchInfoBundleModel.fromJson,
    );
  }

  Future<CachedResult<PaginatedResponse<EventModel>>> fetchEvents({
    required String languageCode,
    EventCategory? category,
    EventScope scope = EventScope.upcoming,
    int page = 1,
    int pageSize = 20,
  }) {
    final query = <String, dynamic>{
      'scope': scope.apiValue,
      'page': page,
      'page_size': pageSize,
      if (category != null) 'category': category.apiValue,
    };
    final cacheKey =
        'events_${languageCode}_${scope.apiValue}_${category?.apiValue ?? 'all'}_$page';
    return _fetchWithOfflineFallback(
      cacheKey: cacheKey,
      fetcher: () => _api.getJson(
        languageCode: languageCode,
        endpoint: 'events',
        queryParameters: query,
      ),
      parser: (json) => PaginatedResponse.fromJson(json, EventModel.fromJson),
    );
  }

  Future<CachedResult<EventModel>> fetchEventDetail({
    required String languageCode,
    required String uuid,
  }) {
    return _fetchWithOfflineFallback(
      cacheKey: 'event_${languageCode}_$uuid',
      fetcher: () => _api.getJson(languageCode: languageCode, endpoint: 'events/$uuid'),
      parser: EventModel.fromJson,
    );
  }

  Future<CachedResult<PaginatedResponse<SermonModel>>> fetchSermons({
    required String languageCode,
    String search = '',
    int page = 1,
    int pageSize = 20,
  }) {
    final trimmed = search.trim();
    final query = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      if (trimmed.isNotEmpty) 'search': trimmed,
    };
    final cacheKey = 'sermons_${languageCode}_${trimmed}_$page';
    return _fetchWithOfflineFallback(
      cacheKey: cacheKey,
      fetcher: () => _api.getJson(
        languageCode: languageCode,
        endpoint: 'sermons',
        queryParameters: query,
      ),
      parser: (json) => PaginatedResponse.fromJson(json, SermonModel.fromJson),
    );
  }

  Future<CachedResult<SermonModel>> fetchSermonDetail({
    required String languageCode,
    required String uuid,
  }) {
    return _fetchWithOfflineFallback(
      cacheKey: 'sermon_${languageCode}_$uuid',
      fetcher: () => _api.getJson(languageCode: languageCode, endpoint: 'sermons/$uuid'),
      parser: SermonModel.fromJson,
    );
  }

  Future<CachedResult<PaginatedResponse<SermonNoteModel>>> fetchSermonNotes({
    required String languageCode,
    String search = '',
    int page = 1,
    int pageSize = 20,
  }) {
    final trimmed = search.trim();
    final query = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
      if (trimmed.isNotEmpty) 'search': trimmed,
    };
    final cacheKey = 'sermon_notes_${languageCode}_${trimmed}_$page';
    return _fetchWithOfflineFallback(
      cacheKey: cacheKey,
      fetcher: () => _api.getJson(
        languageCode: languageCode,
        endpoint: 'sermon-notes',
        queryParameters: query,
      ),
      parser: (json) => PaginatedResponse.fromJson(json, SermonNoteModel.fromJson),
    );
  }

  Future<CachedResult<SermonNoteModel>> fetchSermonNoteDetail({
    required String languageCode,
    required String uuid,
  }) {
    return _fetchWithOfflineFallback(
      cacheKey: 'sermon_note_${languageCode}_$uuid',
      fetcher: () => _api.getJson(languageCode: languageCode, endpoint: 'sermon-notes/$uuid'),
      parser: SermonNoteModel.fromJson,
    );
  }

  Future<CachedResult<DevotionalModel>> fetchTodayDevotional(String languageCode) {
    return _fetchWithOfflineFallback(
      cacheKey: 'devotional_today_$languageCode',
      fetcher: () => _api.getJson(languageCode: languageCode, endpoint: 'devotionals/today'),
      parser: DevotionalModel.fromJson,
    );
  }

  Future<CachedResult<DevotionalModel>> fetchDevotionalDetail({
    required String languageCode,
    required String uuid,
  }) {
    return _fetchWithOfflineFallback(
      cacheKey: 'devotional_${languageCode}_$uuid',
      fetcher: () => _api.getJson(languageCode: languageCode, endpoint: 'devotionals/$uuid'),
      parser: DevotionalModel.fromJson,
    );
  }

  Future<PrayerRequestReceipt> submitPrayerRequest({
    required String languageCode,
    required PrayerRequestInput input,
  }) async {
    final json = await _api.postJson(
      languageCode: languageCode,
      endpoint: 'prayer-requests',
      body: input.toJson(),
    );
    return PrayerRequestReceipt.fromJson(json);
  }

  Future<UserSermonNoteDraft?> loadUserNoteDraft(String templateUuid) {
    return _db.getSermonNoteDraft(templateUuid);
  }

  Future<void> saveUserNoteDraft({
    required String templateUuid,
    required Map<String, String> filledBlanks,
    required String personalNotes,
  }) {
    return _db.saveSermonNoteDraft(
      templateUuid: templateUuid,
      filledBlanks: filledBlanks,
      personalNotes: personalNotes,
    );
  }
}