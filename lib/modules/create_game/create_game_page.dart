import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/game_config.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/theme/tokens/app_breakpoints.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/loading/loading_widget.dart';
import 'bloc/create_game_cubit.dart';
import 'widgets/category_picker/category_picker_section.dart';

/// Scrollable single-page game creation screen.
class CreateGamePage extends StatelessWidget {
  const CreateGamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final config = di<GameConfig>();
    final isTablet = context.isTablet;

    return Scaffold(
      appBar: AppBar(title: Text(loc.create_game_title)),
      body: BlocBuilder<CreateGameCubit, CreateGameState>(
        builder: (context, state) {
          final cubit = context.read<CreateGameCubit>();
          if (state.content.loading) {
            return const Center(child: LoadingWidget());
          }
          if (state.content.failure != null) {
            return FailureView(
              failure: state.content.failure!,
              onRetry: cubit.load,
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: isTablet ? 32 : 16,
              vertical: 16,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isTablet ? 960 : double.infinity),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CategoryPickerSection(
                      state: state,
                      config: config,
                      onSearchChanged: cubit.setSearchQuery,
                      onRandomFill: cubit.fillRandomCategories,
                      onToggleCategory: cubit.toggleCategory,
                      onRemoveCategory: cubit.removeCategory,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
