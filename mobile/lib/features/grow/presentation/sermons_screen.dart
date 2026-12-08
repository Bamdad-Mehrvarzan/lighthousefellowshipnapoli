import 'dart:async';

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
import '../../../data/models/sermon_model.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';

final class SermonsScreen extends StatefulWidget {
  const SermonsScreen({super.key});

  @override
  State<SermonsScreen> createState() => _SermonsScreenState();
}

final class _SermonsScreenState extends State<SermonsScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<SermonModel> _sermons = const [];
  bool _isLoading = true;
  bool _isFromCache = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final lang = context.read<LocaleCubit>().state.code;
    try {
      final res = await getIt<ChurchRepository>().fetchSermons(
        languageCode: lang,
        search: _searchController.text,
      );
      if (!mounted) return;
      setState(() {
        _sermons = res.data.results;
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

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _load);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sermonsTitle)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final sizeClass = AppBreakpoints.ofWidth(constraints.maxWidth);
          final padding = AppBreakpoints.pagePadding(sizeClass);

          return ResponsiveContentContainer(
            child: Column(
              children: [
                Padding(
                  padding: padding.copyWith(bottom: 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: l10n.searchSermonsHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                _load();
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                ),
                if (_isFromCache)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: padding.left),
                    child: const OfflineCacheBanner(),
                  ),
                Expanded(
                  child: _isLoading
                      ? const AppLoadingView()
                      : _error != null
                          ? AppErrorView(message: _error!, onRetry: _load)
                          : _sermons.isEmpty
                              ? AppEmptyView(
                                  icon: Icons.headphones_rounded,
                                  title: l10n.sermonsTitle,
                                  subtitle: l10n.searchSermonsHint,
                                )
                              : ListView.separated(
                                  padding: padding.copyWith(top: 8),
                                  itemCount: _sermons.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final sermon = _sermons[index];
                                    return Card(
                                      child: ListTile(
                                        contentPadding: const EdgeInsets.all(12),
                                        leading: AppNetworkImage(
                                          imageUrl: sermon.coverImageUrl,
                                          width: 64,
                                          height: 64,
                                          borderRadius: BorderRadius.circular(12),
                                          fallbackIcon: Icons.play_arrow_rounded,
                                        ),
                                        title: Text(
                                          sermon.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        subtitle: Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            [
                                              sermon.speakerName,
                                              if (sermon
                                                  .scriptureReference.isNotEmpty)
                                                sermon.scriptureReference,
                                              DateFormat('d MMM y', locale)
                                                  .format(sermon.preachedOn),
                                            ].join(' • '),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ),
                                        trailing: const Icon(
                                          Icons.chevron_right_rounded,
                                          color: AppColors.navy,
                                        ),
                                        onTap: () => context
                                            .push('/grow/sermons/${sermon.uuid}'),
                                      ),
                                    );
                                  },
                                ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}