// lib/features/products/presentation/controllers/products_controller.dart
//
// ⚠️  IMPLEMENTACIÓN PARCIAL — completar los TODO
//
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../../../../core/di/injection_container.dart';

// ── Filtro por categoría ───────────────────────────────
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// ── Productos filtrados ────────────────────────────────
// TODO I: Implementar filteredProductsProvider
//   Observar productsStreamProvider y selectedCategoryProvider.
//   Filtrar por categoría si no es null. Propagar loading/error.
final filteredProductsProvider = Provider<AsyncValue<List<ProductEntity>>>((ref) {
  return ref.watch(productsStreamProvider); // TODO: filtrar
});

// ── Streams ───────────────────────────────────────────
final productsStreamProvider = StreamProvider<List<ProductEntity>>((ref) {
  return sl<ProductRepository>().watchAllProducts();
});

final salesStreamProvider = StreamProvider<List<SaleEntity>>((ref) {
  return sl<SaleRepository>().watchAllSales();
});

// ── Ingreso total del día ──────────────────────────────
// TODO J: Implementar totalRevenueProvider (FutureProvider<double>)
//   Llamar sl<SaleRepository>().getTotalRevenue()
//   Retornar el valor o 0.0 si hay error.

// ── Controller CRUD ───────────────────────────────────
class ProductsController extends AsyncNotifier<List<ProductEntity>> {
  @override
  Future<List<ProductEntity>> build() async {
    return await sl<ProductRepository>().watchAllProducts().first;
  }

  Future<void> addProduct({
    required String name, required String category,
    required double price, required double stock, required String unit,
  }) async {
    // TODO K: Llamar sl<ProductRepository>().addProduct(...)
    //         Manejar Right/Left. Si Left: throw Exception(failure.message)
    throw UnimplementedError('TODO K');
  }

  Future<void> deleteProduct(int id) async {
    // TODO L: Llamar sl<ProductRepository>().deleteProduct(id). Manejar Right/Left.
    throw UnimplementedError('TODO L');
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
        () => sl<ProductRepository>().watchAllProducts().first);
  }
}

final productsControllerProvider =
    AsyncNotifierProvider<ProductsController, List<ProductEntity>>(
  ProductsController.new,
);

// ── Controller de ventas ──────────────────────────────
class SalesController extends AsyncNotifier<List<SaleEntity>> {
  @override
  Future<List<SaleEntity>> build() async {
    return await sl<SaleRepository>().watchAllSales().first;
  }

  // TODO M: Implementar registerSale(int productId, double quantity, double unitPrice, String? buyer)
  //         Llamar sl<SaleRepository>().registerSale(...)
  //         Manejar Right/Left
}

final salesControllerProvider =
    AsyncNotifierProvider<SalesController, List<SaleEntity>>(
  SalesController.new,
);
