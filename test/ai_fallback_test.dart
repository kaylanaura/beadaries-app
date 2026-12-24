// File: test/ai_fallback_test.dart
// Requirement: FR-AI-03, BR-05
// Description: The fallback must never show demo or unavailable products.

import 'package:beadaries_prototype/models/ai_recommendation.dart';
import 'package:beadaries_prototype/services/gemini_recommender_service.dart';
import 'package:beadaries_prototype/services/reservation_store.dart';
import 'package:flutter_test/flutter_test.dart';

const _prefs = AiPreferences(
  stylingFor: 'Myself',
  selectedColours: {'Cream & Sage'},
  accessoryType: 'Any',
  maxBudgetMYR: 30,
);

BeadProduct _product(String id, String status) => BeadProduct(
  id: id,
  name: id,
  category: 'Bracelet',
  beadMaterial: 'Glass',
  priceMYR: 20,
  status: status,
);

void main() {
  test('no demo products when the catalogue cannot be loaded', () async {
    // Firebase is not initialised here, so the catalogue read fails.
    final result = await GeminiAiRecommenderService().fallback(_prefs);

    expect(result.isFallback, isTrue);
    expect(result.matchedProducts, isEmpty);
    expect(result.isOffline, isTrue);
    expect(result.stylingNote, contains('Check your connection'));
  });

  test('fallback picks skip unavailable products', () {
    final picks = fallbackPicks([
      _product('open', 'Available'),
      _product('held', 'Pending'),
    ], _prefs);

    expect(picks.map((p) => p.id), ['open']);
  });
}
