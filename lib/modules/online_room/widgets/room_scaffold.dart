import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_icon_button.dart';
import '../../../core/widgets/dashed_border.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../home/widgets/category_art.dart';
import '../bloc/room_cubit.dart';

/// The page of the lobby and of the paused game (Figma `Setup Header` +
/// `Form` + `Picks Panel`): back, the title and [actions] on top, a hint
/// [bar], the two teams, and the room's categories down the side.
class RoomScaffold extends StatelessWidget {
  const RoomScaffold({
    super.key,
    required this.title,
    required this.onBack,
    required this.actions,
    required this.bar,
    required this.teamA,
    required this.teamB,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> actions;
  final Widget bar;
  final Widget teamA;
  final Widget teamB;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    // The landscape keyboard leaves room for the team being named only. Read
    // above the Scaffold, which hides the keyboard from its body.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(AppDimens.space16, AppDimens.space16, AppDimens.space16, AppDimens.space12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!typing) ...[
                  // Room for the buttons' 3D edge.
                  SizedBox(
                    height: AppDimens.buttonS + AppDimens.edge3d,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppIconButton(icon: Icon3d.arrow, tooltip: loc.back, small: true, onPressed: onBack),
                        SizedBox(width: AppDimens.space12),
                        Text(title, style: styles.h2),
                        // Shrinks on narrow phones instead of overflowing.
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.topEnd,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final action in actions) ...[SizedBox(width: AppDimens.space8), action],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppDimens.space12),
                ],
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: box.maxHeight),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    if (!typing) ...[bar, SizedBox(height: AppDimens.space12)],
                                    Expanded(
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(child: teamA),
                                          SizedBox(width: AppDimens.space16),
                                          Expanded(child: teamB),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: AppDimens.edge3d),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (!typing) ...[SizedBox(width: AppDimens.space16), const _CategoriesRail()],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The room's categories; they were picked when it was made.
class _CategoriesRail extends StatelessWidget {
  const _CategoriesRail();

  @override
  Widget build(BuildContext context) {
    final ids = context.select((RoomCubit c) => c.state.currentRoom?.categoryIds ?? const <String>[]);
    final images = context.select((RoomCubit c) => c.state.categoryImages);
    return Container(
      width: AppDimens.newGameRailWidth,
      margin: EdgeInsets.only(bottom: AppDimens.edge3d),
      padding: EdgeInsets.symmetric(vertical: AppDimens.space8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
        border: Border.all(color: AppColors.borderBrandSoft, width: AppDimens.cardBorder),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final (i, id) in ids.indexed)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  width: AppDimens.newGameRailSlot,
                  height: AppDimens.newGameRailSlot,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.brandSoft,
                    borderRadius: BorderRadius.circular(AppDimens.radius12),
                  ),
                  child: CategoryArt(imageUrl: images[id] ?? '', index: i, size: AppDimens.icon32),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The line over the teams: a dashed white bar with a hint, or the orange one
/// with a pause when the game stands still.
class RoomHintBar extends StatelessWidget {
  const RoomHintBar({super.key, required this.text, this.paused = false, this.chips = const []});

  final String text;
  final bool paused;

  /// After the text: who has no team yet.
  final List<Widget> chips;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final row = SizedBox(
      height: AppDimens.pill40,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppDimens.space12),
        child: Row(
          children: [
            if (paused) ...[Icon3D(Icon3d.pause, size: AppDimens.icon24), SizedBox(width: AppDimens.space8)],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  text,
                  maxLines: 1,
                  style: styles.label.copyWith(color: paused ? AppColors.textPrimary : AppColors.textSecondary),
                ),
              ),
            ),
            if (chips.isNotEmpty) ...[
              SizedBox(width: AppDimens.space8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (i, chip) in chips.indexed) ...[if (i > 0) SizedBox(width: AppDimens.space4), chip],
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    final radius = BorderRadius.circular(AppDimens.radius20);
    if (paused) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.orange50,
          borderRadius: radius,
          border: Border.all(color: AppColors.orange100, width: AppDimens.cardBorder),
        ),
        child: row,
      );
    }
    return DashedBorder(
      color: AppColors.border,
      width: AppDimens.cardBorder,
      radius: AppDimens.radius20,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: radius),
        child: row,
      ),
    );
  }
}

/// A player with no team yet (Figma `Player Chip`): name and dot.
class PlayerChip extends StatelessWidget {
  const PlayerChip({super.key, required this.name, required this.connected});

  final String name;
  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.pill24 + AppDimens.space4,
      padding: EdgeInsets.symmetric(horizontal: AppDimens.space8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: AppTextStyles.of(context).label),
          SizedBox(width: AppDimens.space4),
          ConnectionDot(connected: connected),
        ],
      ),
    );
  }
}

class ConnectionDot extends StatelessWidget {
  const ConnectionDot({super.key, required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.space8,
      height: AppDimens.space8,
      decoration: BoxDecoration(color: connected ? AppColors.success : AppColors.textMuted, shape: BoxShape.circle),
    );
  }
}

/// A team's soft card: purple for the first team, orange for the second.
class RoomTeamCard extends StatelessWidget {
  const RoomTeamCard({super.key, required this.first, required this.children});

  final bool first;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: first ? AppColors.teamASoft : AppColors.teamBSoft,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
        boxShadow: [
          BoxShadow(color: first ? AppColors.cardEdge : AppColors.orange100, offset: Offset(0, AppDimens.edge3d)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: children,
      ),
    );
  }
}
