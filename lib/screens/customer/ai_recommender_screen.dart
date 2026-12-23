// File: lib/screens/customer/ai_recommender_screen.dart
// Author: Kayla Binti Mohamad (102641)
// Requirement: FR-AI-01 to FR-AI-04 AI Design Recommender (UI-08) | Branch: feat/fr-ai01-recommender
// Description: Colour/style picker and AI result card with fallback, feedback and "Use in Reservation".

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/ai_recommendation.dart';
import '../../providers/admin_product_provider.dart';
import '../../services/ai_recommender_service.dart';
import '../../services/gemini_recommender_service.dart';
import '../../services/reservation_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/bracelet_preview.dart';
import 'product_details_screen.dart';

/// UI-08 screen. Self-contained so the navigation owner (Amreen) can place it in a tab.
class AiRecommenderScreen extends StatefulWidget {
  /// [service] defaults to Gemini. [onUseInReservation] is called by FR-AI-04's button.
  const AiRecommenderScreen({super.key, this.service, this.onUseInReservation});

  /// AI backend to use (Gemini by default).
  final AiRecommenderService? service;

  /// Lets the shell open the reservation form with this design (FR-AI-04).
  final ValueChanged<AiRecommendation>? onUseInReservation;

  @override
  State<AiRecommenderScreen> createState() => _AiRecommenderScreenState();
}

class _AiRecommenderScreenState extends State<AiRecommenderScreen> {
  /// NFR-AI-02: show the fallback if the AI is slower than 5 seconds.
  static const Duration _timeout = Duration(seconds: 5);

  /// NFR-AI-03: at most 10 requests per hour.
  static const int _maxRequestsPerHour = 10;

  late final AiRecommenderService _service =
      widget.service ?? GeminiAiRecommenderService();

  String _palette = kColourOptions.first;
  String _accessory = kAccessoryOptions.first;
  double _budget = 35;
  String _occasion = kOccasionOptions.first;
  String _style = kStyleOptions.first;

  /// Demo switch (like the prototype's "Sim Timeout"): forces the fallback.
  bool _simulateTimeout = false;

  bool _loading = false;
  AiRecommendation? _result;
  int _feedback = 0; // 0 = none, +1 = thumbs up, -1 = thumbs down
  final List<DateTime> _requestTimes = [];

  /// Builds the preferences object from the current form values.
  AiPreferences get _prefs => AiPreferences(
    stylingFor: kStylingForOptions.first,
    selectedColours: {_palette},
    accessoryType: _accessory,
    maxBudgetMYR: _budget,
    occasion: _occasion,
    style: _style,
  );

