import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/network/api_error.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/event_model.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';
import '../../home/cubit/home_cubit.dart';
import '../../more/cubit/church_info_cubit.dart';

final class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({
    super.key,
    required this.eventUuid,
  });

  final String eventUuid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.eventsTitle),
      ),
      body: EventDetailPane(eventUuid: eventUuid),
    );
  }
}

final class EventDetailPane extends StatefulWidget {
  const EventDetailPane({
    super.key,
    required this.eventUuid,
  });

  final String eventUuid;

  @override
  State<EventDetailPane> createState() => _EventDetailPaneState();
}

final class _EventDetailPaneState extends State<EventDetailPane> {
  EventModel? _event;
  bool _isLoading = true;
  bool _isFromCache = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant EventDetailPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.eventUuid != widget.eventUuid) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final lang = context.read<LocaleCubit>().state.code;
    try {
      final res = await getIt<ChurchRepository>().fetchEventDetail(
        languageCode: lang,
        uuid: widget.eventUuid,
      );
      if (!mounted) return;
      setState(() {
        _event = res.data;
        _isFromCache = res.isFromCache;
        _isLoading = false;
      });
    } on ApiError catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const AppLoadingView();
    if (_error != null || _event == null) {
      return AppErrorView(
        message: _error ?? context.l10n.errorGenericTitle,
        onRetry: _load,
      );
    }

    final event = _event!;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final dateFormatted =
        DateFormat('EEEE, d MMMM y • HH:mm', locale).format(event.startsAt);
    final endTime = event.endsAt != null
        ? ' – ${DateFormat('HH:mm', locale).format(event.endsAt!)}'
        : '';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: ResponsiveContentContainer(
        maxWidth: AppBreakpoints.maxReadingWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isFromCache) const OfflineCacheBanner(),
            AppNetworkImage(
              imageUrl: event.coverImageUrl,
              width: double.infinity,
              height: 210,
              borderRadius: BorderRadius.circular(20),
              fallbackIcon: switch (event.category) {
                EventCategory.service => Icons.church_rounded,
                EventCategory.study => Icons.menu_book_rounded,
                EventCategory.community => Icons.groups_rounded,
              },
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text(
                    switch (event.category) {
                      EventCategory.service => l10n.filterServices,
                      EventCategory.study => l10n.filterStudies,
                      EventCategory.community => l10n.filterCommunity,
                    },
                    style: const TextStyle(color: AppColors.navy),
                  ),
                  backgroundColor: AppColors.goldSoft,
                ),
                if (event.recurrenceLabel.isNotEmpty)
                  Chip(
                    label: Text(event.recurrenceLabel),
                    backgroundColor: AppColors.tealSoft,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(event.title, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          color: AppColors.tealAccent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '$dateFormatted$endTime',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.tealAccent,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.locationName,
                                style: theme.textTheme.titleMedium,
                              ),
                              if (event.locationAddress.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  event.locationAddress,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (event.description.isNotEmpty || event.shortDescription.isNotEmpty)
              Text(
                event.description.isNotEmpty
                    ? event.description
                    : event.shortDescription,
                style: theme.textTheme.bodyLarge,
              ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final churchInfo =
                      context.read<ChurchInfoCubit>().state.bundle?.info ??
                          context.read<HomeCubit>().state.payload?.churchInfo;
                  ExternalLauncher.openMaps(
                    latitude: churchInfo?.latitude ?? 40.8924,
                    longitude: churchInfo?.longitude ?? 14.2179,
                    label: event.locationName,
                  );
                },
                icon: const Icon(Icons.directions_rounded),
                label: Text(l10n.getDirections),
              ),
            ),
          ],
        ),
      ),
    );
  }
}