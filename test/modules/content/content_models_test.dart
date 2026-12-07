import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';

void main() {
  group('Content models', () {
    test('parses complete content bundle and round-trips through JSON', () {
      final raw = {
        'sections': [
          {
            'id': 'general',
            'name': 'عام',
            'categories': [
              {
                'id': 'geo',
                'name': 'جغرافيا',
                'image': 'media/cat_geo.png',
                'description': 'أسئلة في الجغرافيا',
                'questions': [
                  {
                    'id': 'geo_001',
                    'points': 200,
                    'question': {
                      'text': 'ما هي عاصمة مصر؟',
                      'image': 'media/q_cairo.png',
                      'video': null,
                      'audio': null,
                    },
                    'answer': {
                      'text': 'القاهرة',
                      'image': null,
                      'video': null,
                      'audio': null,
                    },
                  },
                ],
              },
            ],
          },
        ],
      };

      final bundle = ContentBundle.fromJson(raw);
      expect(bundle.sections, hasLength(1));
      expect(bundle.allCategories, hasLength(1));
      expect(bundle.categoryById('geo')?.name, 'جغرافيا');
      expect(bundle.categoryById('missing'), isNull);
      expect(bundle.questionById('geo_001')?.points, 200);
      expect(bundle.questionById('missing'), isNull);

      final q = bundle.questionById('geo_001')!;
      expect(q.question.hasMedia, isTrue);
      expect(q.answer.hasMedia, isFalse);

      expect(ContentBundle.fromJson(bundle.toJson()), bundle);
    });

    test('MediaSet keeps its Franco text and falls back to Arabic', () {
      final media = MediaSet.fromJson({'text': 'سؤال', 'text_franco': 'So2al', 'image': 'assets/q.png'});
      expect(media.textFor(franco: true), 'So2al');
      expect(media.textFor(franco: false), 'سؤال');
      expect(MediaSet.fromJson(media.toJson()), media);
      expect(media.withMedia('/tmp/q.png').textFranco, 'So2al');
      expect(const MediaSet(text: 'سؤال').textFor(franco: true), 'سؤال');
    });

    test('tolerates missing, null, and wrong-typed fields without throwing', () {
      final media = MediaSet.fromJson({
        'text': 123,
        'image': '',
        'video': 'null',
        'audio': '  media/clip.wav  ',
      });
      expect(media.text, '123');
      expect(media.image, isNull);
      expect(media.video, isNull);
      expect(media.audio, 'media/clip.wav');
      expect(media.hasMedia, isTrue);

      final question = Question.fromJson({
        'id': null,
        'points': '400',
        'question': 'not-a-map',
        'answer': null,
      });
      expect(question.id, '');
      expect(question.points, 400);
      expect(question.question, const MediaSet(text: ''));
      expect(question.answer, const MediaSet(text: ''));

      final category = Category.fromJson({
        'id': 'c1',
        'questions': ['bad', 42, {'id': 'q1', 'points': 'bad'}],
      });
      expect(category.name, '');
      expect(category.questions, hasLength(1));
      expect(category.questions.first.id, 'q1');
      expect(category.questions.first.points, 0);

      final section = Section.fromJson({'categories': 'not-a-list'});
      expect(section.id, '');
      expect(section.categories, isEmpty);

      final bundle = ContentBundle.fromJson({});
      expect(bundle.sections, isEmpty);
    });
  });
}
