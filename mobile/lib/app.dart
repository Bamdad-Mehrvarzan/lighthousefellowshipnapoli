import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/service_locator.dart';
import 'core/localization/l10n_extension.dart';
import 'core/localization/locale_cubit.dart';
import 'core/localization/supported_languages.dart';
import 'core/notifications/notification_service.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/church_repository.dart';
import 'features/events/cubit/events_cubit.dart';
import 'features/grow/cubit/grow_cubit.dart';
import 'features/home/cubit/home_cubit.dart';
import 'features/more/cubit/church_info_cubit.dart';
import 'features/sermon_notes/cubit/sermon_notes_cubit.dart';

final class LighthouseApp extends StatefulWidget {
  const LighthouseApp({super.key});

  @override
  State<LighthouseApp> createState() => _LighthouseAppState();
}

final class _LighthouseAppState extends State<LighthouseApp> {
  late final GoRouter _router;
  StreamSubscription<NotificationNavigationEvent>? _notificationSub;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.createRouter();
    final notificationService = getIt<NotificationService>();
    _notificationSub =
        notificationService.navigationEvents.listen(_handlePushNav);

    final pendingEvent = notificationService.consumePendingNavigationEvent();
    if (pendingEvent != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handlePushNav(pendingEvent);
      });
    }
  }

  void _handlePushNav(NotificationNavigationEvent event) {
    final uuid = event.resourceUuid;
    switch (event.targetScreen) {
      case 'events':
        _router.go(uuid != null ? '/events/$uuid' : '/events');
      case 'grow':
        _router.go('/grow');
      case 'notes':
        _router.go(uuid != null ? '/notes/$uuid' : '/notes');
      case 'more':
        _router.go('/more');
      default:
        _router.go('/home');
    }
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = getIt<ChurchRepository>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<LocaleCubit>.value(value: getIt<LocaleCubit>()),
        BlocProvider<HomeCubit>(create: (_) => HomeCubit(repository: repo)),
        BlocProvider<EventsCubit>(create: (_) => EventsCubit(repository: repo)),
        BlocProvider<GrowCubit>(create: (_) => GrowCubit(repository: repo)),
        BlocProvider<SermonNotesCubit>(
          create: (_) => SermonNotesCubit(repository: repo),
        ),
        BlocProvider<ChurchInfoCubit>(
          create: (_) => ChurchInfoCubit(repository: repo),
        ),
      ],
      child: BlocBuilder<LocaleCubit, AppLanguage>(
        builder: (context, activeLanguage) {
          return MaterialApp.router(
            title: 'Lighthouse Fellowship Napoli',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: activeLanguage.locale,
            supportedLocales: AppLanguage.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}