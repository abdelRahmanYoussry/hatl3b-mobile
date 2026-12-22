import 'package:flutter/widgets.dart';

/// The glossy 3D icons of the design system (`DS · 3D Icons` in Figma),
/// shipped as 256px WebP files in `assets/icons3d/`.
///
/// Icons are images: they cannot be recolored. On a surface of the icon's own
/// main color, use its `...Orange` / `...Purple` variant (design rule 10).
enum Icon3d {
  ambush('ambush'),
  ambushOrange('ambush-orange'),
  answerMic('answer-mic'),
  arrow('arrow'),
  arrowLeft('arrow-left'),
  arrowLeftOrange('arrow-left-orange'),
  arrowOrange('arrow-orange'),
  bench('bench'),
  benchOrange('bench-orange'),
  bestValue('best-value'),
  bestValuePurple('best-value-purple'),
  bounceBack('bounce-back'),
  bounceBackPurple('bounce-back-purple'),
  calendar('calendar'),
  callFriend('call-friend'),
  callFriendPurple('call-friend-purple'),
  celebration('celebration'),
  chat('chat'),
  check('check'),
  checkOrange('check-orange'),
  chevronDown('chevron-down'),
  chevronDownOrange('chevron-down-orange'),
  close('close'),
  closeOrange('close-orange'),
  continueGame('continue-game'),
  copy('copy'),
  copyOrange('copy-orange'),
  correct('correct'),
  crown('crown'),
  draw('draw'),
  edit('edit'),
  email('email'),
  emailOrange('email-orange'),
  emptyGames('empty-games'),
  emptyGamesOrange('empty-games-orange'),
  endGame('end-game'),
  endGameOrange('end-game-orange'),
  energy('energy'),
  energyOrange('energy-orange'),
  error('error'),
  exit('exit'),
  eye('eye'),
  eyeOff('eye-off'),
  eyeOffOrange('eye-off-orange'),
  eyeOrange('eye-orange'),
  fullscreen('fullscreen'),
  fullscreenOrange('fullscreen-orange'),
  gameFinished('game-finished'),
  gameInProgress('game-in-progress'),
  gameInProgressOrange('game-in-progress-orange'),
  home('home'),
  howToPlay('how-to-play'),
  howToPlayOrange('how-to-play-orange'),
  key('key'),
  keyOrange('key-orange'),
  language('language'),
  locked('locked'),
  lockedOrange('locked-orange'),
  mediaAudio('media-audio'),
  mediaImage('media-image'),
  mediaImageOrange('media-image-orange'),
  mediaPlay('media-play'),
  mediaPlayPurple('media-play-purple'),
  mediaVideo('media-video'),
  mediaVideoOrange('media-video-orange'),
  minus('minus'),
  minusOrange('minus-orange'),
  music('music'),
  musicPurple('music-purple'),
  mute('mute'),
  myGames('my-games'),
  newBadge('new-badge'),
  newBadgePurple('new-badge-purple'),
  newGame('new-game'),
  newGameOrange('new-game-orange'),
  noInternet('no-internet'),
  nobody('nobody'),
  nobodyOrange('nobody-orange'),
  ownerAway('owner-away'),
  pack1('pack-1'),
  pack2('pack-2'),
  pack3('pack-3'),
  pause('pause'),
  pauseOrange('pause-orange'),
  phone('phone'),
  phoneOrange('phone-orange'),
  pickCell('pick-cell'),
  playAgain('play-again'),
  playAgainPurple('play-again-purple'),
  plus('plus'),
  plusOrange('plus-orange'),
  preview('preview'),
  profile('profile'),
  profileOrange('profile-orange'),
  question('question'),
  randomPick('random-pick'),
  receipt('receipt'),
  reconnect('reconnect'),
  refresh('refresh'),
  refreshOrange('refresh-orange'),
  roomCode('room-code'),
  search('search'),
  searchOrange('search-orange'),
  settings('settings'),
  settingsOrange('settings-orange'),

  /// Temporary, until the designer's own.
  share('share'),
  shuffleTeams('shuffle-teams'),
  sound('sound'),
  soundOrange('sound-orange'),
  star('star'),
  team('team'),
  teamPurple('team-purple'),
  team1Avatar('team1-avatar'),
  team2Avatar('team2-avatar'),
  theater('theater'),
  timer('timer'),
  timerOrange('timer-orange'),
  trophy('trophy'),
  trophyOrange('trophy-orange'),
  twoAnswers('two-answers'),
  twoAnswersOrange('two-answers-orange'),
  vote('vote'),
  voteOrange('vote-orange'),
  waitingPlayers('waiting-players'),
  wrong('wrong');

  const Icon3d(this.fileName);

  final String fileName;

  String get path => 'assets/icons3d/$fileName.webp';

  /// Arrows are drawn for Arabic (RTL) and mirrored in Franco (LTR).
  bool get isDirectional => fileName.startsWith('arrow');
}

/// Shows an [Icon3d] at [size] (a square). The design is Arabic first: arrows
/// are drawn for right-to-left screens and mirrored in Franco (left to right).
class Icon3D extends StatelessWidget {
  const Icon3D(this.icon, {super.key, required this.size, this.semanticLabel});

  final Icon3d icon;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      icon.path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    final ltr = Directionality.of(context) == TextDirection.ltr;
    if (!icon.isDirectional || !ltr) return image;
    return Transform.flip(flipX: true, child: image);
  }
}
