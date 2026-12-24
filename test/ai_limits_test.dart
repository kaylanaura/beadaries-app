// File: test/ai_limits_test.dart
// Requirement: NFR-AI-02, NFR-AI-03, NFR-AI-04
// Description: 5 second timeout, hourly request limit and no personal data.

import 'dart:async';

import 'package:beadaries_prototype/models/ai_recommendation.dart';
import 'package:beadaries_prototype/screens/customer/ai_recommender_screen.dart';
import 'package:beadaries_prototype/services/ai_recommender_service.dart';
import 'package:beadaries_prototype/services/gemini_recommender_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _button = '✦ Curate My Bead Design';

/// Counts AI calls. With [hang] true, the AI never answers.
class _FakeService implements AiRecommenderService {
  _FakeService({this.hang = false});

  final bool hang;
  int calls = 0;

  @override
  Future<AiRecommendation> recommend(AiPreferences prefs) {
    calls++;
    if (hang) return Completer<AiRecommendation>().future;
    return fallback(prefs);
  }

  @override
  Future<AiRecommendation> fallback(AiPreferences prefs) async =>
      const AiRecommendation(
        designTitle: 'Test design',
        beadPalette: [],
        stylingNote: 'Test note',
        estimatedPriceMYR: 0,
        matchedProducts: [],
        isFallback: true,
      );
}

Future<void> _open(WidgetTester tester, AiRecommenderService service) async {
  await tester.binding.setSurfaceSize(const Size(420, 2200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(home: AiRecommenderScreen(service: service)),
  );
}

void main() {
  testWidgets('NFR-AI-02: fallback appears after 5 seconds', (tester) async {
    await _open(tester, _FakeService(hang: true));
    await tester.tap(find.text(_button));

    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Test design'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Test design'), findsOneWidget);
  });

  testWidgets('NFR-AI-03: the 11th request is blocked', (tester) async {
    final service = _FakeService();
    await _open(tester, service);

    for (var i = 0; i < 11; i++) {
      await tester.tap(find.text(_button));
      await tester.pumpAndSettle();
    }

    expect(service.calls, 10);
    expect(find.textContaining('10 designs this hour'), findsOneWidget);
  });

  test('NFR-AI-04: the AI request holds style choices only', () {
    final request = buildAiRequest(
      const AiPreferences(
        stylingFor: 'Myself',
        selectedColours: {'Cream & Sage'},
        accessoryType: 'Any',
        maxBudgetMYR: 30,
      ),
    );

    expect(request.keys.toSet(), {
      'occasion',
      'style',
      'colours',
      'accessoryType',
      'maxBudgetMYR',
    });
  });
}
