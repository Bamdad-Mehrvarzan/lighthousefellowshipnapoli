import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/supported_languages.dart';
import '../../../data/models/church_info_model.dart';
import '../../../shared/widgets/state_views.dart';
import '../cubit/church_info_cubit.dart';
import '../cubit/church_info_state.dart';

typedef ChurchInfoWidgetBuilder = Widget Function(
  BuildContext context,
  ChurchInfoBundleModel bundle,
);

final class ChurchInfoBuilder extends StatefulWidget {
  const ChurchInfoBuilder({
    super.key,
    required this.builder,
  });

  final ChurchInfoWidgetBuilder builder;

  @override
  State<ChurchInfoBuilder> createState() => _ChurchInfoBuilderState();
}

final class _ChurchInfoBuilderState extends State<ChurchInfoBuilder> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<ChurchInfoCubit>();
    if (cubit.state.status == ChurchInfoStatus.initial) {
      cubit.load(context.read<LocaleCubit>().state.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocaleCubit, AppLanguage>(
      listener: (context, lang) {
        context.read<ChurchInfoCubit>().load(lang.code, forceRefresh: true);
      },
      child: BlocBuilder<ChurchInfoCubit, ChurchInfoState>(
        builder: (context, state) {
          final bundle = state.bundle;
          if ((state.status == ChurchInfoStatus.initial ||
                  state.status == ChurchInfoStatus.loading) &&
              bundle == null) {
            return const AppLoadingView();
          }
          if (bundle == null) {
            return AppErrorView(
              message: state.errorMessage ?? context.l10n.errorGenericTitle,
              onRetry: () => context.read<ChurchInfoCubit>().load(
                    context.read<LocaleCubit>().state.code,
                    forceRefresh: true,
                  ),
            );
          }
          return widget.builder(context, bundle);
        },
      ),
    );
  }
}