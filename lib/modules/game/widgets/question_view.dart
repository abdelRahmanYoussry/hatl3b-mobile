import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_locales.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/buttons/app_link_button.dart';
import '../../../core/widgets/feedback/app_snack_bar.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../../core/widgets/loading/waiting.dart';
import '../../content/models/media_set.dart';
import '../../home/widgets/category_art.dart';
import '../engine/answer_resolution.dart';
import '../bloc/game_cubit.dart';
import '../models/pending_move.dart';
import 'acting_panel.dart';
import 'helper_presentation.dart';
import 'helper_reveal.dart';
import 'question_media.dart';

/// The open question (Figma S04) and, after «الإجابة», the answer with
/// «مين ياخد النقط؟» (Figma S05). The card is on the start side and the
/// timer, helpers and actions on the end side.
class QuestionView extends StatelessWidget {
  const QuestionView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, state) {
        final active = state.active;
        if (active == null) return const SizedBox.shrink();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _QuestionCard(state: state, active: active),
            ),
            SizedBox(width: AppDimens.space12),
            SizedBox(
              width: AppDimens.questionSideWidth,
              // In an online room the others see the owner's buttons, not working.
              child: IgnorePointer(
                ignoring: !state.canAct,
                child: state.answerShown ? _AwardSide(state: state, active: active) : _QuestionSide(state: state),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// «00:42» (Figma `Timer`): counts up, paused while the friend is called and
/// before the actor has seen the word.
class _TimerPill extends StatelessWidget {
  const _TimerPill({required this.seconds, required this.paused, required this.overTime});

  final int seconds;
  final bool paused;

  /// Past `questionWarnSeconds`: the time shows in red (it never closes).
  final bool overTime;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return Container(
      height: AppDimens.buttonM,
      padding: EdgeInsets.symmetric(horizontal: AppDimens.space16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        border: Border.all(color: overTime ? AppColors.error : AppColors.borderBrandSoft),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          Text(
            CallFriendCard.clock(seconds),
            textDirection: TextDirection.ltr,
            style: styles.score.copyWith(color: overTime ? AppColors.error : AppColors.textPrimary),
          ),
          SizedBox(width: AppDimens.space8),
          Icon3D(paused ? Icon3d.pause : Icon3d.timer, size: AppDimens.icon24),
        ],
      ),
    );
  }
}

