import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/network/api_error.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/devotional_model.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';

final class DevotionalDetailScreen extends StatefulWidget {
  const DevotionalDetailScreen({
    super.key,
    required this.devotionalUuid,
  });

  final String devotionalUuid;

  @override
  State<DevotionalDetailScreen> createState() => _DevotionalDetailScreenState();
}

final class _DevotionalDetailScreenState extends State<DevotionalDetailScreen> {
  DevotionalModel? _devotional;
  bool _isLoading = true;
  bool _isFromCache = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final lang = context.read<LocaleCubit>().state.code;
    try {
      final res = await getIt<ChurchRepository>().fetchDevotionalDetail(
        languageCode: lang,
        uuid: widget.devotionalUuid,
      );
      if (!mounted) return;
      setState(() {
        _devotional = res.data;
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
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.todayDevotional)),
      body: _isLoading
          ? const AppLoadingView()
          : (_error != null || _devotional == null)
              ? AppErrorView(
                  message: _error ?? l10n.errorGenericTitle,
                  onRetry: _load,
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ResponsiveContentContainer(
                    maxWidth: AppBreakpoints.maxReadingWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_isFromCache) const OfflineCacheBanner(),
                        AppNetworkImage(
                          imageUrl: _devotional!.coverImageUrl,
                          width: double.infinity,
                          height: 190,
                          borderRadius: BorderRadius.circular(20),
                          fallbackIcon: Icons.wb_sunny_rounded,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          DateFormat('EEEE, d MMMM y', locale)
                              .format(_devotional!.devotionalDate),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.tealAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _devotional!.title,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 18),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.goldSoft,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.gold.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '“${_devotional!.verseText}”',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _devotional!.verseReference,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          _devotional!.body,
                          style: theme.textTheme.bodyLarge,
                        ),
                        if (_devotional!.prayerPrompt.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          Card(
                            color: AppColors.tealSoft,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.volunteer_activism_rounded,
                                        color: AppColors.navy,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        l10n.prayerPrompt,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _devotional!.prayerPrompt,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }
}