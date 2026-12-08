import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/church_repository.dart';
import '../config/app_config.dart';
import '../localization/locale_cubit.dart';
import '../network/api_client.dart';
import '../notifications/notification_service.dart';
import '../storage/local_database.dart';
import '../storage/preferences_service.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupServiceLocator(AppConfig config) async {
  if (getIt.isRegistered<AppConfig>()) return;

  final sharedPrefs = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<PreferencesService>(PreferencesService(sharedPrefs))
    ..registerLazySingleton<LocalDatabase>(LocalDatabase.new)
    ..registerLazySingleton<ApiClient>(() => ApiClient(config: getIt<AppConfig>()))
    ..registerLazySingleton<NotificationService>(
      () => NotificationService(
        config: getIt<AppConfig>(),
        preferences: getIt<PreferencesService>(),
      ),
    )
    ..registerLazySingleton<ChurchRepository>(
      () => ChurchRepository(
        apiClient: getIt<ApiClient>(),
        localDatabase: getIt<LocalDatabase>(),
      ),
    )
    ..registerLazySingleton<LocaleCubit>(
      () => LocaleCubit(
        preferences: getIt<PreferencesService>(),
        notifications: getIt<NotificationService>(),
      ),
    );

  final initialLang = getIt<LocaleCubit>().state.code;
  await getIt<NotificationService>().initializeSafe(
    initialLanguageCode: initialLang,
  );
}