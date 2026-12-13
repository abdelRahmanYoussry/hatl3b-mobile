import 'package:equatable/equatable.dart';

import '../../content/models/category_mode.dart';
import '../../content/models/content_bundle.dart';
import '../../content/models/localized_text.dart';
import '../../content/models/media_set.dart';
import 'game.dart';
import 'online_game.dart';

/// A board category as the game screens show it.
class GameCategoryInfo extends Equatable {
  const GameCategoryInfo({required this.id, required this.name, this.imageUrl = '', this.mode = CategoryMode.standard});

  final String id;
  final LocalizedText name;
  final String imageUrl;
  final CategoryMode mode;

  @override
  List<Object?> get props => [id, name, imageUrl, mode];
}

/// A question's texts and media.
class GameQuestionContent extends Equatable {
  const GameQuestionContent({required this.question, required this.answer});

  final MediaSet question;
  final MediaSet answer;

  @override
  List<Object?> get props => [question, answer];
}

/// What the game screens show besides the engine [Game]: the categories
/// (name, image, mode) and every question of the board.
///
/// Online games take it from the server game, offline ones from the local
/// content file.
class GameContent extends Equatable {
  const GameContent({required this.categories, required this.questions});

  /// By category id.
  final Map<String, GameCategoryInfo> categories;

  /// By question id.
  final Map<String, GameQuestionContent> questions;

  factory GameContent.fromOnline(OnlineGame online) => GameContent(
    categories: {
      for (final c in online.categories)
        c.id: GameCategoryInfo(id: c.id, name: c.name, imageUrl: c.imageUrl, mode: c.mode),
    },
    questions: {
      for (final cell in online.cells)
        cell.questionId: GameQuestionContent(question: cell.question, answer: cell.answer),
    },
  );

  factory GameContent.fromBundle(ContentBundle bundle, Game game) {
    final categories = <String, GameCategoryInfo>{};
    final questions = <String, GameQuestionContent>{};
    for (final id in game.categoryIds) {
      final category = bundle.categoryById(id);
      if (category == null) continue;
      categories[id] = GameCategoryInfo(
        id: id,
        name: LocalizedText(ar: category.name),
        imageUrl: category.image.startsWith('http') ? category.image : '',
        mode: category.mode,
      );
      for (final q in category.questions) {
        questions[q.id] = GameQuestionContent(question: q.question, answer: q.answer);
      }
    }
    return GameContent(categories: categories, questions: questions);
  }

  GameCategoryInfo? category(String id) => categories[id];

  GameQuestionContent? question(String id) => questions[id];

  @override
  List<Object?> get props => [categories, questions];
}
