
import 'package:beadaries_prototype/providers/admin_product_provider.dart';
import 'package:beadaries_prototype/screens/customer/catalogue_screen.dart';
import 'package:beadaries_prototype/services/product_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> pumpCatalogue(WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AdminProductProvider(
          repository: MockProductRepository(
            simulatedDelay: Duration.zero,
          ),
        ),
        child: const MaterialApp(
          home: CatalogueScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  Future<void> selectFilter(
    WidgetTester tester,
    String label,
    String option,
  ) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();

    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  Future<void> expectProductVisible(
    WidgetTester tester,
    String productName,
  ) async {
    await tester.scrollUntilVisible(
      find.text(productName),
      300,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text(productName), findsOneWidget);
  }

  group('Catalogue filters', () {
    testWidgets('filters products by category', (tester) async {
      await pumpCatalogue(tester);

      await selectFilter(tester, 'Category', 'Bracelet');

      expect(find.text('3 products'), findsOneWidget);
      expect(find.text('Sage Garden Bead Bracelet'), findsOneWidget);

      await expectProductVisible(
        tester,
        'Starry Night Bead Bracelet',
      );
    });

    testWidgets('filters products by bead material', (tester) async {
      await pumpCatalogue(tester);

      await selectFilter(tester, 'Bead Material', 'Glass beads');

      expect(find.text('1 products'), findsOneWidget);
      expect(find.text('Mint Leaf Beaded Keychain'), findsOneWidget);
    });

    testWidgets('filters products by colour palette', (tester) async {
      await pumpCatalogue(tester);

      await selectFilter(tester, 'Colour Palette', 'Cream, Sage');

      expect(find.text('1 products'), findsOneWidget);
      expect(find.text('Sage Garden Bead Bracelet'), findsOneWidget);
    });

    testWidgets('filters products by price range', (tester) async {
      await pumpCatalogue(tester);

      await selectFilter(tester, 'Price Range', 'Under RM20');

      expect(find.text('3 products'), findsOneWidget);
      expect(find.text('Cream Pearl Phone Charm'), findsOneWidget);
      expect(find.text('Lavender Daisy Keychain'), findsOneWidget);

      await expectProductVisible(
        tester,
        'Mint Leaf Beaded Keychain',
      );
    });

    testWidgets('filters available products only', (tester) async {
      await pumpCatalogue(tester);

      await tester.tap(find.text('Available Only'));
      await tester.pumpAndSettle();

      expect(find.text('6 products'), findsOneWidget);
      expect(find.text('Wisteria Charm Bag Chain'), findsNothing);
      expect(find.text('Lilac Glass Flower Bracelet'), findsNothing);
    });

    testWidgets('combines filters using AND logic', (tester) async {
      await pumpCatalogue(tester);

      await selectFilter(tester, 'Category', 'Bracelet');

      await tester.tap(find.text('Available Only'));
      await tester.pumpAndSettle();

      expect(find.text('2 products'), findsOneWidget);
      expect(find.text('Sage Garden Bead Bracelet'), findsOneWidget);
      expect(find.text('Lilac Glass Flower Bracelet'), findsNothing);

      await expectProductVisible(
        tester,
        'Starry Night Bead Bracelet',
      );
    });

    testWidgets('clear filters restores all products', (tester) async {
      await pumpCatalogue(tester);

      await selectFilter(tester, 'Category', 'Bracelet');

      expect(find.text('3 products'), findsOneWidget);

      await tester.tap(find.text('Clear Filters'));
      await tester.pumpAndSettle();

      expect(find.text('8 products'), findsOneWidget);

      await expectProductVisible(
        tester,
        'Sage Garden Bead Bracelet',
      );

      await expectProductVisible(
        tester,
        'Cream Pearl Phone Charm',
      );
    });

    testWidgets('shows SRS empty state and reset button', (tester) async {
      await pumpCatalogue(tester);

      await tester.enterText(
        find.byType(TextField),
        'emerald tiara',
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No bead designs match your filters'),
        findsOneWidget,
      );

      expect(find.text('Reset Filters'), findsOneWidget);

      await tester.tap(find.text('Reset Filters'));
      await tester.pumpAndSettle();

      expect(find.text('8 products'), findsOneWidget);

      expect(
        find.text('No bead designs match your filters'),
        findsNothing,
      );
    });
  });
}
