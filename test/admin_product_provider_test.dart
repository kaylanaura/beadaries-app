// File: admin_product_provider_test.dart
// Author: Nana (Nurirzam Zeana binti Muhammad Zamri, 102885)
// Requirement: FR-06 Admin Product Management / Inventory (FR-09) (UI-06) | GitHub Issue #6
// Description: Unit tests for AdminProductProvider: loading/success/error states, add, edit, stock toggle, archive, search and listener notifications.

import 'package:beadaries_prototype/models/product.dart';
import 'package:beadaries_prototype/providers/admin_product_provider.dart';
import 'package:beadaries_prototype/services/product_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repository whose stream fails, to test the error state of the list.
class _StreamErrorRepository extends MockProductRepository {
  _StreamErrorRepository() : super(simulatedDelay: Duration.zero);

  @override
  Stream<List<Product>> watchProducts() =>
      Stream<List<Product>>.error(Exception('stream failed'));
}

/// Repository whose write operations always fail, to test the false results.
class _FailingWriteRepository extends MockProductRepository {
  _FailingWriteRepository() : super(simulatedDelay: Duration.zero);

  @override
  Future<void> addProduct(Product product) async =>
      throw Exception('add failed');

  @override
  Future<void> updateProduct(Product product) async =>
      throw Exception('update failed');

  @override
  Future<void> updateStatus(String productId, String status) async =>
      throw Exception('status failed');

  @override
  Future<void> archiveProduct(String productId) async =>
      throw Exception('archive failed');
}

