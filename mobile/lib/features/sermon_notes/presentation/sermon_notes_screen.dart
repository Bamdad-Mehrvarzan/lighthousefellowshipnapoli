import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/supported_languages.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/sermon_note_model.dart';
import '../../../shared/widgets/state_views.dart';
import '../cubit/sermon_notes_cubit.dart';
import '../cubit/sermon_notes_state.dart';
import 'sermon_note_editor_screen.dart';

final class SermonNotesScreen extends StatefulWidget {
  const SermonNotesScreen({super.key});

  @override
  State<SermonNotesScreen> createState() => _SermonNotesScreenState();
}

final class _SermonNotesScreenState extends State<SermonNotesScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final lang = context.read<LocaleCubit>().state.code;
    context.read<SermonNotesCubit>().load(languageCode: lang);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final lang = context.read<LocaleCubit>().state.code;
      context.read<SermonNotesCubit>().load(
            languageCode: lang,
            search: value,
            forceRefresh: true,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocListener<LocaleCubit, AppLanguage>(
      listener: (context, lang) {
        context.read<SermonNotesCubit>().load(
              languageCode: lang.code,
              forceRefresh: true,
            );
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.sermonNotesTitle)),
        body: BlocBuilder<SermonNotesCubit, SermonNotesState>(
          builder: (context, state) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final sizeClass = AppBreakpoints.ofWidth(constraints.maxWidth);
                final isExpanded = sizeClass == ScreenSizeClass.expanded;

                if (isExpanded) {
                  return Row(
                    children: [
                      SizedBox(
                        width: 390,
                        child: _SermonNotesListPane(
                          state: state,
                          sizeClass: ScreenSizeClass.compact,
                          searchController: _searchController,
                          onSearchChanged: _onSearchChanged,
                          onSelectNote: (note) => context
                              .read<SermonNotesCubit>()
                              .selectNote(note.uuid),
                        ),
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: state.selectedNoteUuid != null
                            ? SermonNoteEditorPane(
                                noteUuid: state.selectedNoteUuid!,
                              )
                            : AppEmptyView(
                                icon: Icons.edit_note_rounded,
                                title: l10n.sermonNotesTitle,
                                subtitle: l10n.selectNotePrompt,
                              ),
                      ),
                    ],
                  );
                }

                return ResponsiveContentContainer(
                  child: _SermonNotesListPane(
                    state: state,
                    sizeClass: sizeClass,
                    searchController: _searchController,
                    onSearchChanged: _onSearchChanged,
                    onSelectNote: (note) => context.push('/notes/${note.uuid}'),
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

final class _SermonNotesListPane extends StatelessWidget {
  const _SermonNotesListPane({
    required this.state,
    required this.sizeClass,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSelectNote,
  });

  final SermonNotesState state;
  final ScreenSizeClass sizeClass;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<SermonNoteModel> onSelectNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.read<LocaleCubit>().state.code;
    final cubit = context.read<SermonNotesCubit>();
    final padding = AppBreakpoints.pagePadding(sizeClass);

    return RefreshIndicator(
      color: AppColors.navy,
      onRefresh: () => cubit.load(languageCode: lang, forceRefresh: true),
      child: Column(
        children: [
          Padding(
            padding: padding.copyWith(bottom: 8),
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: l10n.searchSermonsHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          if (state.isFromCache)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: padding.left),
              child: const OfflineCacheBanner(),
            ),
          Expanded(
            child: state.status == SermonNotesStatus.loading && state.notes.isEmpty
                ? const AppLoadingView()
                : state.status == SermonNotesStatus.failure && state.notes.isEmpty
                    ? AppErrorView(
                        message: state.errorMessage ?? l10n.errorGenericTitle,
                        onRetry: () => cubit.load(
                          languageCode: lang,
                          forceRefresh: true,
                        ),
                      )
                    : state.notes.isEmpty
                        ? AppEmptyView(
                            icon: Icons.edit_note_rounded,
                            title: l10n.noNotesTitle,
                            subtitle: l10n.noNotesSubtitle,
                          )
                        : sizeClass == ScreenSizeClass.medium
                            ? GridView.builder(
                                padding: padding.copyWith(top: 8),
                                itemCount: state.notes.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  mainAxisExtent: 132,
                                ),
                                itemBuilder: (context, index) {
                                  final note = state.notes[index];
                                  return _SermonNoteCard(
                                    note: note,
                                    isSelected:
                                        state.selectedNoteUuid == note.uuid,
                                    onTap: () => onSelectNote(note),
                                  );
                                },
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: padding.copyWith(top: 8),
                                itemCount: state.notes.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final note = state.notes[index];
                                  return _SermonNoteCard(
                                    note: note,
                                    isSelected:
                                        state.selectedNoteUuid == note.uuid,
                                    onTap: () => onSelectNote(note),
                                  );
                                },
                              ),
          ),
        ],
      ),
    );
  }
}

final class _SermonNoteCard extends StatelessWidget {
  const _SermonNoteCard({
    required this.note,
    required this.isSelected,
    required this.onTap,
  });

  final SermonNoteModel note;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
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
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.gold,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${note.speakerName} • ${DateFormat('d MMM y', locale).format(note.serviceDate)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.tealAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (note.scriptureReference.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        note.scriptureReference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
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