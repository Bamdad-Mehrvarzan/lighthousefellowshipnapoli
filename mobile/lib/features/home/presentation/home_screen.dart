import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/supported_languages.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/church_info_model.dart';
import '../../../data/models/devotional_model.dart';
import '../../../data/models/event_model.dart';
import '../../../data/models/home_payload_model.dart';
import '../../../data/models/sermon_note_model.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/language_picker_sheet.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

final class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final lang = context.read<LocaleCubit>().state.code;
    context.read<HomeCubit>().load(lang);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocaleCubit, AppLanguage>(
      listener: (context, lang) {
        context.read<HomeCubit>().load(lang.code, forceRefresh: true);
      },
      child: Scaffold(
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state.status == HomeStatus.loading && state.payload == null) {
              return const AppLoadingView();
            }
            if (state.status == HomeStatus.failure && state.payload == null) {
              return AppErrorView(
                message: state.errorMessage ?? context.l10n.errorGenericTitle,
                onRetry: () {
                  final lang = context.read<LocaleCubit>().state.code;
                  context.read<HomeCubit>().load(lang, forceRefresh: true);
                },
              );
            }

            final payload = state.payload;
            if (payload == null) return const AppLoadingView();

            return RefreshIndicator(
              color: AppColors.navy,
              onRefresh: () {
                final lang = context.read<LocaleCubit>().state.code;
                return context.read<HomeCubit>().load(lang, forceRefresh: true);
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final sizeClass = AppBreakpoints.ofWidth(constraints.maxWidth);
                  final padding = AppBreakpoints.pagePadding(sizeClass);

                  return CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: _HomeHeroBanner(
                          churchInfo: payload.churchInfo,
                          sizeClass: sizeClass,
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: ResponsiveContentContainer(
                          child: Padding(
                            padding: padding,
                            child: _HomeBodyContent(
                              payload: payload,
                              isFromCache: state.isFromCache,
                              sizeClass: sizeClass,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

final class _HomeHeroBanner extends StatelessWidget {
  const _HomeHeroBanner({
    required this.churchInfo,
    required this.sizeClass,
  });

  final ChurchInfoModel? churchInfo;
  final ScreenSizeClass sizeClass;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final activeLang = context.watch<LocaleCubit>().state;
    final isWide = sizeClass != ScreenSizeClass.compact;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.navyDark,
            AppColors.navy,
            AppColors.navyLight,
          ],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: ResponsiveContentContainer(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              isWide ? 32 : 20,
              14,
              isWide ? 32 : 20,
              26,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/lighthouse_logo.svg',
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        churchInfo?.churchName ?? l10n.appTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.textOnDark,
                          height: 1.2,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => showLanguagePickerSheet(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.language_rounded,
                              color: AppColors.gold,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              activeLang.shortLabel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  (churchInfo?.tagline.isNotEmpty ?? false)
                      ? churchInfo!.tagline
                      : 'A place to belong',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: AppColors.textOnDark,
                    fontSize: isWide ? 34 : 29,
                  ),
                ),
                if (churchInfo?.subtitle.isNotEmpty ?? false) ...[
                  const SizedBox(height: 6),
                  Text(
                    churchInfo!.subtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (isWide)
                  Row(
                    children: [
                      Expanded(
                        child: _ServiceTimeCard(
                          icon: Icons.calendar_today_rounded,
                          title: l10n.sundayWorship,
                          timeLabel: churchInfo?.sundayWorshipTime ?? '10:30 AM',
                          onTap: () => context.go('/events'),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _ServiceTimeCard(
                          icon: Icons.menu_book_rounded,
                          title: l10n.wednesdayBibleStudy,
                          timeLabel:
                              churchInfo?.wednesdayBibleStudyTime ?? '6:30 PM',
                          onTap: () => context.go('/events'),
                        ),
                      ),
                    ],
                  )
                else ...[
                  _ServiceTimeCard(
                    icon: Icons.calendar_today_rounded,
                    title: l10n.sundayWorship,
                    timeLabel: churchInfo?.sundayWorshipTime ?? '10:30 AM',
                    onTap: () => context.go('/events'),
                  ),
                  const SizedBox(height: 10),
                  _ServiceTimeCard(
                    icon: Icons.menu_book_rounded,
                    title: l10n.wednesdayBibleStudy,
                    timeLabel: churchInfo?.wednesdayBibleStudyTime ?? '6:30 PM',
                    onTap: () => context.go('/events'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _ServiceTimeCard extends StatelessWidget {
  const _ServiceTimeCard({
    required this.icon,
    required this.title,
    required this.timeLabel,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: AppColors.warmSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.goldSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.navy, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      timeLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.tealAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _HomeBodyContent extends StatelessWidget {
  const _HomeBodyContent({
    required this.payload,
    required this.isFromCache,
    required this.sizeClass,
  });

  final HomePayloadModel payload;
  final bool isFromCache;
  final ScreenSizeClass sizeClass;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isWide = sizeClass != ScreenSizeClass.compact;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isFromCache) const OfflineCacheBanner(),
        if (payload.upcomingEvents.isNotEmpty) ...[
          SectionHeader(
            title: l10n.upcomingEvents,
            actionLabel: l10n.seeAll,
            onActionTap: () => context.go('/events'),
          ),
          const SizedBox(height: 12),
          if (isWide)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: payload.upcomingEvents.length.clamp(0, 4),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: sizeClass == ScreenSizeClass.expanded ? 3 : 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.55,
              ),
              itemBuilder: (context, index) {
                return _HomeEventCard(event: payload.upcomingEvents[index]);
              },
            )
          else
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: payload.upcomingEvents.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return SizedBox(
                    width: 270,
                    child: _HomeEventCard(event: payload.upcomingEvents[index]),
                  );
                },
              ),
            ),
          const SizedBox(height: 24),
        ],
        if (isWide &&
            (payload.todayDevotional != null || payload.latestSermonNote != null))
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (payload.todayDevotional != null)
                Expanded(
                  child: _HomeDevotionalCard(devotional: payload.todayDevotional!),
                ),
              if (payload.todayDevotional != null &&
                  payload.latestSermonNote != null)
                const SizedBox(width: 16),
              if (payload.latestSermonNote != null)
                Expanded(
                  child: _HomeSermonNoteCard(note: payload.latestSermonNote!),
                ),
            ],
          )
        else ...[
          if (payload.latestSermonNote != null) ...[
            _HomeSermonNoteCard(note: payload.latestSermonNote!),
            const SizedBox(height: 16),
          ],
          if (payload.todayDevotional != null) ...[
            _HomeDevotionalCard(devotional: payload.todayDevotional!),
            const SizedBox(height: 16),
          ],
        ],
        if (payload.churchInfo != null) ...[
          const SizedBox(height: 10),
          _HomeLocationCard(info: payload.churchInfo!),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

final class _HomeEventCard extends StatelessWidget {
  const _HomeEventCard({required this.event});

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final dateStr = DateFormat('EEE, d MMM • HH:mm', locale).format(event.startsAt);
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/events/${event.uuid}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(
                    imageUrl: event.coverImageUrl,
                    fallbackIcon: switch (event.category) {
                      EventCategory.service => Icons.church_rounded,
                      EventCategory.study => Icons.menu_book_rounded,
                      EventCategory.community => Icons.groups_rounded,
                    },
                  ),
                  Positioned(
                    left: 10,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.navy.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        event.recurrenceLabel.isNotEmpty
                            ? event.recurrenceLabel
                            : dateStr,
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (event.shortDescription.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        event.shortDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _HomeSermonNoteCard extends StatelessWidget {
  const _HomeSermonNoteCard({required this.note});

  final SermonNoteModel note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      color: AppColors.navy,
      child: InkWell(
        onTap: () => context.push('/notes/${note.uuid}'),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.gold,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.latestSermonNotes.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      note.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppColors.textOnDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      note.scriptureReference.isNotEmpty
                          ? '${note.speakerName} • ${note.scriptureReference}'
                          : l10n.fillNotesDuringService,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.gold,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _HomeDevotionalCard extends StatelessWidget {
  const _HomeDevotionalCard({required this.devotional});

  final DevotionalModel devotional;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: () => context.push('/grow/devotionals/${devotional.uuid}'),
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.auto_stories_rounded,
                    color: AppColors.tealAccent,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.todayDevotional,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.tealAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(devotional.title, style: theme.textTheme.headlineSmall),
              if (devotional.excerpt.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  devotional.excerpt,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    l10n.readMore,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.navy,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _HomeLocationCard extends StatelessWidget {
  const _HomeLocationCard({required this.info});

  final ChurchInfoModel info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      color: AppColors.tealSoft,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.navy,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: AppColors.gold,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.eventLocation,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.tealAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    info.address,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => ExternalLauncher.openMaps(
                latitude: info.latitude,
                longitude: info.longitude,
                label: info.churchName,
              ),
              child: Text(l10n.getDirections),
            ),
          ],
        ),
      ),
    );
  }
}