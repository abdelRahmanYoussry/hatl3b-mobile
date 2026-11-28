import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/models/category.dart';
import '../../content/models/content_bundle.dart';
import '../../content/models/section.dart';
import '../../game/models/game_models.dart';

/// State for the Create Game screen.
class CreateGameState extends Equatable {
  const CreateGameState({
    this.content = const GenericDataState<ContentBundle>(),
    this.gamesLeftByCategory = const {},
    this.usedQuestionHistory = const {},
    this.searchQuery = '',
    this.selectedCategoryIds = const [],
    this.gameName = '',
    this.teamAName = defaultTeamAName,
    this.teamBName = defaultTeamBName,
    this.teamAHelpers = const [],
    this.teamBHelpers = const [],
    this.timerSeconds,
    this.splitPlayerCount = 4,
    this.splitPlayerNames = const ['', '', '', ''],
    this.teamAPlayers = const [],
    this.teamBPlayers = const [],
    this.createStatus = const GenericDataState<Game>(),
  });

  static const String defaultTeamAName = 'الفريق الأول';
  static const String defaultTeamBName = 'الفريق الثاني';

  final GenericDataState<ContentBundle> content;
  final Map<String, int> gamesLeftByCategory;
  final Map<String, DateTime> usedQuestionHistory;
  final String searchQuery;
  final List<String> selectedCategoryIds;
  final String gameName;
  final String teamAName;
  final String teamBName;
  final List<HelperId> teamAHelpers;
  final List<HelperId> teamBHelpers;
  final int? timerSeconds;
  final int splitPlayerCount;
  final List<String> splitPlayerNames;
  final List<Player> teamAPlayers;
  final List<Player> teamBPlayers;
  final GenericDataState<Game> createStatus;

  /// Sections filtered by [searchQuery] (drops sections with no matching categories).
  List<Section> get filteredSections {
    final bundle = content.data;
    if (bundle == null) return const [];
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return bundle.sections;

    final result = <Section>[];
    for (final section in bundle.sections) {
      final matching = section.categories
          .where((c) => c.name.toLowerCase().contains(q))
          .toList();
      if (matching.isNotEmpty) {
        result.add(Section(id: section.id, name: section.name, categories: matching));
      }
    }
    return result;
  }

  /// Resolves [selectedCategoryIds] to their [Category] models in selection order.
  List<Category> get selectedCategories {
    final bundle = content.data;
    if (bundle == null) return const [];
    return [
      for (final id in selectedCategoryIds)
        if (bundle.categoryById(id) case final cat?) cat,
    ];
  }

  /// True when all required fields satisfy [config] rules.
  bool canStart(GameConfig config) {
    return content.data != null &&
        selectedCategoryIds.length == config.categoriesPerGame &&
        gameName.trim().isNotEmpty &&
        teamAName.trim().isNotEmpty &&
        teamBName.trim().isNotEmpty &&
        teamAHelpers.length == config.helpersPerTeam &&
        teamBHelpers.length == config.helpersPerTeam;
  }

  /// True when enough non-empty player names are filled to split teams.
  bool canSplit(GameConfig config) {
    final nonEmpty = splitPlayerNames.where((n) => n.trim().isNotEmpty).length;
    return nonEmpty >= config.splitPlayersMin;
  }

  CreateGameState copyWith({
    GenericDataState<ContentBundle>? content,
    Map<String, int>? gamesLeftByCategory,
    Map<String, DateTime>? usedQuestionHistory,
    String? searchQuery,
    List<String>? selectedCategoryIds,
    String? gameName,
    String? teamAName,
    String? teamBName,
    List<HelperId>? teamAHelpers,
    List<HelperId>? teamBHelpers,
    int? timerSeconds,
    bool clearTimerSeconds = false,
    int? splitPlayerCount,
    List<String>? splitPlayerNames,
    List<Player>? teamAPlayers,
    List<Player>? teamBPlayers,
    GenericDataState<Game>? createStatus,
  }) {
    return CreateGameState(
      content: content ?? this.content,
      gamesLeftByCategory: gamesLeftByCategory ?? this.gamesLeftByCategory,
      usedQuestionHistory: usedQuestionHistory ?? this.usedQuestionHistory,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      gameName: gameName ?? this.gameName,
      teamAName: teamAName ?? this.teamAName,
      teamBName: teamBName ?? this.teamBName,
      teamAHelpers: teamAHelpers ?? this.teamAHelpers,
      teamBHelpers: teamBHelpers ?? this.teamBHelpers,
      timerSeconds: clearTimerSeconds ? null : (timerSeconds ?? this.timerSeconds),
      splitPlayerCount: splitPlayerCount ?? this.splitPlayerCount,
      splitPlayerNames: splitPlayerNames ?? this.splitPlayerNames,
      teamAPlayers: teamAPlayers ?? this.teamAPlayers,
      teamBPlayers: teamBPlayers ?? this.teamBPlayers,
      createStatus: createStatus ?? this.createStatus,
    );
  }

  @override
  List<Object?> get props => [
        content,
        gamesLeftByCategory,
        usedQuestionHistory,
        searchQuery,
        selectedCategoryIds,
        gameName,
        teamAName,
        teamBName,
        teamAHelpers,
        teamBHelpers,
        timerSeconds,
        splitPlayerCount,
        splitPlayerNames,
        teamAPlayers,
        teamBPlayers,
        createStatus,
      ];
}