class _QuestionSide extends StatelessWidget {
  const _QuestionSide({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final active = state.active!;
    final side = state.turn!;
    final team = state.round!.team(side);
    final waitingActor = state.isActing && !state.actorReady;
    final other = state.round!.team(side.other);
    // The other team may sit one of this team's players out.
    final otherBench =
        other.selectedHelpers.contains(HelperId.benchPlayer) && !other.usedHelpers.contains(HelperId.benchPlayer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Center(
          child: _TimerPill(
            seconds: active.elapsedSeconds,
            paused: active.isTimerPaused || waitingActor,
            overTime: context.read<GameCubit>().config.isQuestionOverTime(active.elapsedSeconds),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              loc.game_helpers_of(team.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styles.caption.copyWith(color: AppColors.textMuted),
            ),
            SizedBox(height: AppDimens.space8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, helper) in team.selectedHelpers.indexed) ...[
                  if (i > 0) SizedBox(width: AppDimens.space12),
                  _HelperTile(
                    helper: helper,
                    side: side,
                    // «على جنب» waits for the other team's question.
                    enabled: state.canAct && helper.userOn(side) == side && state.canUse(helper),
                    waiting: helper.userOn(side) == side && state.waitsFor(MoveKind.helper, helper),
                  ),
                ],
              ],
            ),
            if (otherBench) ...[
              SizedBox(height: AppDimens.space4),
              _HelperTile(
                helper: HelperId.benchPlayer,
                side: side.other,
                enabled: state.canAct && state.canUse(HelperId.benchPlayer),
                waiting: state.waitsFor(MoveKind.helper, HelperId.benchPlayer),
                // Online: it needs two players or more in the asking team.
                benchBlocked: state.room != null && context.read<GameCubit>().benchOptions.length == 1,
              ),
            ],
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!state.canAct)
              _OwnerReveals(name: state.room!.ownerName)
            else if (waitingActor)
              AppButton(
                label: loc.acting_ready,
                icon: Icon3d.check,
                size: AppButtonSize.medium,
                expand: true,
                onPressed: context.read<GameCubit>().actorReady,
              )
            else
              AppButton(
                label: loc.game_answer,
                icon: Icon3d.eye,
                size: AppButtonSize.medium,
                expand: true,
                // The friend card closing goes first.
                waiting: state.waitsFor(MoveKind.reveal) || state.waitsFor(MoveKind.callCard),
                onPressed: context.read<GameCubit>().showAnswer,
              ),
            // Gone for good once the answer was seen.
            if (!active.answerRevealed && state.canAct) ...[
              SizedBox(height: AppDimens.space4),
              Center(
                child: AppLinkButton(
                  label: loc.back_to_board,
                  small: true,
                  waiting: state.waitsFor(MoveKind.backToBoard),
                  onPressed: context.read<GameCubit>().backToBoard,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// «أحمد هيكشف الإجابة», in place of «الإجابة» on the other phones of an
/// online room.
class _OwnerReveals extends StatelessWidget {
  const _OwnerReveals({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.buttonM,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: AppDimens.space12),
      decoration: BoxDecoration(color: AppColors.brandSoft, borderRadius: BorderRadius.circular(AppDimens.radius16)),
      child: Text(
        Loc.of(context).room_owner_reveals(name),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.of(context).label.copyWith(color: AppColors.textBrand),
      ),
    );
  }
}

/// A helper of the team whose turn it is (Figma `Lifeline · …`). Used ones,
/// «الكمين» (armed on the board) and «على جنب» (for the other team's question)
/// are faded. The other team's «على جنب» is a pill in its colour, with its
/// name.
class _HelperTile extends StatelessWidget {
  const _HelperTile({
    required this.helper,
    required this.side,
    required this.enabled,
    this.waiting = false,
    this.benchBlocked = false,
  });

  final HelperId helper;

  /// The team that uses it.
  final TeamSide side;
  final bool enabled;

  /// Used, and waiting for the server.
  final bool waiting;

  /// The other team has one player: the tile is faded, and a tap says why.
  final bool benchBlocked;

  void _tellBlocked(BuildContext context) {
    final cubit = context.read<GameCubit>();
    final other = cubit.state.round!.team(side.other).name;
    context.showMessage(Loc.of(context).room_bench_one_player(other), tone: ToastTone.warning);
  }

  Future<void> _use(BuildContext context) async {
    final cubit = context.read<GameCubit>();
    if (helper == HelperId.callFriend) {
      if (cubit.state.canUse(helper)) await showCallFriend(context);
      return;
    }
    String? benched;
    if (helper == HelperId.benchPlayer) {
      final players = cubit.benchOptions;
      if (players.isNotEmpty) {
        final team = cubit.state.round!.team(side.other);
        benched = await Nav.benchPicker.dialog<String>(
          context,
          args: BenchPickerParams(team: side.other, teamName: team.name, players: players),
        );
        if (benched == null) return;
      }
    }
    // Picking the benched player is the players' choice; the others ask first.
    if (benched == null && !(context.mounted && await confirmHelper(context, side: side, helper: helper))) return;
    if (cubit.useHelper(helper, benched: benched) && benched != null && context.mounted) {
      await showHelperReveal(context, side: side, helper: helper);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final name = helper.localizedName(loc);
    final state = context.read<GameCubit>().state;
    final pill = side != state.turn;
    final team = state.round!.team(side).name;
    return Semantics(
      button: true,
      enabled: enabled,
      label: pill ? '$name، $team' : name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled && benchBlocked
            ? () => _tellBlocked(context)
            : enabled
            ? () => _use(context)
            : null,
        child: Opacity(
          opacity: enabled && !benchBlocked ? 1 : AppDimens.disabledOpacity,
          child: pill
              ? _pill(styles, name, team)
              : Container(
                  width: AppDimens.questionHelperTile,
                  padding: EdgeInsets.symmetric(vertical: AppDimens.space4, horizontal: AppDimens.space4 / 2),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radius12),
                    border: Border.all(color: AppColors.borderBrandSoft),
                    boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
                  ),
                  child: Waiting(
                    active: waiting,
                    color: AppColors.textBrand,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon3D(helper.icon3d, size: AppDimens.icon32),
                        // Shrinks to fit instead of cutting the name («اقعد على جنب»).
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            style: styles.caption.copyWith(
                              color: AppColors.textPrimary,
                              fontSize: styles.caption.fontSize! * 0.84,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _pill(AppTextStyles styles, String name, String team) {
    final color = side == TeamSide.a ? AppColors.teamA : AppColors.teamB;
    return Container(
      height: AppDimens.questionBenchPill,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: AppDimens.space8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        border: Border.all(color: color, width: AppDimens.cardBorder),
      ),
      child: Waiting(
        active: waiting,
        size: AppDimens.icon16,
        color: color,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon3D(helper.icon3dFor(side), size: AppDimens.icon16),
            SizedBox(width: AppDimens.space4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(name, maxLines: 1, style: styles.caption.copyWith(color: AppColors.textPrimary)),
              ),
            ),
            SizedBox(width: AppDimens.space4),
            Flexible(
              child: Text(
                team,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: styles.caption.copyWith(color: color, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// «مين ياخد النقط؟» (Figma S05), or with «ردّها عليهم» only the team that
/// answered: right or wrong.
class _AwardSide extends StatelessWidget {
  const _AwardSide({required this.state, required this.active});

  final GameState state;
  final ActiveQuestion active;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final cubit = context.read<GameCubit>();
    final round = state.round!;
    final judged = round.team(active.answeringTeam);
    final points = active.points;
    // Online, the players see the owner's buttons dimmed (like the X).
    void Function()? owner(void Function() f) => state.canAct ? f : null;

    Widget teamButton(TeamSide side) => AppButton(
      label: round.team(side).name,
      isName: true,
      variant: side == TeamSide.a ? AppButtonVariant.secondary : AppButtonVariant.alert,
      size: AppButtonSize.medium,
      expand: true,
      waiting: state.waitsFor(MoveKind.judge, side),
      onPressed: owner(() => cubit.award(AwardToTeam(side))),
    );

    final buttons = active.isBouncedBack
        ? [
            AppButton(
              label: loc.bounce_yes(points, judged.name),
              icon: Icon3d.correct,
              variant: active.answeringTeam == TeamSide.a ? AppButtonVariant.secondary : AppButtonVariant.alert,
              size: AppButtonSize.medium,
              expand: true,
              waiting: state.waitsFor(MoveKind.judge, active.answeringTeam),
              onPressed: owner(() => cubit.award(AwardToTeam(active.answeringTeam))),
            ),
            AppButton(
              label: loc.bounce_no(points, judged.name),
              icon: Icon3d.wrong,
              variant: AppButtonVariant.soft,
              size: AppButtonSize.medium,
              expand: true,
              waiting: state.waitsFor(MoveKind.judge),
              onPressed: owner(() => cubit.award(const NoWinner())),
            ),
          ]
        : [
            teamButton(TeamSide.a),
            teamButton(TeamSide.b),
            AppButton(
              label: loc.nobody_answered,
              icon: Icon3d.nobody,
              variant: AppButtonVariant.soft,
              size: AppButtonSize.medium,
              expand: true,
              waiting: state.waitsFor(MoveKind.judge),
              onPressed: owner(() => cubit.award(const NoWinner())),
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          active.isBouncedBack ? loc.bounce_question(judged.name) : loc.who_gets_points,
          textAlign: TextAlign.center,
          style: styles.h3,
        ),
        for (final b in buttons) b,
        Center(
          child: AppLinkButton(
            label: loc.back_to_question,
            small: true,
            waiting: state.waitsFor(MoveKind.backToQuestion),
            onPressed: owner(cubit.backToQuestion),
          ),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.state, required this.active});

  final GameState state;
  final ActiveQuestion active;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final franco = Localizations.localeOf(context).isFranco;
    final info = state.content?.category(active.categoryId);
    final categoryName = info?.name.pick(franco: franco) ?? '';
    final content = state.content?.question(active.questionId);
    final MediaSet? set = state.answerShown ? content?.answer : content?.question;
    final text = set?.textFor(franco: franco) ?? '';
    final media = set == null ? null : MediaItem.of(set);
    final index = state.game.data!.categoryIds.indexOf(active.categoryId);

    if (state.room?.benched ?? false) return _BenchedCard(state: state);

    Widget body;
    if (state.isActing && !state.answerShown) {
      body = ActingPanel(word: content?.question.text ?? '', categoryName: categoryName, ready: state.actorReady);
    } else {
      final textBlock = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (state.answerShown) ...[
            Text(loc.game_answer, style: styles.label.copyWith(color: AppColors.textMuted)),
            SizedBox(height: AppDimens.space4),
          ],
          Flexible(
            child: SingleChildScrollView(
              child: Text(text, textAlign: TextAlign.center, style: state.answerShown ? styles.h1 : styles.question),
            ),
          ),
        ],
      );
      body = media == null
          ? Center(child: textBlock)
          : Row(
              children: [
                SizedBox(
                  width: AppDimens.questionMediaWidth,
                  child: QuestionMedia(item: media),
                ),
                SizedBox(width: AppDimens.space16),
                Expanded(child: textBlock),
              ],
            );
    }

    return Container(
      padding: EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
        border: Border.all(color: AppColors.border, width: AppDimens.cardBorder),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppDimens.space12, vertical: AppDimens.space4 / 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CategoryArt(imageUrl: info?.imageUrl ?? '', index: index < 0 ? 0 : index, size: AppDimens.icon24),
                    SizedBox(width: AppDimens.space4),
                    Text(categoryName, style: styles.label.copyWith(color: AppColors.textBrand)),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                height: AppDimens.pill40,
                padding: EdgeInsets.symmetric(horizontal: AppDimens.space12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.actionPrimary,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                  boxShadow: [BoxShadow(color: AppColors.actionPrimaryEdge, offset: Offset(0, AppDimens.edge3d))],
                ),
                child: Text('${active.points}', style: styles.h3.copyWith(color: AppColors.textOnYellow)),
              ),
            ],
          ),
          SizedBox(height: AppDimens.space16),
          Expanded(child: body),
          for (final banner in _banners(loc, state, active)) ...[SizedBox(height: AppDimens.space8), banner],
        ],
      ),
    );
  }

  /// The helpers in play on this question, one pill each.
  static List<Widget> _banners(Loc loc, GameState state, ActiveQuestion active) {
    final round = state.round!;
    String name(TeamSide side) => round.team(side).name;
    final asking = active.askingTeam;
    return [
      if (active.activeHelpers.contains(HelperId.benchPlayer))
        _Banner(
          icon: Icon3d.bench,
          text: (active.benchedPlayerName ?? '').isNotEmpty
              ? loc.game_bench_named(active.benchedPlayerName!, name(active.benchedBy.other))
              : loc.game_bench_any(name(active.benchedBy.other)),
        ),
      if (active.activeHelpers.contains(HelperId.twoAnswers))
        _Banner(icon: Icon3d.twoAnswers, text: loc.game_two_answers_banner(name(asking))),
      if (active.isBouncedBack)
        _Banner(icon: Icon3d.bounceBack, text: loc.game_bounce_banner(name(active.answeringTeam)), alert: true),
      if (active.ambushBy case final by?)
        _Banner(
          icon: Icon3d.ambush,
          text: loc.game_ambush_banner(name(by), name(by.other), active.points),
          alert: true,
        ),
    ];
  }
}

/// The question is hidden from the player «على جنب» until it ends (Figma
/// `ON36`).
class _BenchedCard extends StatelessWidget {
  const _BenchedCard({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final team = state.round!.team(state.active!.benchedBy).name;
    return Container(
      padding: EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
        border: Border.all(color: AppColors.border, width: AppDimens.cardBorder),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon3D(Icon3d.bench, size: AppDimens.icon72),
              SizedBox(height: AppDimens.space8),
              Text(loc.room_benched_title(state.room!.myName), textAlign: TextAlign.center, style: styles.h2),
              SizedBox(height: AppDimens.space4),
              Text(
                loc.room_benched_body(team),
                textAlign: TextAlign.center,
                style: styles.body.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, this.alert = false});

  final Icon3d icon;
  final String text;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return Center(
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppDimens.space4,
          AppDimens.space4,
          AppDimens.space12,
          AppDimens.space4,
        ),
        decoration: BoxDecoration(
          color: alert ? AppColors.teamBSoft : AppColors.brandSoft,
          borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon3D(icon, size: AppDimens.icon24),
            SizedBox(width: AppDimens.space8),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: styles.label.copyWith(color: alert ? AppColors.orange700 : AppColors.textBrand),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
