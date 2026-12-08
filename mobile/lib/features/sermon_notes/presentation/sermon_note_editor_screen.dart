import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/supported_languages.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/sermon_note_model.dart';
import '../../../data/repositories/church_repository.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/state_views.dart';
import '../cubit/sermon_note_editor_cubit.dart';
import '../services/sermon_note_pdf_exporter.dart';

final class SermonNoteEditorScreen extends StatelessWidget {
  const SermonNoteEditorScreen({
    super.key,
    required this.noteUuid,
  });

  final String noteUuid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.sermonNotesTitle)),
      body: SermonNoteEditorPane(noteUuid: noteUuid),
    );
  }
}

final class SermonNoteEditorPane extends StatelessWidget {
  const SermonNoteEditorPane({
    super.key,
    required this.noteUuid,
  });

  final String noteUuid;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(noteUuid),
      create: (_) => SermonNoteEditorCubit(
        repository: getIt<ChurchRepository>(),
      )..load(
          languageCode: context.read<LocaleCubit>().state.code,
          templateUuid: noteUuid,
        ),
      child: _SermonNoteEditorView(noteUuid: noteUuid),
    );
  }
}

final class _SermonNoteEditorView extends StatefulWidget {
  const _SermonNoteEditorView({required this.noteUuid});

  final String noteUuid;

  @override
  State<_SermonNoteEditorView> createState() => _SermonNoteEditorViewState();
}

final class _SermonNoteEditorViewState extends State<_SermonNoteEditorView> {
  final Map<String, TextEditingController> _blankControllers = {};
  final TextEditingController _personalNotesController = TextEditingController();
  bool _isExporting = false;

  @override
  void dispose() {
    for (final controller in _blankControllers.values) {
      controller.dispose();
    }
    _personalNotesController.dispose();
    super.dispose();
  }

  void _syncControllers(SermonNoteEditorState state) {
    final template = state.template;
    if (template == null) return;

    final validIds = <String>{};
    for (final point in template.points) {
      for (final seg in point.segments) {
        if (seg is BlankNoteSegment) {
          validIds.add(seg.blankId);
          final text = state.filledBlanks[seg.blankId] ?? '';
          final controller = _blankControllers.putIfAbsent(
            seg.blankId,
            () => TextEditingController(text: text),
          );
          if (controller.text != text) {
            controller.text = text;
          }
        }
      }
    }

    final staleKeys =
        _blankControllers.keys.where((k) => !validIds.contains(k)).toList();
    for (final key in staleKeys) {
      _blankControllers.remove(key)?.dispose();
    }

    if (_personalNotesController.text != state.personalNotes) {
      _personalNotesController.text = state.personalNotes;
    }
  }

