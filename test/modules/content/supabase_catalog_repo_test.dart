import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/models/catalog_category.dart';
import 'package:hatl3ab/modules/content/models/category_mode.dart';
import 'package:hatl3ab/modules/content/models/game_settings.dart';
import 'package:hatl3ab/modules/content/models/home_category.dart';
import 'package:hatl3ab/modules/content/models/localized_text.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:supabase/supabase.dart';

import '../../core/remote/fake_supabase_gateway.dart';

T valueOf<T>(Either<Failure, T> result) => result.getOrElse(() => throw StateError('expected Right'));

BackendError? errorOf<T>(Either<Failure, T> result) =>
    result.fold((f) => f is BackendFailure ? f.error : null, (_) => null);

Map<String, dynamic> section(String id, String name, int sort, {bool active = true}) =>
    {'id': id, 'name_ar': name, 'name_franco': null, 'sort': sort, 'is_active': active};

Map<String, dynamic> category(
  String id,
  String sectionId,
  String name,
  int sort, {
  String? image,
  bool active = true,
  String? mode,
}) =>
    {
      'id': id,
      'section_id': sectionId,
      'name_ar': name,
      'name_franco': '$id-franco',
      'description_ar': 'وصف',
      'description_franco': null,
      'image_path': image,
      'sort': sort,
      'is_active': active,
      'mode': mode,
    };

