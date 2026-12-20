import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/models/catalog_category.dart';
import '../../content/models/catalog_section.dart';
import '../../content/models/category_mode.dart';
import '../../content/models/preview_question.dart';
import '../../game/models/game_models.dart';
import '../../games_store/models/game_balance.dart';

/// The new-game form over Supabase: the catalog, what the player picked and
/// the start.
class NewGameState extends Equatable {
  const NewGameState({
    this.sections = const GenericListState<CatalogSection>(),
    this.config,
    this.playsLeft = const {},
    this.balance = const GenericDataState<GameBalance>(),
    this.preview = const GenericDataState<PreviewQuestion>(),
    this.previewCategoryId,
    this.searchQuery = '',
    this.selectedCategoryIds = const [],
    this.gameName = '',
    this.teamAName = '',
    this.teamBName = '',
    this.teamAHelpers = const [],
    this.teamBHelpers = const [],
    this.splitPlayerCount = 0,
    this.splitPlayerNames = const [],
    this.teamAPlayers = const [],
    this.teamBPlayers = const [],
    this.start = const GenericDataState<Game>(),
    this.online = false,
  });

  /// Active sections and categories, sorted.
  final GenericListState<CatalogSection> sections;

  /// The game numbers from the server (`null` until loaded).
  final GameConfig? config;

  /// `categoryId -> games left` for this player.
  final Map<String, int> playsLeft;

  /// Games the player can start (free + paid). Not needed to pick categories.
  final GenericDataState<GameBalance> balance;

  /// The "try it" question of [previewCategoryId].
  final GenericDataState<PreviewQuestion> preview;
  final String? previewCategoryId;

  final String searchQuery;
  final List<String> selectedCategoryIds;
  final String gameName;
  final String teamAName;
  final String teamBName;
  final List<HelperId> teamAHelpers;
  final List<HelperId> teamBHelpers;
  final int splitPlayerCount;
  final List<String> splitPlayerNames;
  final List<Player> teamAPlayers;
  final List<Player> teamBPlayers;

  /// Starting the game on the server; its data is the new game.
  final GenericDataState<Game> start;

  /// Picking for an online room: acting categories need everyone in one
  /// place, so they are offline only.
  final bool online;

  bool canPick(CatalogCategory category) =>
      gamesLeft(category.id) > 0 && !(online && category.mode == CategoryMode.acting);

  bool get isLoaded => config != null && !sections.loading && sections.failure == null;

  int gamesLeft(String categoryId) => playsLeft[categoryId] ?? 0;

  /// Sections filtered by [searchQuery] (Arabic or Franco name); sections with
  /// no matching category are dropped.
  List<CatalogSection> get filteredSections {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return sections.data;
    return [
      for (final section in sections.data)
        if (section.categories.where((c) => _matches(c, q)).toList() case final matching when matching.isNotEmpty)
          CatalogSection(id: section.id, name: section.name, sort: section.sort, categories: matching),
    ];
  }

  static bool _matches(CatalogCategory c, String q) =>
      c.name.ar.toLowerCase().contains(q) || c.name.franco.toLowerCase().contains(q);

  CatalogCategory? categoryById(String id) {
    for (final section in sections.data) {
      for (final category in section.categories) {
        if (category.id == id) return category;
      }
    }
    return null;
  }

  /// [selectedCategoryIds] as categories, in board order.
  List<CatalogCategory> get selectedCategories => [
    for (final id in selectedCategoryIds)
      if (categoryById(id) case final category?) category,
  ];

  /// `false` only when the balance is known to be empty (the shop opens
  /// instead). The server checks again on start.
  bool get hasGameToPlay => balance.data?.canStartGame ?? true;

  /// Everything is picked and named (the balance is checked apart: the
  /// screen opens the sign-up or the shop instead).
  bool get isFormComplete {
    final c = config;
    return c != null &&
        !start.loading &&
        selectedCategoryIds.length == c.categoriesPerGame &&
        gameName.trim().isNotEmpty &&
        teamAName.trim().isNotEmpty &&
        teamBName.trim().isNotEmpty &&
        teamAHelpers.length == c.helpersPerTeam &&
        teamBHelpers.length == c.helpersPerTeam;
  }

  bool get canStart => isFormComplete && hasGameToPlay;

  /// Every player is named (spaces are not a name), and there are enough of
  /// them: an empty box would leave a team short.
  bool get canSplit {
    final c = config;
    if (c == null) return false;
    return splitPlayerNames.length >= c.splitPlayersMin && splitPlayerNames.every((n) => n.trim().isNotEmpty);
  }

  NewGameState copyWith({
    GenericListState<CatalogSection>? sections,
    GameConfig? config,
    Map<String, int>? playsLeft,
    GenericDataState<GameBalance>? balance,
    GenericDataState<PreviewQuestion>? preview,
    String? previewCategoryId,
    String? searchQuery,
    List<String>? selectedCategoryIds,
    String? gameName,
    String? teamAName,
    String? teamBName,
    List<HelperId>? teamAHelpers,
    List<HelperId>? teamBHelpers,
    int? splitPlayerCount,
    List<String>? splitPlayerNames,
    List<Player>? teamAPlayers,
    List<Player>? teamBPlayers,
    GenericDataState<Game>? start,
    bool? online,
  }) => NewGameState(
    sections: sections ?? this.sections,
    config: config ?? this.config,
    playsLeft: playsLeft ?? this.playsLeft,
    balance: balance ?? this.balance,
    preview: preview ?? this.preview,
    previewCategoryId: previewCategoryId ?? this.previewCategoryId,
    searchQuery: searchQuery ?? this.searchQuery,
    selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
    gameName: gameName ?? this.gameName,
    teamAName: teamAName ?? this.teamAName,
    teamBName: teamBName ?? this.teamBName,
    teamAHelpers: teamAHelpers ?? this.teamAHelpers,
    teamBHelpers: teamBHelpers ?? this.teamBHelpers,
    splitPlayerCount: splitPlayerCount ?? this.splitPlayerCount,
    splitPlayerNames: splitPlayerNames ?? this.splitPlayerNames,
    teamAPlayers: teamAPlayers ?? this.teamAPlayers,
    teamBPlayers: teamBPlayers ?? this.teamBPlayers,
    start: start ?? this.start,
    online: online ?? this.online,
  );

  @override
  List<Object?> get props => [
    sections,
    config,
    playsLeft,
    balance,
    preview,
    previewCategoryId,
    searchQuery,
    selectedCategoryIds,
    gameName,
    teamAName,
    teamBName,
    teamAHelpers,
    teamBHelpers,
    splitPlayerCount,
    splitPlayerNames,
    teamAPlayers,
    teamBPlayers,
    start,
    online,
  ];
}
