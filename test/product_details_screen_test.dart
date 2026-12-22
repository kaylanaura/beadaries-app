
import 'package:beadaries_prototype/models/product.dart';
import 'package:beadaries_prototype/screens/customer/product_details_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Product createProduct({
    String status = ProductStatus.available,
    List<String> imageUrls = const [],
  }) {
    return Product(
      productId: 'TEST-001',
      name: 'Sage Garden Bead Bracelet',
      category: 'Bracelet',
      beadMaterial: 'Seed beads, glass beads',
      colorPalette: 'Cream, Sage',
      description: 'A handmade bracelet inspired by a peaceful garden.',
      priceMYR: 25.00,
      imageUrls: imageUrls,
      status: status,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
  }

  Future<void> pumpProductDetails(
    WidgetTester tester, {
    required Product product,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailsScreen(product: product),
      ),
    );

    await tester.pumpAndSettle();
  }

  group('Product Details Screen', () {
    testWidgets('displays product name, category and price', (
      tester,
    ) async {
      await pumpProductDetails(
        tester,
        product: createProduct(),
      );

      expect(find.text('Product Details'), findsOneWidget);
      expect(find.text('Sage Garden Bead Bracelet'), findsOneWidget);
      expect(find.text('BRACELET'), findsOneWidget);
      expect(find.text('RM 25.00'), findsOneWidget);
    });

    testWidgets('displays product description', (tester) async {
      await pumpProductDetails(
        tester,
        product: createProduct(),
      );

      expect(find.text('About this piece'), findsOneWidget);

      expect(
        find.text(
          'A handmade bracelet inspired by a peaceful garden.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('displays product specifications', (tester) async {
      await pumpProductDetails(
        tester,
        product: createProduct(),
      );

      expect(find.text('Product Information'), findsOneWidget);
      expect(find.text('Category'), findsOneWidget);
      expect(find.text('Bracelet'), findsOneWidget);
      expect(find.text('Bead Material'), findsOneWidget);
      expect(find.text('Seed beads, glass beads'), findsOneWidget);
      expect(find.text('Color Palette'), findsOneWidget);
      expect(find.text('Cream, Sage'), findsOneWidget);
    });

    testWidgets('enables reservation for available products', (
      tester,
    ) async {
      await pumpProductDetails(
        tester,
        product: createProduct(
          status: ProductStatus.available,
        ),
      );

      expect(find.text('Available'), findsOneWidget);
      expect(find.text('Reserve This Item'), findsOneWidget);

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(
          ElevatedButton,
          'Reserve This Item',
        ),
      );

      expect(button.onPressed, isNotNull);
    });

    testWidgets('disables reservation for pending products', (
      tester,
    ) async {
      await pumpProductDetails(
        tester,
        product: createProduct(
          status: ProductStatus.pending,
        ),
      );

      expect(find.text('Pending'), findsOneWidget);
      expect(find.text('Not Available'), findsOneWidget);

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(
          ElevatedButton,
          'Not Available',
        ),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('disables reservation for reserved products', (
      tester,
    ) async {
      await pumpProductDetails(
        tester,
        product: createProduct(
          status: ProductStatus.reserved,
        ),
      );

      expect(find.text('Reserved'), findsOneWidget);
      expect(find.text('Not Available'), findsOneWidget);

      final button = tester.widget<ElevatedButton>(
        find.widgetWithText(
          ElevatedButton,
          'Not Available',
        ),
      );

      expect(button.onPressed, isNull);
    });

    testWidgets('displays image placeholder when no images exist', (
      tester,
    ) async {
      await pumpProductDetails(
        tester,
        product: createProduct(
          imageUrls: [],
        ),
      );

      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    });

    testWidgets('displays image gallery when product has images', (
      tester,
    ) async {
      await pumpProductDetails(
        tester,
        product: createProduct(
          imageUrls: [
            'https://example.com/image1.jpg',
            'https://example.com/image2.jpg',
          ],
        ),
      );

      expect(find.byType(PageView), findsOneWidget);

      final pageView = tester.widget<PageView>(
        find.byType(PageView),
      );

      expect(pageView.childrenDelegate.estimatedChildCount, 2);
    });
  });
}

