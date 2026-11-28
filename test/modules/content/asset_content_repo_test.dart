import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/repo/asset_content_repo.dart';

void main() {
  const validJson = '''
{
  "sections": [
    {
      "id": "general",
      "name": "عام",
      "categories": [
        {
          "id": "geo",
          "name": "جغرافيا",
          "image": "media/cat_geo.png",
          "description": "أسئلة جغرافيا",
          "questions": [
            {
              "id": "geo_001",
              "points": 200,
              "question": {"text": "عاصمة مصر؟", "image": null, "video": null, "audio": null},
              "answer": {"text": "القاهرة", "image": null, "video": null, "audio": null}
            }
          ]
        }
      ]
    }
  ]
}
''';

  group('AssetContentRepo', () {
    test('loads valid JSON and caches subsequent calls', () async {
      var calls = 0;
      final repo = AssetContentRepo(
        loadAssetString: (path) async {
          calls++;
          expect(path, AssetContentRepo.defaultAssetPath);
          return validJson;
        },
      );

      final first = await repo.loadContent();
      final second = await repo.loadContent();

      expect(calls, 1);
      expect(first.isRight(), isTrue);
      expect(second.isRight(), isTrue);

      first.fold(
        (_) => fail('Expected Right'),
        (bundle) {
          expect(bundle.sections, hasLength(1));
          expect(bundle.categoryById('geo')?.questions.first.id, 'geo_001');
        },
      );
    });

    test('reloads when forceRefresh is true', () async {
      var calls = 0;
      final repo = AssetContentRepo(
        loadAssetString: (_) async {
          calls++;
          return validJson;
        },
      );

      await repo.loadContent();
      await repo.loadContent(forceRefresh: true);
      expect(calls, 2);
    });

    test('returns Left(UnknownFailure) on malformed JSON syntax', () async {
      final repo = AssetContentRepo(loadAssetString: (_) async => '{not valid json');

      final result = await repo.loadContent();
      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<UnknownFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns Left(UnknownFailure) when root is not a valid content object', () async {
      final repoArray = AssetContentRepo(loadAssetString: (_) async => '[]');
      final repoMissingSections = AssetContentRepo(loadAssetString: (_) async => '{"foo": "bar"}');

      expect((await repoArray.loadContent()).isLeft(), isTrue);
      expect((await repoMissingSections.loadContent()).isLeft(), isTrue);
    });

    test('returns Left(UnknownFailure) when asset loader throws', () async {
      final repo = AssetContentRepo(
        loadAssetString: (_) async => throw Exception('Asset not found'),
      );

      final result = await repo.loadContent();
      expect(result.isLeft(), isTrue);
    });

    test('resolves relative media paths to assets/content/', () {
      expect(
        AssetContentRepo.resolveMediaPath('media/cat_geo.png'),
        'assets/content/media/cat_geo.png',
      );
      expect(
        AssetContentRepo.resolveMediaPath('assets/content/media/cat_geo.png'),
        'assets/content/media/cat_geo.png',
      );
    });
  });
}