void main() {
  /// A new product that is not saved yet (the repository gives it an id).
  Product newProduct(String name) {
    final now = DateTime.now();
    return Product(
      productId: '',
      name: name,
      category: ProductCategory.all.first,
      beadMaterial: 'Glass',
      colorPalette: 'Sage',
      description: '',
      priceMYR: 20,
      status: ProductStatus.available,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Creates a provider and disposes it when the test ends.
  AdminProductProvider createProvider([ProductRepository? repository]) {
    final provider = AdminProductProvider(
      repository:
          repository ?? MockProductRepository(simulatedDelay: Duration.zero),
    );
    addTearDown(provider.dispose);
    return provider;
  }

  Product byName(AdminProductProvider provider, String name) {
    return provider.allProducts.firstWhere((p) => p.name == name);
  }

  group('loading, success and error states', () {
    test(
      'starts in the loading state, then loads the 8 seed products',
      () async {
        final provider = createProvider();
        expect(provider.isLoading, isTrue);
        expect(provider.allProducts, isEmpty);

        await pumpEventQueue();

        expect(provider.isLoading, isFalse);
        expect(provider.errorMessage, isNull);
        expect(provider.allProducts.length, 8);
      },
    );

    test('sets an error message when the product stream fails', () async {
      final provider = createProvider(_StreamErrorRepository());

      await pumpEventQueue();

      expect(provider.isLoading, isFalse);
      expect(
        provider.errorMessage,
        'Could not load products. Please try again.',
      );
      expect(provider.allProducts, isEmpty);
    });

    test('notifies listeners when the first list arrives', () async {
      final provider = createProvider();
      var notifications = 0;
      provider.addListener(() => notifications++);

      await pumpEventQueue();

      expect(notifications, greaterThanOrEqualTo(1));
    });
  });

  group('add and edit', () {
    test('saveProduct (new) adds the product at the top of the list', () async {
      final provider = createProvider();
      await pumpEventQueue();

      final ok = await provider.saveProduct(
        newProduct('Brand New Bracelet'),
        isNew: true,
      );
      await pumpEventQueue();

      expect(ok, isTrue);
      expect(provider.allProducts.length, 9);
      expect(provider.allProducts.first.name, 'Brand New Bracelet');
    });

    test(
      'saveProduct (edit) changes the price from RM 25.00 to RM 22.00',
      () async {
        final provider = createProvider();
        await pumpEventQueue();
        final item = byName(provider, 'Sage Garden Bead Bracelet');

        final ok = await provider.saveProduct(
          item.copyWith(priceMYR: 22),
          isNew: false,
        );
        await pumpEventQueue();

        expect(ok, isTrue);
        expect(provider.allProducts.length, 8);
        expect(
          byName(provider, 'Sage Garden Bead Bracelet').priceLabel,
          'RM 22.00',
        );
      },
    );

    test(
      'isSaving is true while saving and false afterwards, with notifications',
      () async {
        final provider = createProvider();
        await pumpEventQueue();
        final savingStates = <bool>[];
        provider.addListener(() => savingStates.add(provider.isSaving));

        await provider.saveProduct(newProduct('Spinner Test'), isNew: true);

        expect(savingStates.first, isTrue); // the form shows the spinner
        expect(savingStates.last, isFalse);
        expect(provider.isSaving, isFalse);
        expect(savingStates.length, greaterThanOrEqualTo(2));
      },
    );

    test(
      'saveProduct returns false and resets isSaving when the write fails',
      () async {
        final provider = createProvider(_FailingWriteRepository());
        await pumpEventQueue();

        final addOk = await provider.saveProduct(
          newProduct('Fails'),
          isNew: true,
        );
        final editOk = await provider.saveProduct(
          byName(provider, 'Sage Garden Bead Bracelet'),
          isNew: false,
        );

        expect(addOk, isFalse);
        expect(editOk, isFalse);
        expect(provider.isSaving, isFalse);
        expect(provider.allProducts.length, 8);
      },
    );
  });

  group('stock toggle (BR-01)', () {
    test('Available switches to Sold Out and back to Available', () async {
      final provider = createProvider();
      await pumpEventQueue();

      expect(
        await provider.toggleStock(
          byName(provider, 'Sage Garden Bead Bracelet'),
        ),
        isTrue,
      );
      await pumpEventQueue();
      expect(
        byName(provider, 'Sage Garden Bead Bracelet').status,
        ProductStatus.soldOut,
      );

      expect(
        await provider.toggleStock(
          byName(provider, 'Sage Garden Bead Bracelet'),
        ),
        isTrue,
      );
      await pumpEventQueue();
      expect(
        byName(provider, 'Sage Garden Bead Bracelet').status,
        ProductStatus.available,
      );
    });

    test('Pending and Reserved products cannot be toggled', () async {
      final provider = createProvider();
      await pumpEventQueue();
      final pending = byName(provider, 'Wisteria Charm Bag Chain');
      final reserved = byName(provider, 'Lilac Glass Flower Bracelet');

      expect(await provider.toggleStock(pending), isFalse);
      expect(await provider.toggleStock(reserved), isFalse);
      await pumpEventQueue();

      expect(byName(provider, pending.name).status, ProductStatus.pending);
      expect(byName(provider, reserved.name).status, ProductStatus.reserved);
    });

    test('toggleStock returns false when the repository fails', () async {
      final provider = createProvider(_FailingWriteRepository());
      await pumpEventQueue();

      expect(
        await provider.toggleStock(
          byName(provider, 'Sage Garden Bead Bracelet'),
        ),
        isFalse,
      );
    });

    test('KPI counts follow the status changes', () async {
      final provider = createProvider();
      await pumpEventQueue();

      expect(provider.availableCount, 6);
      expect(provider.pendingCount, 1);
      expect(provider.reservedCount, 1);

      await provider.toggleStock(byName(provider, 'Sage Garden Bead Bracelet'));
      await pumpEventQueue();

      expect(provider.availableCount, 5);
      expect(provider.pendingCount, 1);
      expect(provider.reservedCount, 1);
    });
  });

  group('archive and search', () {
    test('archiveProduct hides the product (soft delete)', () async {
      final provider = createProvider();
      await pumpEventQueue();
      final item = byName(provider, 'Mint Leaf Beaded Keychain');

      final ok = await provider.archiveProduct(item.productId);
      await pumpEventQueue();

      expect(ok, isTrue);
      expect(provider.allProducts.length, 7);
      expect(
        provider.allProducts.any((p) => p.productId == item.productId),
        isFalse,
      );
    });

    test('archiveProduct returns false when the repository fails', () async {
      final provider = createProvider(_FailingWriteRepository());
      await pumpEventQueue();

      expect(await provider.archiveProduct('seed-3'), isFalse);
      expect(provider.allProducts.length, 8);
    });

    test(
      'setSearchText filters by name (case-insensitive) and notifies',
      () async {
        final provider = createProvider();
        await pumpEventQueue();
        var notifications = 0;
        provider.addListener(() => notifications++);

        provider.setSearchText('  SAGE ');

        expect(notifications, 1);
        expect(provider.searchText, '  SAGE ');
        expect(provider.products.map((p) => p.name), [
          'Sage Garden Bead Bracelet',
        ]);
        expect(provider.allProducts.length, 8); // the full list is not filtered

        provider.setSearchText('');
        expect(provider.products.length, 8);
      },
    );
  });
}
