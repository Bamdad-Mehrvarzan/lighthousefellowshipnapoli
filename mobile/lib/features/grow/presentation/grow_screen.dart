import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/supported_languages.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/devotional_model.dart';
import '../../../data/models/sermon_model.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../cubit/grow_cubit.dart';
import '../cubit/grow_state.dart';
import 'prayer_request_sheet.dart';

final class GrowScreen extends StatefulWidget {
  const GrowScreen({super.key});

  @override
  State<GrowScreen> createState() => _GrowScreenState();
}

final class _GrowScreenState extends State<GrowScreen> {
  @override
  void initState() {
    super.initState();
    final lang = context.read<LocaleCubit>().state.code;
    context.read<GrowCubit>().load(lang);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<LocaleCubit, AppLanguage>(
      listener: (context, lang) {
        context.read<GrowCubit>().load(lang.code, forceRefresh: true);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.growTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.search_rounded),
              tooltip: l10n.sermonsTitle,
              onPressed: () => context.push('/grow/sermons'),
            ),
          ],
        ),
        body: BlocBuilder<GrowCubit, GrowState>(
          builder: (context, state) {
            if (state.status == GrowStatus.loading &&
                state.todayDevotional == null &&
                state.sermons.isEmpty) {
              return const AppLoadingView();
            }
            if (state.status == GrowStatus.failure &&
                state.todayDevotional == null &&
                state.sermons.isEmpty) {
              return AppErrorView(
                message: state.errorMessage ?? l10n.errorGenericTitle,
                onRetry: () {
                  final lang = context.read<LocaleCubit>().state.code;
                  context.read<GrowCubit>().load(lang, forceRefresh: true);
                },
              );
            }

            return RefreshIndicator(
              color: AppColors.navy,
              onRefresh: () {
                final lang = context.read<LocaleCubit>().state.code;
                return context.read<GrowCubit>().load(lang, forceRefresh: true);
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final sizeClass = AppBreakpoints.ofWidth(constraints.maxWidth);
                  final padding = AppBreakpoints.pagePadding(sizeClass);
                  final isWide = sizeClass != ScreenSizeClass.compact;

                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ResponsiveContentContainer(
                      child: Padding(
                        padding: padding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (state.isFromCache) const OfflineCacheBanner(),
                            _GrowHeroBanner(
                              title: l10n.growHeroTitle,
                              subtitle: l10n.growHeroSubtitle,
                            ),
                            const SizedBox(height: 18),
                            if (isWide && state.todayDevotional != null)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: _DevotionalPreviewCard(
                                      devotional: state.todayDevotional!,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 2,
                                    child: _VerseOfDayCard(
                                      devotional: state.todayDevotional!,
                                    ),
                                  ),
                                ],
                              )
                            else if (state.todayDevotional != null) ...[
                              _DevotionalPreviewCard(
                                devotional: state.todayDevotional!,
                              ),
                              const SizedBox(height: 16),
                              _VerseOfDayCard(
                                devotional: state.todayDevotional!,
                              ),
                            ],
                            if (state.sermons.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              SectionHeader(
                                title: l10n.latestSermons,
                                actionLabel: l10n.seeAll,
                                onActionTap: () => context.push('/grow/sermons'),
                              ),
                              const SizedBox(height: 12),
                              if (isWide)
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: state.sermons.length.clamp(0, 6),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                        sizeClass == ScreenSizeClass.expanded
                                            ? 3
                                            : 2,
                                    mainAxisSpacing: 14,
                                    crossAxisSpacing: 14,
                                    childAspectRatio: 1.5,
                                  ),
                                  itemBuilder: (context, index) =>
                                      _SermonCarouselCard(
                                    sermon: state.sermons[index],
                                  ),
                                )
                              else
                                SizedBox(
                                  height: 190,
                                  child: ListView.separated(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: state.sermons.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(width: 12),
                                    itemBuilder: (context, index) => SizedBox(
                                      width: 225,
                                      child: _SermonCarouselCard(
                                        sermon: state.sermons[index],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                            const SizedBox(height: 22),
                            _PrayerRequestBanner(
                              onTap: () => showPrayerRequestSheet(context),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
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

final class _GrowHeroBanner extends StatelessWidget {
  const _GrowHeroBanner({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.tealAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: AppColors.textOnDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.gold,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}

final class _DevotionalPreviewCard extends StatelessWidget {
  const _DevotionalPreviewCard({required this.devotional});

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
                    Icons.menu_book_rounded,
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
              const SizedBox(height: 6),
              Text(
                devotional.excerpt.isNotEmpty
                    ? devotional.excerpt
                    : devotional.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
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

final class _VerseOfDayCard extends StatelessWidget {
  const _VerseOfDayCard({required this.devotional});

  final DevotionalModel devotional;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.goldSoft, AppColors.tealSoft],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            l10n.verseOfTheDay.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.tealAccent,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '“${devotional.verseText}”',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontStyle: FontStyle.italic,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            devotional.verseReference,
            style: theme.textTheme.labelLarge?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

final class _SermonCarouselCard extends StatelessWidget {
  const _SermonCarouselCard({required this.sermon});

  final SermonModel sermon;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/grow/sermons/${sermon.uuid}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: AppNetworkImage(
                imageUrl: sermon.coverImageUrl,
                width: double.infinity,
                fallbackIcon: Icons.play_circle_fill_rounded,
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      sermon.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${sermon.speakerName} • ${DateFormat('d MMM', locale).format(sermon.preachedOn)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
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

final class _PrayerRequestBanner extends StatelessWidget {
  const _PrayerRequestBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Card(
      color: AppColors.tealAccent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.volunteer_activism_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.prayerRequestTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.prayerRequestSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textOnDarkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}