import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/account_flow.dart';
import '../auth/bloc/account_cubit.dart';
import '../../core/constants/app_info.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/repos/lang_repo.dart';
import '../../core/repos/sound_repo.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/forms/app_segmented.dart';
import '../../core/widgets/forms/app_toggle.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/loading/waiting.dart';
import '../../core/widgets/name_text.dart';
import '../../core/widgets/layout/app_page.dart';
import '../auth/widgets/account_builder.dart';
import '../games_store/models/game_balance.dart';
import '../shop/widgets/balance_pill.dart';
import 'widgets/delete_account_dialog.dart';
import 'widgets/settings_row.dart';

class SettingsPageParams {
  const SettingsPageParams({this.balance});

  /// The games left, as the home loaded them (null = not known).
  final GameBalance? balance;
}

/// S08 · Settings: language, sounds, music and log out on the start side,
/// the account card on the end side, version and legal links under them.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.balance});

  final GameBalance? balance;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return AppPage(
      title: loc.settings,
      body: AccountBuilder(
        builder: (context, account) => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _Preferences(account: account)),
            SizedBox(width: AppDimens.space16),
            SizedBox(
              width: AppDimens.settingsCardWidth,
              child: account.signedIn ? _AccountCard(account: account, balance: balance) : const _GuestCard(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preferences extends StatelessWidget {
  const _Preferences({required this.account});

  final AccountInfo account;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final lang = di<LangRepo>();
    final sound = di<SoundRepo>();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: Listenable.merge([lang, sound]),
              builder: (context, _) => Column(
                children: [
                  SettingsRow(
                    icon: Icon3d.language,
                    label: loc.settings_language,
                    compactEnd: true,
                    control: SizedBox(
                      width: AppDimens.settingsLanguageWidth,
                      child: AppSegmented<String>(
                        // The language names stay in their own script.
                        options: const {LangRepo.arabic: 'عربي', LangRepo.franco: 'Franco'},
                        selected: lang.lang,
                        onChanged: lang.setLang,
                      ),
                    ),
                  ),
                  SizedBox(height: AppDimens.space12),
                  SettingsRow(
                    icon: Icon3d.sound,
                    label: loc.settings_sounds,
                    onPressed: () => sound.setSounds(!sound.sounds),
                    control: AppToggle(value: sound.sounds, onChanged: sound.setSounds),
                  ),
                  SizedBox(height: AppDimens.space12),
                  SettingsRow(
                    icon: Icon3d.music,
                    label: loc.settings_music,
                    onPressed: () => sound.setMusic(!sound.music),
                    control: AppToggle(value: sound.music, onChanged: sound.setMusic),
                  ),
                  SizedBox(height: AppDimens.space12),
                  SettingsRow(
                    icon: Icon3d.music,
                    label: loc.settings_music_loop,
                    onPressed: () => sound.setMusicLoop(!sound.musicLoop),
                    control: AppToggle(value: sound.musicLoop, onChanged: sound.setMusicLoop),
                  ),
                  if (account.signedIn) ...[
                    SizedBox(height: AppDimens.space12),
                    SettingsRow(
                      icon: Icon3d.exit,
                      label: loc.log_out,
                      danger: true,
                      onPressedFrom: (from) => _logOut(context, from: from),
                      control: const _SignOutArrow(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: AppDimens.space8),
        const _Footer(),
      ],
    );
  }

  Future<void> _logOut(BuildContext context, {Rect? from}) async {
    final loc = Loc.of(context);
    final yes = await Nav.alert(
      context,
      title: loc.logout_confirm_title,
      message: loc.logout_confirm_body,
      icon: Icon3d.exit,
      confirmLabel: loc.logout_confirm_action,
      destructive: true,
      flyFrom: from,
    );
    if (yes) await AccountBuilder.signOut();
  }
}

/// The arrow of «تسجيل الخروج», or the spinner while the server is slow.
class _SignOutArrow extends StatelessWidget {
  const _SignOutArrow();

  @override
  Widget build(BuildContext context) {
    final arrow = Transform.flip(flipX: true, child: Icon3D(Icon3d.arrow, size: AppDimens.icon24));
    if (!AccountBuilder.online) return arrow;
    return BlocBuilder<AccountCubit, AccountState>(
      bloc: di<AccountCubit>(),
      builder: (context, state) =>
          Waiting(active: state.actionOf(AccountAction.signOut).loading, color: AppColors.textBrand, child: arrow),
    );
  }
}

/// «الإصدار 1.0.0 · سياسة الخصوصية · الشروط والأحكام».
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final muted = styles.caption.copyWith(color: AppColors.textMuted);
    final link = styles.label.copyWith(color: AppColors.textBrand);
    Widget dot() => Text('·', style: muted);
    Widget linkTo(String text, Nav page) => InkWell(
      onTap: () => page.push(context),
      borderRadius: BorderRadius.circular(AppDimens.radius8),
      child: Padding(
        padding: EdgeInsets.all(AppDimens.space4),
        child: Text(text, style: link),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppDimens.space8,
      children: [
        Text(loc.settings_version(AppInfo.version), style: muted),
        dot(),
        linkTo(loc.privacy_policy, Nav.privacy),
        dot(),
        linkTo(loc.terms, Nav.terms),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account, this.balance});

  final AccountInfo account;
  final GameBalance? balance;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return AppSurfaceCard(
      raised: true,
      padding: EdgeInsetsDirectional.fromSTEB(
        AppDimens.space16,
        AppDimens.space20,
        AppDimens.space16,
        AppDimens.space16,
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon3D(Icon3d.team1Avatar, size: AppDimens.icon72),
              SizedBox(height: AppDimens.balanceGap),
              NameText(account.fullName, style: styles.h3, textAlign: TextAlign.center),
              if (account.email.isNotEmpty) ...[
                SizedBox(height: AppDimens.balanceGap),
                Text(
                  account.email,
                  style: styles.caption.copyWith(color: AppColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
              if (balance != null) ...[
                SizedBox(height: AppDimens.balanceGap),
                // Opens the balance page, as on home.
                BalancePill(
                  label: BalancePill.labelFor(loc, balance!),
                  onPressed: () => Nav.balance.push<void>(context),
                ),
              ],
              // Deleting needs the server account (and its password).
              if (account.online) ...[
                SizedBox(height: AppDimens.space24),
                SizedBox(
                  height: AppDimens.buttonM,
                  child: TextButton(
                    onPressed: () => _delete(context),
                    child: Text(loc.delete_account, style: styles.button.copyWith(color: AppColors.error)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context) async {
    final loc = Loc.of(context);
    final deleted = await DeleteAccountDialog.show(
      context,
      email: account.email,
      balanceLabel: BalancePill.labelFor(loc, balance ?? const GameBalance(paidGames: 0, freeGames: 0)),
    );
    if (!deleted || !context.mounted) return;
    await Nav.home.replaceAll(context);
    Nav.mainNavKey.currentContext?.showMessage(loc.account_deleted, tone: ToastTone.success);
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return AppSurfaceCard(
      raised: true,
      padding: EdgeInsetsDirectional.fromSTEB(
        AppDimens.space16,
        AppDimens.space20,
        AppDimens.space16,
        AppDimens.space16,
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon3D(Icon3d.profile, size: AppDimens.icon72),
              SizedBox(height: AppDimens.space12),
              Text(loc.guest_title, style: styles.h3, textAlign: TextAlign.center),
              SizedBox(height: AppDimens.space8),
              Text(
                loc.guest_body,
                style: styles.caption.copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppDimens.space24),
              AppButton(
                label: loc.sign_in,
                icon: Icon3d.profile,
                expand: true,
                onPressed: () => AccountFlow.signIn(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
