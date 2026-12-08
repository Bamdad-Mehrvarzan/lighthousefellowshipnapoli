import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/supported_languages.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/event_model.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';
import '../cubit/events_cubit.dart';
import '../cubit/events_state.dart';
import 'event_detail_screen.dart';

final class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

final class _EventsScreenState extends State<EventsScreen> {
  @override
  void initState() {
    super.initState();
    final lang = context.read<LocaleCubit>().state.code;
    context.read<EventsCubit>().load(languageCode: lang);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<LocaleCubit, AppLanguage>(
      listener: (context, lang) {
        context.read<EventsCubit>().load(
              languageCode: lang.code,
              forceRefresh: true,
            );
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.eventsTitle)),
        body: BlocBuilder<EventsCubit, EventsState>(
          builder: (context, state) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final sizeClass = AppBreakpoints.ofWidth(constraints.maxWidth);
                final isExpanded = sizeClass == ScreenSizeClass.expanded;

                if (isExpanded) {
                  return Row(
                    children: [
                      SizedBox(
                        width: 430,
                        child: _EventsListPane(
                          state: state,
                          sizeClass: ScreenSizeClass.compact,
                          onSelectEvent: (event) =>
                              context.read<EventsCubit>().selectEvent(event.uuid),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: state.selectedEventUuid != null
                            ? EventDetailPane(eventUuid: state.selectedEventUuid!)
                            : AppEmptyView(
                                icon: Icons.event_rounded,
                                title: l10n.noEventsTitle,
                                subtitle: l10n.noEventsSubtitle,
                              ),
                      ),
                    ],
                  );
                }

                return ResponsiveContentContainer(
                  child: _EventsListPane(
                    state: state,
                    sizeClass: sizeClass,
                    onSelectEvent: (event) =>
                        context.push('/events/${event.uuid}'),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

final class _EventsListPane extends StatelessWidget {
  const _EventsListPane({
    required this.state,
    required this.sizeClass,
    required this.onSelectEvent,
  });

  final EventsState state;
  final ScreenSizeClass sizeClass;
  final ValueChanged<EventModel> onSelectEvent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.read<LocaleCubit>().state.code;
    final cubit = context.read<EventsCubit>();
    final padding = AppBreakpoints.pagePadding(sizeClass);

    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: () => cubit.load(languageCode: lang, forceRefresh: true),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: padding.copyWith(bottom: 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EventsHeaderBanner(
                    title: l10n.eventsHeroTitle,
                    subtitle: l10n.eventsHeroSubtitle,
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<EventScope>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: EventScope.upcoming,
                          label: Text(l10n.scopeUpcoming),
                        ),
                        ButtonSegment(
                          value: EventScope.past,
                          label: Text(l10n.scopePast),
                        ),
                        ButtonSegment(
                          value: EventScope.all,
                          label: Text(l10n.scopeAll),
                        ),
                      ],
                      selected: {state.scope},
                      onSelectionChanged: (selection) {
                        cubit.load(
                          languageCode: lang,
                          scope: selection.first,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _CategoryChip(
                          label: l10n.filterAll,
                          selected: state.selectedCategory == null,
                          onTap: () => cubit.load(
                            languageCode: lang,
                            category: null,
                            updateCategory: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: l10n.filterServices,
                          selected:
                              state.selectedCategory == EventCategory.service,
                          onTap: () => cubit.load(
                            languageCode: lang,
                            category: EventCategory.service,
                            updateCategory: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: l10n.filterStudies,
                          selected:
                              state.selectedCategory == EventCategory.study,
                          onTap: () => cubit.load(
                            languageCode: lang,
                            category: EventCategory.study,
                            updateCategory: true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _CategoryChip(
                          label: l10n.filterCommunity,
                          selected:
                              state.selectedCategory == EventCategory.community,
                          onTap: () => cubit.load(
                            languageCode: lang,
                            category: EventCategory.community,
                            updateCategory: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (state.isFromCache) ...[
                    const SizedBox(height: 12),
                    const OfflineCacheBanner(),
                  ],
                ],
              ),
            ),
          ),
          if (state.status == EventsStatus.loading && state.events.isEmpty)
            const SliverFillRemaining(child: AppLoadingView())
          else if (state.status == EventsStatus.failure && state.events.isEmpty)
            SliverFillRemaining(
              child: AppErrorView(
                message: state.errorMessage ?? l10n.errorGenericTitle,
                onRetry: () =>
                    cubit.load(languageCode: lang, forceRefresh: true),
              ),
            )
          else if (state.events.isEmpty)
            SliverFillRemaining(
              child: AppEmptyView(
                icon: Icons.event_busy_rounded,
                title: l10n.noEventsTitle,
                subtitle: l10n.noEventsSubtitle,
              ),
            )
          else if (sizeClass == ScreenSizeClass.medium)
            SliverPadding(
              padding: padding.copyWith(top: 8),
              sliver: SliverGrid.builder(
                itemCount: state.events.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: 144,
                ),
                itemBuilder: (context, index) {
                  final event = state.events[index];
                  return _EventCard(
                    event: event,
                    isSelected: state.selectedEventUuid == event.uuid,
                    onTap: () => onSelectEvent(event),
                  );
                },
              ),
            )
          else
            SliverPadding(
              padding: padding.copyWith(top: 8),
              sliver: SliverList.separated(
                itemCount: state.events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final event = state.events[index];
                  return _EventCard(
                    event: event,
                    isSelected: state.selectedEventUuid == event.uuid,
                    onTap: () => onSelectEvent(event),
                  );
                },
              ),
            ),
          if (state.hasNext)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: state.isLoadingMore
                      ? const CircularProgressIndicator()
                      : OutlinedButton(
                          onPressed: () => cubit.loadMore(lang),
                          child: Text(l10n.seeAll),
                        ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

final class _EventsHeaderBanner extends StatelessWidget {
  const _EventsHeaderBanner({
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
              color: AppColors.textOnDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

final class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : AppColors.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: selected,
      selectedColor: AppColors.navy,
      showCheckmark: false,
      onSelected: (_) => onTap(),
    );
  }
}

final class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.isSelected,
    required this.onTap,
  });

  final EventModel event;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final dayOfWeek =
        DateFormat('EEE', locale).format(event.startsAt).toUpperCase();
    final dayNumber = DateFormat('dd', locale).format(event.startsAt);
    final monthShort =
        DateFormat('MMM', locale).format(event.startsAt).toUpperCase();
    final timeStr = DateFormat('HH:mm', locale).format(event.startsAt);
    final theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isSelected ? AppColors.navy : AppColors.border,
          width: isSelected ? 1.8 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 60,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.goldSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      dayOfWeek,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.tealAccent,
                      ),
                    ),
                    Text(
                      dayNumber,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      monthShort,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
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
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 14,
                          color: AppColors.tealAccent,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.recurrenceLabel.isNotEmpty
                                ? event.recurrenceLabel
                                : timeStr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.tealAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (event.shortDescription.isNotEmpty) ...[
                      const SizedBox(height: 4),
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
              if (event.coverImageUrl != null &&
                  event.coverImageUrl!.isNotEmpty) ...[
                const SizedBox(width: 10),
                AppNetworkImage(
                  imageUrl: event.coverImageUrl,
                  width: 64,
                  height: 64,
                  borderRadius: BorderRadius.circular(12),
                ),
              ] else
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