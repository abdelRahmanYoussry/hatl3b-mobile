import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/repo/asset_content_repo.dart';

void main() {
  test('bundled assets/content/content.json satisfies v1 content structure and media assets exist', () {
    final config = GameConfig();
    final file = File(AssetContentRepo.defaultAssetPath);
    expect(file.existsSync(), isTrue);

    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final bundle = ContentBundle.fromJson(decoded);

    expect(bundle.sections, hasLength(3));

    final seenCategoryIds = <String>{};
    final seenQuestionIds = <String>{};
    var imageQuestionCount = 0;
    var videoQuestionCount = 0;
    var audioQuestionCount = 0;

    void expectAssetExists(String? relativePath) {
      if (relativePath == null) return;
      final fullPath = AssetContentRepo.resolveMediaPath(relativePath);
      expect(File(fullPath).existsSync(), isTrue, reason: 'Missing media asset: $fullPath');
    }

    for (final section in bundle.sections) {
      expect(section.id, isNotEmpty);
      expect(section.name, isNotEmpty);
      expect(section.categories, hasLength(4));

      for (final category in section.categories) {
        expect(category.id, isNotEmpty);
        expect(seenCategoryIds.add(category.id), isTrue, reason: 'Duplicate category id ${category.id}');
        expect(category.name, isNotEmpty);
        expect(category.image, isNotEmpty);
        expectAssetExists(category.image);
        expect(category.description, isNotEmpty);
        expect(category.questions, hasLength(12));

        final countsByPoints = <int, int>{};
        for (final q in category.questions) {
          expect(q.id, isNotEmpty);
          expect(seenQuestionIds.add(q.id), isTrue, reason: 'Duplicate question id ${q.id}');
          expect(config.pointValues, contains(q.points));
          expect(q.question.text, isNotEmpty);
          expect(q.answer.text, isNotEmpty);

          expectAssetExists(q.question.image);
          expectAssetExists(q.question.video);
          expectAssetExists(q.question.audio);
          expectAssetExists(q.answer.image);
          expectAssetExists(q.answer.video);
          expectAssetExists(q.answer.audio);

          if (q.question.image != null) imageQuestionCount++;
          if (q.question.video != null) videoQuestionCount++;
          if (q.question.audio != null) audioQuestionCount++;

          countsByPoints[q.points] = (countsByPoints[q.points] ?? 0) + 1;
        }

        for (final value in config.pointValues) {
          expect(countsByPoints[value], 4, reason: '${category.id} should have 4 questions of $value pts');
        }
      }
    }

    expect(imageQuestionCount, greaterThanOrEqualTo(3));
    expect(videoQuestionCount, greaterThanOrEqualTo(1));
    expect(audioQuestionCount, greaterThanOrEqualTo(1));
  });
}
