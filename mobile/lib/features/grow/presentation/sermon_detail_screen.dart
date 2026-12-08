import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/network/api_error.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/sermon_model.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';

final class SermonDetailScreen extends StatefulWidget {
  const SermonDetailScreen({
    super.key,
    required this.sermonUuid,
  });

  final String sermonUuid;

  @override
  State<SermonDetailScreen> createState() => _SermonDetailScreenState();
}

final class _SermonDetailScreenState extends State<SermonDetailScreen> {
  SermonModel? _sermon;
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
      final res = await getIt<ChurchRepository>().fetchSermonDetail(
        languageCode: lang,
        uuid: widget.sermonUuid,
      );
      if (!mounted) return;
      setState(() {
        _sermon = res.data;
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
      appBar: AppBar(title: Text(l10n.sermonsTitle)),
      body: _isLoading
          ? const AppLoadingView()
          : (_error != null || _sermon == null)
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
                          imageUrl: _sermon!.coverImageUrl,
                          width: double.infinity,
                          height: 200,
                          borderRadius: BorderRadius.circular(20),
                          fallbackIcon: Icons.graphic_eq_rounded,
                        ),
                        const SizedBox(height: 18),
                        if (_sermon!.seriesName.isNotEmpty)
                          Chip(
                            label: Text(_sermon!.seriesName),
                            backgroundColor: AppColors.goldSoft,
                          ),
                        const SizedBox(height: 8),
                        Text(
                          _sermon!.title,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          [
                            _sermon!.speakerName,
                            DateFormat('d MMM y', locale)
                                .format(_sermon!.preachedOn),
                            if (_sermon!.scriptureReference.isNotEmpty)
                              _sermon!.scriptureReference,
                            if (_sermon!.durationMinutes != null)
                              l10n.minutesShort(_sermon!.durationMinutes!),
                          ].join(' • '),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.tealAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (_sermon!.summary.isNotEmpty)
                          Text(
                            _sermon!.summary,
                            style: theme.textTheme.bodyLarge,
                          ),
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            if (_sermon!.noteTemplateUuid != null)
                              ElevatedButton.icon(
                                onPressed: () => context.push(
                                  '/notes/${_sermon!.noteTemplateUuid}',
                                ),
                                icon: const Icon(Icons.edit_note_rounded),
                                label: Text(l10n.openSermonNotes),
                              ),
                            if (_sermon!.audioUrl != null &&
                                _sermon!.audioUrl!.isNotEmpty)
                              OutlinedButton.icon(
                                onPressed: () =>
                                    ExternalLauncher.openUrl(_sermon!.audioUrl!),
                                icon: const Icon(Icons.headphones_rounded),
                                label: Text(l10n.listenAudio),
                              ),
                            if (_sermon!.videoUrl.isNotEmpty)
                              OutlinedButton.icon(
                                onPressed: () =>
                                    ExternalLauncher.openUrl(_sermon!.videoUrl),
                                icon: const Icon(Icons.play_circle_outline_rounded),
                                label: Text(l10n.watchVideo),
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