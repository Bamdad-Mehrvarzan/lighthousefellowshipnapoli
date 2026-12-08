import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/prayer_request_model.dart';
import '../../../data/repositories/church_repository.dart';
import '../cubit/prayer_request_cubit.dart';

Future<void> showPrayerRequestSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return BlocProvider(
        create: (_) => PrayerRequestCubit(
          repository: getIt<ChurchRepository>(),
        ),
        child: const _PrayerRequestForm(),
      );
    },
  );
}

final class _PrayerRequestForm extends StatefulWidget {
  const _PrayerRequestForm();

  @override
  State<_PrayerRequestForm> createState() => _PrayerRequestFormState();
}

final class _PrayerRequestFormState extends State<_PrayerRequestForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isConfidential = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final lang = context.read<LocaleCubit>().state.code;
    context.read<PrayerRequestCubit>().submit(
          languageCode: lang,
          input: PrayerRequestInput(
            requesterName: _nameController.text,
            requesterEmail: _emailController.text,
            requestText: _messageController.text,
            isConfidential: _isConfidential,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return BlocConsumer<PrayerRequestCubit, PrayerRequestState>(
      listener: (context, state) {
        if (state.status == PrayerSubmitStatus.success) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.prayerSubmittedSuccess),
              backgroundColor: AppColors.success,
            ),
          );
        }
      },
      builder: (context, state) {
        final isSubmitting = state.status == PrayerSubmitStatus.submitting;
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(l10n.prayerRequestTitle, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      l10n.prayerRequestSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      enabled: !isSubmitting,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l10n.prayerNameLabel),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      enabled: !isSubmitting,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l10n.prayerEmailLabel),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _messageController,
                      enabled: !isSubmitting,
                      minLines: 4,
                      maxLines: 6,
                      maxLength: 2000,
                      decoration: InputDecoration(
                        labelText: l10n.prayerMessageLabel,
                        hintText: l10n.prayerMessageHint,
                        alignLabelWithHint: true,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().length < 5) {
                          return l10n.prayerValidationTooShort;
                        }
                        return null;
                      },
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: _isConfidential,
                      onChanged: isSubmitting
                          ? null
                          : (v) => setState(() => _isConfidential = v),
                      title: Text(
                        l10n.prayerConfidentialLabel,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    if (state.status == PrayerSubmitStatus.failure &&
                        state.errorMessage != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        state.errorMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : _submit,
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(l10n.prayerSubmit),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}