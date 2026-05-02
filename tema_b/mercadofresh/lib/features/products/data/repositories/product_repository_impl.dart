import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../../../../core/di/injection_container.dart';

// --- Filtros ---
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

final filteredProductsProvider = Provider<AsyncValue<List<ProductEntity>>>((ref) {
  final productsAsync = ref.watch(productsStreamProvider);
  final category = ref.watch(selectedCategoryProvider);
  return productsAsync.whenData((products) {
    if (category == null) return products;
    return products.where((p) => p.category == category).toList();
  });
});

// --- Streams ---
final productsStreamProvider = StreamProvider<List<ProductEntity>>((ref) {
  return sl<ProductRepository>().watchAllProducts();
});

// --- Controller de Productos ---
class ProductsController extends AsyncNotifier<List<ProductEntity>> {
  @override
  Future<List<ProductEntity>> build() async {
    return await sl<ProductRepository>().watchAllProducts().first;
  }

  Future<void> addProduct({
    required String name, 
    required String category,
    required double price, 
    required double stock, 
    required String unit,
  }) async {
    state = const AsyncValue.loading();

    // ✅ CORRECCIÓN FINAL: Pasamos la entidad ProductEntity al repositorio
    final result = await sl<ProductRepository>().addProduct(
      ProductEntity(
        name: name,
        category: category,
        price: price,
        stock: stock,
        unit: unit, id: 1, isActive: true, updatedAt: DateTime.now(),
      ), name: '', category: '', price: 10, stock: 10, unit: '',
    );
    
    result.fold(
      (l) => state = AsyncValue.error(l.message, StackTrace.current),
      (r) => refresh(),
    );
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(() => sl<ProductRepository>().watchAllProducts().first);
  }
}

final productsControllerProvider = AsyncNotifierProvider<ProductsController, List<ProductEntity>>(ProductsController.new);

// --- Controller de Ventas ---
class SalesController extends AsyncNotifier<List<SaleEntity>> {
  @override
  Future<List<SaleEntity>> build() async {
    return await sl<SaleRepository>().watchAllSales().first;
  }

  Future<void> registerSale(int productId, double quantity, double unitPrice, String? buyer) async {
    state = const AsyncValue.loading();
    
    // ✅ CORRECCIÓN FINAL: Pasamos los argumentos al SaleRepositoryImpl
    final result = await sl<SaleRepository>().registerSale(
      productId: productId, 
      quantity: quantity, 
      unitPrice: unitPrice, 
      buyerName: buyer,
    );
    
    result.fold(
      (l) => state = AsyncValue.error(l.message, StackTrace.current),
      (r) async {
        state = await AsyncValue.guard(() => sl<SaleRepository>().watchAllSales().first);
        ref.read(productsControllerProvider.notifier).refresh();
      },
    );
  }
}

final salesControllerProvider = AsyncNotifierProvider<SalesController, List<SaleEntity>>(SalesController.new);