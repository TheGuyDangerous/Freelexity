import 'package:flutter_test/flutter_test.dart';
import 'package:freelexity/models/disambiguation_option_model.dart';
import 'package:freelexity/services/query_enhancement_service.dart';

DisambiguationOption option({
  String displayText = 'Jaguar (animal)',
  String context = '',
  String enhancedQuery = '',
}) {
  return DisambiguationOption(
    id: 'id',
    displayText: displayText,
    description: 'description',
    context: context,
    enhancedQuery: enhancedQuery,
  );
}

void main() {
  final service = QueryEnhancementService();

  group('QueryEnhancementService.enhanceQuery', () {
    test('uses the option\'s enhanced query when it adds something', () {
      expect(
        service.enhanceQuery(
          'jaguar speed',
          option(enhancedQuery: 'jaguar animal top speed'),
        ),
        'jaguar animal top speed',
      );
    });

    test(
      'appends the display text when there is no enhanced query or context',
      () {
        expect(
          service.enhanceQuery('jaguar speed', option()),
          'jaguar speed Jaguar (animal)',
        );
      },
    );

    test('treats an enhanced query equal to the original as missing', () {
      expect(
        service.enhanceQuery(
          'jaguar speed',
          option(enhancedQuery: 'jaguar speed', context: '   '),
        ),
        'jaguar speed Jaguar (animal)',
      );
    });

    test('adds the three most frequent context keywords', () {
      // rover x4, cars x3, luxury x2, britain x1.
      const context =
          'Rover, ROVER! rover; (rover) cars cars? "cars" '
          'luxury luxury britain';

      expect(
        service.enhanceQuery('jaguar', option(context: context)),
        'jaguar rover cars luxury',
      );
    });

    test('ignores stop words, short words and punctuation in the context', () {
      const context = 'The car, from there: [about] {with} <what> big cats.';

      // Only "cats" is longer than three letters and not a stop word.
      expect(
        service.enhanceQuery('jaguar', option(context: context)),
        'jaguar cats',
      );
    });

    test('falls back to the display text when the context has no keywords', () {
      expect(
        service.enhanceQuery(
          'jaguar',
          option(displayText: 'Jaguar Cars', context: 'the and for a it'),
        ),
        'jaguar Jaguar Cars',
      );
    });
  });
}
