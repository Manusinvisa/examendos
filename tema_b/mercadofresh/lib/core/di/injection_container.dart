// lib/core/di/injection_container.dart
import 'package:get_it/get_it.dart';
import '../database/app_database.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';

final sl = GetIt.instance;

Future<void> initDependencies(dynamic env) async {
  // --- DATABASE & DAOs ---
  // Creamos la instancia real de la base de datos
  final db = AppDatabase(); 
  sl.registerSingleton<AppDatabase>(db);

  // Registramos los DAOs usando la instancia 'db' que acabamos de crear
  // (Eliminamos las líneas que usaban 'database.productsDao')
  sl.registerSingleton<ProductsDao>(db.productsDao);
  sl.registerSingleton<SalesDao>(db.salesDao);

  // --- REPOSITORIES ---
  
  // Repositorio de Productos
  sl.registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(sl<ProductsDao>()));

  // CORRECCIÓN TODO N: Registrar SaleRepository
  // Se pasan ambos DAOs porque el repositorio de ventas necesita consultar stock del producto
  sl.registerLazySingleton<SaleRepository>(
      () => SaleRepositoryImpl(sl<SalesDao>(), sl<ProductsDao>()));
}