  Future<void> _exportPdf(SermonNoteEditorState state) async {
    final template = state.template;
    if (template == null || _isExporting) return;

    setState(() => _isExporting = true);
    try {
      await context.read<SermonNoteEditorCubit>().save();
      if (!mounted) return;
      final l10n = context.l10n;
      final locale = Localizations.localeOf(context).languageCode;
      await SermonNotePdfExporter.shareAsPdf(
        template: template,
        filledBlanks: state.filledBlanks,
        personalNotes: state.personalNotes,
        localeCode: locale,
        pointsHeading: l10n.fillInBlanksHeader,
        myNotesHeading: l10n.myNotesHeader,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    return MultiBlocListener(
      listeners: [
        BlocListener<LocaleCubit, AppLanguage>(
          listener: (context, lang) {
            context.read<SermonNoteEditorCubit>().load(
                  languageCode: lang.code,
                  templateUuid: widget.noteUuid,
                );
          },
        ),
        BlocListener<SermonNoteEditorCubit, SermonNoteEditorState>(
          listenWhen: (prev, curr) => prev.resetCounter != curr.resetCounter,
          listener: (context, state) => _syncControllers(state),
        ),
        BlocListener<SermonNoteEditorCubit, SermonNoteEditorState>(
          listenWhen: (prev, curr) => prev.saveCounter != curr.saveCounter,
          listener: (context, _) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.notesSavedMessage),
                backgroundColor: AppColors.success,
              ),
            );
          },
        ),
      ],
      child: BlocBuilder<SermonNoteEditorCubit, SermonNoteEditorState>(
        builder: (context, state) {
          if (state.status == NoteEditorStatus.loading ||
              state.status == NoteEditorStatus.initial) {
            return const AppLoadingView();
          }
          if (state.status == NoteEditorStatus.failure ||
              state.template == null) {
            return AppErrorView(
              message: state.errorMessage ?? l10n.errorGenericTitle,
              onRetry: () {
                final lang = context.read<LocaleCubit>().state.code;
                context.read<SermonNoteEditorCubit>().load(
                      languageCode: lang,
                      templateUuid: widget.noteUuid,
                    );
              },
            );
          }

          final template = state.template!;
          final cubit = context.read<SermonNoteEditorCubit>();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ResponsiveContentContainer(
              maxWidth: AppBreakpoints.maxReadingWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.isFromCache) const OfflineCacheBanner(),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                template.title,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: AppColors.textOnDark,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                [
                                  template.speakerName,
                                  DateFormat('d MMM y', locale)
                                      .format(template.serviceDate),
                                ].join(' • '),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (template.scriptureReference.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  template.scriptureReference,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textOnDarkMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (template.coverImageUrl != null &&
                            template.coverImageUrl!.isNotEmpty) ...[
                          const SizedBox(width: 14),
                          AppNetworkImage(
                            imageUrl: template.coverImageUrl,
                            width: 76,
                            height: 76,
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.fillInBlanksHeader,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: cubit.toggleRevealAnswers,
                        icon: Icon(
                          state.answersRevealed
                              ? Icons.visibility_off_rounded
                              : Icons.lightbulb_outline_rounded,
                          size: 18,
                        ),
                        label: Text(
                          state.answersRevealed
                              ? l10n.hideAnswers
                              : l10n.revealAnswers,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0; i < template.points.length; i++) ...[
                            _InteractiveNotePointRow(
                              point: template.points[i],
                              controllers: _blankControllers,
                              showHints: state.answersRevealed,
                              onBlankChanged: cubit.updateBlank,
                            ),
                            if (i < template.points.length - 1)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Divider(),
                              ),
                          ],
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: cubit.clearBlanks,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.textSecondary,
                              ),
                              icon: const Icon(Icons.restart_alt_rounded, size: 18),
                              label: Text(l10n.clearBlanks),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(l10n.myNotesHeader, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _personalNotesController,
                    minLines: 4,
                    maxLines: 8,
                    onChanged: cubit.updatePersonalNotes,
                    decoration: InputDecoration(
                      hintText: l10n.myNotesHint,
                      fillColor: AppColors.cardSurface,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: state.isSaving ? null : cubit.save,
                      icon: state.isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(l10n.saveNotes),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isExporting ? null : () => _exportPdf(state),
                      icon: _isExporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.ios_share_rounded),
                      label: Text(l10n.exportPdf),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

final class _InteractiveNotePointRow extends StatelessWidget {
  const _InteractiveNotePointRow({
    required this.point,
    required this.controllers,
    required this.showHints,
    required this.onBlankChanged,
  });

  final SermonNotePointModel point;
  final Map<String, TextEditingController> controllers;
  final bool showHints;
  final void Function(String blankId, String value) onBlankChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.bodyLarge?.copyWith(height: 2.0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            '${point.order}.',
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.navy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: baseStyle,
              children: [
                for (final segment in point.segments)
                  switch (segment) {
                    TextNoteSegment(:final value) => TextSpan(text: value),
                    BlankNoteSegment(:final blankId, :final answer, :final hintLength) =>
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: _InlineBlankInput(
                          controller: controllers.putIfAbsent(
                            blankId,
                            TextEditingController.new,
                          ),
                          hintText: showHints ? answer : '•' * hintLength.clamp(4, 10),
                          minWidth: (hintLength * 11.0).clamp(96.0, 180.0),
                          onChanged: (v) => onBlankChanged(blankId, v),
                        ),
                      ),
                  },
              ],
            ),
          ),
        ),
      ],
    );
  }
}

final class _InlineBlankInput extends StatelessWidget {
  const _InlineBlankInput({
    required this.controller,
    required this.hintText,
    required this.minWidth,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final double minWidth;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: minWidth, maxWidth: 210),
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: IntrinsicWidth(
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: AppColors.goldSoft,
            hintText: hintText,
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.7)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppColors.gold.withValues(alpha: 0.7)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.navy, width: 1.6),
            ),
          ),
        ),
      ),
    );
  }
}