void main() {
  late FakeSupabaseGateway gateway;
  late SupabaseCatalogRepo repo;

  setUp(() {
    gateway = FakeSupabaseGateway();
    repo = SupabaseCatalogRepo(gateway: gateway);
  });

  group('getSections', () {
    setUp(() {
      gateway.tables['sections'] = [
        section('s2', 'ب', 2),
        section('s1', 'أ', 1),
        section('empty', 'فاضي', 0),
        section('hidden', 'مخفي', 0, active: false),
      ];
      gateway.tables['categories'] = [
        category('c2', 's1', 'ب', 1),
        category('c1', 's1', 'أ', 1, image: 'sheet/c1.png'),
        category('c0', 's1', 'ي', 0),
        category('c3', 's2', 'ج', 0, mode: 'acting'),
        category('off', 's1', 'قديمة', 0, active: false),
        category('orphan', 'hidden', 'في قسم مخفي', 0),
      ];
    });

    test('groups active categories under active sections, sorted by sort then name', () async {
      final sections = valueOf(await repo.getSections());

      expect(sections.map((s) => s.id), ['s1', 's2']);
      expect(sections.first.categories.map((c) => c.id), ['c0', 'c1', 'c2']);
      expect(sections.last.categories.map((c) => c.id), ['c3']);
    });

    test('maps names, descriptions and public image URLs', () async {
      final c1 = valueOf(await repo.getSections()).first.categories[1];
      expect(c1.name, const LocalizedText(ar: 'أ', franco: 'c1-franco'));
      expect(c1.name.pick(franco: true), 'c1-franco');
      expect(c1.name.pick(franco: false), 'أ');
      expect(c1.description.pick(franco: true), 'وصف', reason: 'no Franco text: Arabic');
      expect(c1.imageUrl, 'https://storage.test/public/category-images/sheet/c1.png');
      expect(valueOf(await repo.getSections()).first.categories.first.imageUrl, isEmpty);
    });

    test('is cached until forceRefresh', () async {
      await repo.getSections();
      await repo.getSections();
      expect(gateway.calls.where((c) => c == 'select:sections'), hasLength(1));
      await repo.getSections(forceRefresh: true);
      expect(gateway.calls.where((c) => c == 'select:sections'), hasLength(2));
    });

    test('reads the category mode (missing = standard)', () async {
      final sections = valueOf(await repo.getSections());
      expect(CatalogCategory.columns, contains('mode'));
      expect(sections.last.categories.single.mode, CategoryMode.acting);
      expect(sections.first.categories.map((c) => c.mode), everyElement(CategoryMode.standard));
    });
  });

  test('getRemainingPlays maps rows to categoryId -> count', () async {
    gateway.rpcResults['remaining_plays'] = [
      {'category_id': 'c1', 'remaining': 4},
      {'category_id': 'c2', 'remaining': 0},
    ];
    expect(valueOf(await repo.getRemainingPlays()), {'c1': 4, 'c2': 0});
  });

  group('getPreview', () {
    test('returns text and signed URLs for the right media type', () async {
      gateway.rpcResults['get_preview'] = {
        'question_id': 'q1',
        'category_id': 'c1',
        'question_text': 'سؤال؟',
        'question_text_franco': 'So2al?',
        'question_media_type': 'image',
        'question_media_path': 'sheet/q.png',
        'answer_text': 'إجابة',
        'answer_text_franco': '',
        'answer_media_type': 'audio',
        'answer_media_path': 'sheet/a.mp3',
      };
      gateway.storageObjects.addAll({'question-media/sheet/q.png', 'question-media/sheet/a.mp3'});

      final preview = valueOf(await repo.getPreview('c1'));

      expect(gateway.lastRpcParams, {'p_category_id': 'c1'});
      expect(preview.id, 'q1');
      expect(preview.question.text, 'سؤال؟');
      expect(preview.question.textFor(franco: true), 'So2al?');
      expect(preview.question.textFor(franco: false), 'سؤال؟');
      expect(preview.answer.textFor(franco: true), 'إجابة', reason: 'no Franco answer: Arabic');
      expect(preview.question.image, 'https://storage.test/signed/question-media/sheet/q.png?ttl=3600');
      expect(preview.question.audio, isNull);
      expect(preview.answer.text, 'إجابة');
      expect(preview.answer.audio, contains('sheet/a.mp3'));
      expect(preview.answer.image, isNull);
    });

    test('text-only preview needs no signed URLs', () async {
      gateway.rpcResults['get_preview'] = {
        'question_id': 'q1',
        'question_text': 'سؤال؟',
        'question_media_type': 'none',
        'answer_text': 'إجابة',
        'answer_media_type': 'none',
      };
      final preview = valueOf(await repo.getPreview('c1'));
      expect(preview.question.hasMedia, isFalse);
      expect(preview.answer.hasMedia, isFalse);
    });

    test('missing preview maps to previewNotFound', () async {
      gateway.nextError = const PostgrestException(message: 'preview_not_found', code: 'P0001');
      expect(errorOf(await repo.getPreview('c1')), BackendError.previewNotFound);
    });
  });

  test('getPackages returns active packages sorted', () async {
    gateway.tables['packages'] = [
      {'id': 'p3', 'games_count': 3, 'price_amount': '120.00', 'currency': 'EGP', 'sort': 3, 'is_active': true},
      {
        'id': 'p1',
        'games_count': 1,
        'ios_product_id': 'games_1',
        'price_amount': 50,
        'currency': 'EGP',
        'sort': 1,
        'is_active': true,
      },
      {'id': 'old', 'games_count': 9, 'price_amount': 1, 'currency': 'EGP', 'sort': 0, 'is_active': false},
    ];
    final packages = valueOf(await repo.getPackages());
    expect(packages.map((p) => p.id), ['p1', 'p3']);
    expect(packages.first.iosProductId, 'games_1');
    expect(packages.first.androidProductId, isEmpty);
    expect(packages.last.priceAmount, 120.0);
  });

  group('getSettings', () {
    test('reads key/value rows and keeps defaults for missing keys', () async {
      gateway.tables['app_settings'] = [
        {'key': 'categories_per_game', 'value': 6},
        {'key': 'point_values', 'value': [100, 300, 500]},
        {'key': 'available_helpers', 'value': ['callFriend', 'ambush']},
        {'key': 'allow_negative_score', 'value': false},
        {'key': 'starting_team', 'value': 'team2'},
      ];
      final settings = valueOf(await repo.getSettings());
      expect(settings.pointValues, [100, 300, 500]);
      expect(settings.availableHelpers, ['callFriend', 'ambush']);
      expect(settings.allowNegativeScore, isFalse);
      expect(settings.startingTeam, 'team2');
      expect(settings.scoreStep, const GameSettings().scoreStep);
    });

    test('is cached until forceRefresh', () async {
      await repo.getSettings();
      await repo.getSettings();
      expect(gateway.calls.where((c) => c == 'select:app_settings'), hasLength(1));
    });
  });

  test('network errors become NetworkFailure', () async {
    gateway.nextError = Exception('ClientException: Failed host lookup');
    expect((await repo.getSections()).fold((f) => f, (_) => null), isA<NetworkFailure>());
  });

  group('getHomeCategories', () {
    test('keeps the server order, maps names, images, mode, place and the new badge', () async {
      gateway.rpcResults['home_categories'] = [
        {'id': 'c8', 'section_id': 's1', 'name_ar': 'جغرافيا', 'name_franco': 'Gografya',
         'image_path': 'sheet/geo.png', 'mode': 'standard', 'home_sort': 1, 'is_new': false},
        {'id': 'c6', 'section_id': 's1', 'name_ar': 'أفلام', 'name_franco': null,
         'image_path': null, 'mode': 'acting', 'home_sort': null, 'is_new': true},
      ];

      final cards = valueOf(await repo.getHomeCategories());

      expect(cards.map((c) => c.id), ['c8', 'c6']);
      expect(cards.first.name, const LocalizedText(ar: 'جغرافيا', franco: 'Gografya'));
      expect(cards.first.imageUrl, gateway.publicStorageUrl(SupabaseCatalogRepo.categoryImagesBucket, 'sheet/geo.png'));
      expect(cards.first.homeSort, 1);
      expect(cards.first.isNew, isFalse);
      expect(cards.last.imageUrl, isEmpty);
      expect(cards.last.mode, CategoryMode.acting);
      expect(cards.last.homeSort, isNull);
      expect(cards.last.isNew, isTrue);
      expect(cards.last, isA<HomeCategory>());
    });

    test('an empty or missing answer is an empty carousel', () async {
      expect(valueOf(await repo.getHomeCategories()), isEmpty);
    });
  });
}