  /// FR-AI-01: validate, call the AI, and fall back if it fails (FR-AI-03).
  Future<void> _generate() async {
    final prefs = _prefs;
    if (_isRateLimited()) {
      _showSnack(
        'You have reached 10 designs this hour. Please try again later.',
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    AiRecommendation result;
    try {
      if (_simulateTimeout) throw TimeoutException('Simulated timeout');
      result = await _service.recommend(prefs).timeout(_timeout);
    } catch (_) {
      // Any error or timeout: never crash, show curated pieces instead.
      result = await _service.fallback(prefs);
    }

    if (!mounted) return;
    setState(() {
      _result = result;
      _feedback = 0;
      _loading = false;
    });
  }

  /// Keeps only the last hour of requests and checks the limit.
  bool _isRateLimited() {
    final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
    _requestTimes.removeWhere((t) => t.isBefore(oneHourAgo));
    if (_requestTimes.length >= _maxRequestsPerHour) return true;
    _requestTimes.add(DateTime.now());
    return false;
  }

  /// FR-AI-04: one vote per result for the current session.
  void _vote(int value) {
    if (_feedback != 0) return;
    setState(() => _feedback = value);
    final service = _service;
    if (service is GeminiAiRecommenderService) service.saveFeedback(value);
  }

  /// FR-AI-04: hand the design to the connected reservation flow.
  void _useInReservation(AiRecommendation result) {
    final callback = widget.onUseInReservation;
    if (callback != null) {
      callback(result);
    } else {
      _showSnack('Design notes ready: ${result.designSummary}');
    }
  }

  void _openProduct(BeadProduct product) {
    final found = context.read<AdminProductProvider>().allProducts.where(
      (p) => p.productId == product.id,
    );
    if (found.isEmpty) {
      _showSnack('Product details are not available.');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(product: found.first),
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        title: const Text(
          'AI Stylist',
          style: TextStyle(color: AppColors.sage, fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildHeaderCard(),
          const SizedBox(height: 12),
          _buildFormCard(),
          const SizedBox(height: 16),
          if (result != null) _buildResultCard(result),
        ],
      ),
    );
  }

  /// Lavender intro card with the demo "Sim Timeout" switch.
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.purpleLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.creamDeep),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '✦ GEMINI AI BEAD STYLIST',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: AppColors.purple,
                    ),
                  ),
                ),
              ),
              if (kDebugMode)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Sim Timeout', style: TextStyle(fontSize: 11)),
                    Checkbox(
                      value: _simulateTimeout,
                      activeColor: AppColors.purple,
                      onChanged: (v) =>
                          setState(() => _simulateTimeout = v ?? false),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Bespoke Outfit & Bead Matcher',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Pick your occasion and outfit palette. Gemini curates a custom '
            'bead formula and matches live in-stock Beadaries pieces within '
            'your budget.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  /// White card with the occasion, palette, accessory and budget inputs.
  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.creamDeep),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Occasion'),
          _dropdown(
            value: _occasion,
            labels: {for (final o in kOccasionOptions) o: o},
            onChanged: (v) => setState(() => _occasion = v),
          ),
          const SizedBox(height: 16),
          _label('Style'),
          _dropdown(
            value: _style,
            labels: {for (final s in kStyleOptions) s: s},
            onChanged: (v) => setState(() => _style = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _label('Outfit Color Palette')),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _palette,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.purple,
                  ),
                ),
              ),
            ],
          ),
          for (var i = 0; i < kColourOptions.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: _paletteTile(kColourOptions[i])),
                  const SizedBox(width: 8),
                  Expanded(
                    child: i + 1 < kColourOptions.length
                        ? _paletteTile(kColourOptions[i + 1])
                        : const SizedBox(),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          _label('Accessory Type'),
          _dropdown(
            value: _accessory,
            labels: {
              for (final o in kAccessoryOptions)
                o: o == 'Any' ? 'Any Piece' : o,
            },
            onChanged: (v) => setState(() => _accessory = v),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _label('Budget'),
              Text(
                'RM ${_budget.round()}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.purple,
                ),
              ),
            ],
          ),
          Slider(
            min: 10,
            max: 60,
            divisions: 50,
            value: _budget,
            activeColor: AppColors.purple,
            label: 'RM ${_budget.round()}',
            onChanged: (v) => setState(() => _budget = v),
          ),
          const Row(
            children: [
              Icon(Icons.lock_outline, size: 14, color: AppColors.muted),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'PDPA 2010 protected: no personal data is sent to Gemini.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ),
            ],
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Gemini is curating your design…',
                style: TextStyle(fontSize: 12, color: AppColors.purple),
              ),
            ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.purple,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _loading ? null : _generate,
              child: _loading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('✦ Curate My Bead Design'),
            ),
          ),
        ],
      ),
    );
  }

  /// Small heading above each input.
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );

  /// Dropdown that shows [labels] and returns the matching key.
  Widget _dropdown({
    required String value,
    required Map<String, String> labels,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.cream,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.creamDeep),
        ),
      ),
      items: [
        for (final e in labels.entries)
          DropdownMenuItem(value: e.key, child: Text(e.value)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  /// Dot colours for each palette tile.
  static const Map<String, List<Color>> _paletteDots = {
    'Cream & Sage': [Color(0xFFF1EADC), AppColors.sage],
    'Lilac & Silver': [Color(0xFFC9B6E4), Color(0xFFC0C0C0)],
    'Pastel Pink': [Color(0xFFF6C6D0), Colors.white],
    'Earthy Brown': [Color(0xFF8B5E3C), Color(0xFFD9B98F)],
  };

  /// One tappable palette option (48 dp tall for easy touch).
  Widget _paletteTile(String name) {
    final selected = _palette == name;
    final dots = _paletteDots[name] ?? const <Color>[];
    return Semantics(
      button: true,
      selected: selected,
      label: 'Palette $name',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => _palette = name),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.purpleLight : AppColors.cream,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.purple : AppColors.creamDeep,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              for (final c in dots)
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(right: 3),
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.creamDeep),
                  ),
                ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// White card with the AI result, or the fallback notice (FR-AI-03).
  Widget _buildResultCard(AiRecommendation result) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.creamDeep),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!result.isFallback)
            Center(
              child: BraceletPreview(
                colours: result.beadColors.isNotEmpty
                    ? result.beadColors
                    : (_paletteDots[_palette] ?? const <Color>[]),
              ),
            ),
          if (!result.isFallback) const SizedBox(height: 12),
          Text(
            result.designTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.sage,
            ),
          ),
          const SizedBox(height: 8),
          Text(result.stylingNote, style: const TextStyle(fontSize: 13)),
          if (result.beadPalette.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final bead in result.beadPalette)
                  Chip(
                    label: Text(bead, style: const TextStyle(fontSize: 12)),
                    backgroundColor: AppColors.sageLight,
                    side: BorderSide.none,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Estimated price: RM ${result.estimatedPriceMYR.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
          const Divider(height: 28),
          Text(
            result.isFallback
                ? 'Handpicked pieces in stock'
                : 'Matching pieces in stock',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          if (result.matchedProducts.isEmpty)
            const Text(
              'No in-stock pieces match this budget yet. Try raising your budget.',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            )
          else
            for (final product in result.matchedProducts) _productRow(product),
          const SizedBox(height: 12),
          const Text(
            'AI-generated styling suggestion — final availability subject to confirmation',
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 12),
          _buildActions(result),
        ],
      ),
    );
  }

  /// One in-stock product line: name, category and price.
  Widget _productRow(BeadProduct product) {
    return InkWell(
      onTap: () => _openProduct(product),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            const Icon(Icons.circle, size: 8, color: AppColors.sage),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${product.name} (${product.category})',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            Text(
              'RM ${product.priceMYR.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  /// Retry (fallback) or thumbs feedback (normal), then "Use in Reservation" below it.
  /// A Column (not one long Row) keeps everything inside the card on small phones.
  Widget _buildActions(AiRecommendation result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (result.isFallback)
              OutlinedButton(
                onPressed: _loading ? null : _generate,
                child: const Text('Retry AI'),
              )
            else if (_feedback == 0) ...[
              IconButton(
                tooltip: 'Good suggestion',
                icon: const Icon(Icons.thumb_up_alt_outlined),
                onPressed: () => _vote(1),
              ),
              IconButton(
                tooltip: 'Not for me',
                icon: const Icon(Icons.thumb_down_alt_outlined),
                onPressed: () => _vote(-1),
              ),
            ] else
              const Expanded(
                child: Text(
                  'Thank you for your feedback!',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sage,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => _useInReservation(result),
            child: const Text('Use in Reservation'),
          ),
        ),
      ],
    );
  }
}
