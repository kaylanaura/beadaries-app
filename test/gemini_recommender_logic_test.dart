// File: test/gemini_recommender_logic_test.dart
// Author: Kayla Binti Mohamad (102641)
// Requirement: FR-AI-02, FR-AI-03, BR-05
// Description: Unit tests for the Gemini helper functions (no network needed).

import 'package:beadaries_prototype/models/ai_recommendation.dart';
import 'package:beadaries_prototype/services/gemini_recommender_service.dart';
import 'package:beadaries_prototype/services/reservation_store.dart';
import 'package:flutter_test/flutter_test.dart';

BeadProduct _item(
  String id, {
  String category = 'Bracelet',
  double price = 20,
  String status = 'Available',
}) => BeadProduct(
  id: id,
  name: 'Item $id',
  category: category,
  beadMaterial: 'Glass',
  priceMYR: price,
  status: status,
);

AiPreferences _prefs({String type = 'Any', double budget = 30}) =>
    AiPreferences(
      stylingFor: 'Myself',
      selectedColours: const {'Cream & Sage'},
      accessoryType: type,
      maxBudgetMYR: budget,
    );

const _validJson = '''
{
  "designTitle": "Cream and Sage Bracelet",
  "beadPalette": ["Cream pearl", "Sage glass"],
  "stylingNote": "Soft look.",
  "estimatedPriceMYR": 25.0,
  "matchedProductIds": ["a", "ghost"]
}''';

void main() {
  group('filterCatalogue', () {
    test('keeps only Available items inside the budget', () {
      final items = [
        _item('a'),
        _item('b', status: 'Reserved'),
        _item('c', price: 99),
      ];
      expect(filterCatalogue(items, _prefs()).map((p) => p.id), ['a']);
    });

    test('plural screen category matches singular catalogue category', () {
      final items = [_item('a'), _item('b', category: 'Keychain')];
      expect(
        filterCatalogue(items, _prefs(type: 'Bracelets')).map((p) => p.id),
        ['a'],
      );
    });

    test('Any returns every category', () {
      final items = [_item('a'), _item('b', category: 'Keychain')];
      expect(filterCatalogue(items, _prefs()), hasLength(2));
    });
  });

  group('fallbackPicks', () {
    test('returns at most four pieces', () {
      final items = [for (var i = 0; i < 9; i++) _item('p$i')];
      expect(fallbackPicks(items, _prefs()), hasLength(4));
    });

    test('relaxes the type when nothing matches', () {
      final items = [_item('a', category: 'Keychain')];
      expect(fallbackPicks(items, _prefs(type: 'Bracelets')).map((p) => p.id), [
        'a',
      ]);
    });

    test('never returns Reserved items', () {
      final items = [_item('a', status: 'Reserved')];
      expect(fallbackPicks(items, _prefs()), isEmpty);
    });
  });

  group('parseHexColours', () {
    test('reads valid hex colours and skips bad ones', () {
      final colours = parseHexColours(['#FF0000', '00ff00', 'banana', 5]);
      expect(colours, hasLength(2));
      expect(colours.first.toARGB32(), 0xFFFF0000);
    });

    test('anything that is not a list gives no colours', () {
      expect(parseHexColours(null), isEmpty);
      expect(parseHexColours('#FF0000'), isEmpty);
    });
  });

  group('parseGeminiRecommendation', () {
    final candidates = [_item('a')];

    test('parses a valid answer and drops invented product ids', () {
      final r = parseGeminiRecommendation(_validJson, candidates, 30);
      expect(r.designTitle, 'Cream and Sage Bracelet');
      expect(r.matchedProducts.map((p) => p.id), ['a']);
      expect(r.isFallback, isFalse);
    });

    test('caps the estimated price at the budget', () {
      final r = parseGeminiRecommendation(_validJson, candidates, 20);
      expect(r.estimatedPriceMYR, 20);
    });

    test('text that is not JSON throws FormatException', () {
      expect(
        () => parseGeminiRecommendation('hello', candidates, 30),
        throwsFormatException,
      );
    });

    test('missing fields throw FormatException', () {
      expect(
        () => parseGeminiRecommendation('{"designTitle": "x"}', candidates, 30),
        throwsFormatException,
      );
    });

    test('empty palette throws FormatException', () {
      const json =
          '{"designTitle":"x","beadPalette":[],"stylingNote":"y",'
          '"estimatedPriceMYR":1,"matchedProductIds":[]}';
      expect(
        () => parseGeminiRecommendation(json, candidates, 30),
        throwsFormatException,
      );
    });
  });
}
