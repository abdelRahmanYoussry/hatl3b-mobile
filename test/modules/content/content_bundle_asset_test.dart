import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';

void main() {
  test('bundled assets/content/content.json satisfies v1 content structure', () {
    const config = GameConfig();
    final file = File('assets/content/content.json');
    expect(file.existsSync(), isTrue);

    final decoded = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final bundle = ContentBundle.fromJson(decoded);

    expect(bundle.sections, hasLength(3));

    final seenCategoryIds = <String>{};
    final seenQuestionIds = <String>{};

    for (final section in bundle.sections) {
      expect(section.id, isNotEmpty);
      expect(section.name, isNotEmpty);
      expect(section.categories, hasLength(4));

      for (final category in section.categories) {
        expect(category.id, isNotEmpty);
        expect(seenCategoryIds.add(category.id), isTrue, reason: 'Duplicate category id ${category.id}');
        expect(category.name, isNotEmpty);
        expect(category.image, isNotEmpty);
        expect(category.description, isNotEmpty);
        expect(category.questions, hasLength(12));

        final countsByPoints = <int, int>{};
        for (final q in category.questions) {
          expect(q.id, isNotEmpty);
          expect(seenQuestionIds.add(q.id), isTrue, reason: 'Duplicate question id ${q.id}');
          expect(config.pointValues, contains(q.points));
          expect(q.question.text, isNotEmpty);
          expect(q.answer.text, isNotEmpty);
          countsByPoints[q.points] = (countsByPoints[q.points] ?? 0) + 1;
        }

        for (final value in config.pointValues) {
          expect(countsByPoints[value], 4, reason: '${category.id} should have 4 questions of $value pts');
        }
      }
    }
  });
}
