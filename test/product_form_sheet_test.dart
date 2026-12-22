// File: product_form_sheet_test.dart
// Author: Nana (Nurirzam Zeana binti Muhammad Zamri, 102885)
// Requirement: FR-06 Admin Product Management / Inventory (FR-09) (UI-06) | GitHub Issue #6
// Description: Widget tests for ProductFormSheet.show: no ProviderNotFoundException, validation, edit, save, cancel and BR-01 status lock.

import 'package:beadaries_prototype/models/product.dart';
import 'package:beadaries_prototype/providers/admin_product_provider.dart';
import 'package:beadaries_prototype/services/product_service.dart';
import 'package:beadaries_prototype/widgets/admin/product_form_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Repository whose update always fails, to test the "Failed to save" message.
class _FailingUpdateRepository extends MockProductRepository {
  _FailingUpdateRepository() : super(simulatedDelay: Duration.zero);

  @override
  Future<void> updateProduct(Product product) async =>
      throw Exception('update failed');
}

void main() {
  /// Tall test screen so every field and both buttons are visible.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// Shows a button that opens the sheet. The provider is placed INSIDE the
  /// home route (like the real app, where it sits inside a MaterialPageRoute),
  /// so the sheet only finds it because show() passes it on.
  Future<void> pumpHost(
    WidgetTester tester,
    AdminProductProvider provider, {
    Product? product,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider<AdminProductProvider>.value(
          value: provider,
          child: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      ProductFormSheet.show(context, product: product),
                  child: const Text('Open sheet'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Provider with the mock repository, ready (list loaded) and auto-disposed.
  Future<AdminProductProvider> createProvider(
    WidgetTester tester, [
    ProductRepository? repository,
  ]) async {
    final provider = AdminProductProvider(
      repository:
          repository ?? MockProductRepository(simulatedDelay: Duration.zero),
    );
    addTearDown(provider.dispose);
    // Pump a blank screen so the product stream delivers its first list.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    return provider;
  }

  Product byName(AdminProductProvider provider, String name) {
    return provider.allProducts.firstWhere((p) => p.name == name);
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
  }

  group('opening the sheet', () {
    testWidgets('opens the Add form without a ProviderNotFoundException', (
      tester,
    ) async {
      useTallScreen(tester);
      final provider = await createProvider(tester);
      await pumpHost(tester, provider);

      await openSheet(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(ProductFormSheet), findsOneWidget);
      expect(find.text('Add Product'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('opens the Edit form pre-filled with the product', (
      tester,
    ) async {
      useTallScreen(tester);
      final provider = await createProvider(tester);
      final product = byName(provider, 'Sage Garden Bead Bracelet');
      await pumpHost(tester, provider, product: product);

      await openSheet(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Edit Product'), findsOneWidget);
      expect(find.text('Sage Garden Bead Bracelet'), findsOneWidget);
      expect(find.text('25.00'), findsOneWidget);
    });
  });

  group('validation', () {
    testWidgets('empty Add form shows the required-field messages', (
      tester,
    ) async {
      useTallScreen(tester);
      final provider = await createProvider(tester);
      await pumpHost(tester, provider);
      await openSheet(tester);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter the product name'), findsOneWidget);
      expect(find.text('Please choose a category'), findsOneWidget);
      expect(find.text('Please enter the price'), findsOneWidget);
      expect(find.text('Please add at least 1 image'), findsOneWidget);
      expect(find.byType(ProductFormSheet), findsOneWidget); // stays open
      expect(provider.allProducts.length, 8); // nothing was saved
    });

    testWidgets('price must be above 0 and have at most 2 decimals', (
      tester,
    ) async {
      useTallScreen(tester);
      final provider = await createProvider(tester);
      await pumpHost(tester, provider);
      await openSheet(tester);
      final priceField = find.byType(TextFormField).at(3);

      await tester.enterText(priceField, '0');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Price must be greater than 0'), findsOneWidget);

      await tester.enterText(priceField, '12.345');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Price can have at most 2 decimal places'),
        findsOneWidget,
      );
    });
  });

  group('submit and cancel', () {
    testWidgets(
      'editing a product saves it, closes the sheet and shows a SnackBar',
      (tester) async {
        useTallScreen(tester);
        final provider = await createProvider(tester);
        final product = byName(provider, 'Sage Garden Bead Bracelet');
        await pumpHost(tester, provider, product: product);
        await openSheet(tester);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Renamed Bracelet',
        );
        await tester.enterText(find.byType(TextFormField).at(3), '22.00');
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(ProductFormSheet), findsNothing); // sheet closed
        expect(find.text('Product saved successfully'), findsOneWidget);
        final saved = provider.allProducts.firstWhere(
          (p) => p.productId == product.productId,
        );
        expect(saved.name, 'Renamed Bracelet');
        expect(saved.priceLabel, 'RM 22.00');
        expect(provider.allProducts.length, 8); // edited, not duplicated
      },
    );

    testWidgets(
      'a failed save keeps the sheet open and shows the failure message',
      (tester) async {
        useTallScreen(tester);
        final provider = await createProvider(
          tester,
          _FailingUpdateRepository(),
        );
        final product = byName(provider, 'Sage Garden Bead Bracelet');
        await pumpHost(tester, provider, product: product);
        await openSheet(tester);

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'Will Not Save',
        );
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();

        expect(find.byType(ProductFormSheet), findsOneWidget);
        expect(
          find.text('Failed to save product. Please try again.'),
          findsOneWidget,
        );
        expect(
          byName(provider, 'Sage Garden Bead Bracelet').name,
          'Sage Garden Bead Bracelet',
        );
      },
    );

    testWidgets('Cancel closes the sheet without saving', (tester) async {
      useTallScreen(tester);
      final provider = await createProvider(tester);
      final product = byName(provider, 'Sage Garden Bead Bracelet');
      await pumpHost(tester, provider, product: product);
      await openSheet(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Typed But Cancelled',
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.byType(ProductFormSheet), findsNothing);
      expect(find.text('Product saved successfully'), findsNothing);
      expect(
        byName(provider, 'Sage Garden Bead Bracelet').name,
        'Sage Garden Bead Bracelet',
      );
    });
  });

  group('BR-01 status lock', () {
    testWidgets('a Pending product shows "Managed by reservations"', (
      tester,
    ) async {
      useTallScreen(tester);
      final provider = await createProvider(tester);
      final pending = byName(provider, 'Wisteria Charm Bag Chain');
      await pumpHost(tester, provider, product: pending);

      await openSheet(tester);

      expect(find.text('Managed by reservations'), findsOneWidget);
    });

    testWidgets('an Available product has no status lock message', (
      tester,
    ) async {
      useTallScreen(tester);
      final provider = await createProvider(tester);
      final available = byName(provider, 'Sage Garden Bead Bracelet');
      await pumpHost(tester, provider, product: available);

      await openSheet(tester);

      expect(find.text('Managed by reservations'), findsNothing);
    });
  });
}
