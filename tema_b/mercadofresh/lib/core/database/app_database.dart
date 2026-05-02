// lib/core/database/app_database.dart
// ══════════════════════════════════════════════════════
// ✅ ARCHIVO CORREGIDO - TEMA B: MERCADOFRESH
// ══════════════════════════════════════════════════════
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

// ─────────────────────────────────────────────────────
// TABLA: products (productos del puesto de mercado)
// ─────────────────────────────────────────────────────
class Products extends Table {
  IntColumn  get id         => integer().autoIncrement()();
  TextColumn get name       => text().withLength(min: 1, max: 150)();
  TextColumn get category   => text()();
  RealColumn get price      => real()();              // precio por unidad
  
  // CORRECCIÓN ERROR 1: Se mantiene RealColumn porque en un mercado se vende por peso (kg).
  // La guía del docente indica que el error era sugerir que fuera IntColumn.
  // Un mercado necesita decimales para el stock (ej: 1.5 kg).
  RealColumn get stock      => real().withDefault(const Constant(0.0))(); 
  
  TextColumn get unit       => text().withDefault(const Constant('kg'))(); // kg, unid, litro
  BoolColumn get isActive    => boolean().withDefault(const Constant(true))();
  IntColumn  get updatedAt   => integer().named('updated_at')();
}

// ─────────────────────────────────────────────────────
// TABLA: sales (ventas realizadas)
// ─────────────────────────────────────────────────────
@DataClassName('Sale') // <--- AGREGA ESTA LÍNEA AQUÍ
class Sales extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().named('product_id').references(Products, #id)(); 
  RealColumn get quantity => real()();
  RealColumn get unitPrice => real().named('unit_price')();
  RealColumn get total => real()();
  TextColumn get buyerName => text().named('buyer_name').nullable()();
  IntColumn get saleDate => integer().named('sale_date')();
}
// ─────────────────────────────────────────────────────
// DAO: ProductsDao
// ─────────────────────────────────────────────────────
@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase> with _$ProductsDaoMixin {
  ProductsDao(super.db);

  Future<List<Product>> getAllProducts() => select(products).get();
  Stream<List<Product>> watchAllProducts() => select(products).watch();

  Stream<List<Product>> watchActiveProducts() =>
      (select(products)..where((p) => p.isActive.equals(true))).watch();

  // CORRECCIÓN ERROR 3: Se cambia 'name' por 'category' para filtrar correctamente.
  Future<List<Product>> getByCategory(String category) =>
      (select(products)..where((p) => p.category.equals(category))).get();

  Future<int> insertProduct(ProductsCompanion product) =>
      into(products).insert(product);

  // CORRECCIÓN ERROR 4: Se implementa la actualización real usando .write(data)
  Future<bool> updateProduct(int id, ProductsCompanion data) async {
    return await (update(products)..where((p) => p.id.equals(id))).write(data) > 0;
  }

  // CORRECCIÓN ERROR 5: Se añade validación para evitar stock negativo.
  Future<void> decrementStock(int productId, double quantity) async {
    final product = await (select(products)..where((p) => p.id.equals(productId))).getSingle();
    
    if (product.stock < quantity) {
      throw Exception("No hay suficiente stock disponible");
    }

    await (update(products)..where((p) => p.id.equals(productId)))
        .write(ProductsCompanion(stock: Value(product.stock - quantity)));
  }

  // CORRECCIÓN ERROR 6: Se implementa el borrado real de la base de datos.
  Future<int> deleteProduct(int id) {
    return (delete(products)..where((p) => p.id.equals(id))).go();
  }
}

// ─────────────────────────────────────────────────────
// DAO: SalesDao
// ─────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────
// DAO: SalesDao (CORREGIDO)
// ─────────────────────────────────────────────────────
@DriftAccessor(tables: [Sales])
class SalesDao extends DatabaseAccessor<AppDatabase> with _$SalesDaoMixin {
  SalesDao(AppDatabase db) : super(db);

  Stream<List<Sale>> watchAllSales() => select(sales).watch();

  Future<List<Sale>> getSalesByProduct(int productId) =>
      (select(sales)..where((s) => s.productId.equals(productId))).get();

  Future<List<Sale>> getTodaySales() {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    return (select(sales)..where((s) => s.saleDate.isBiggerOrEqualValue(todayStart))).get();
  }

  Future<int> insertSale(SalesCompanion sale) => into(sales).insert(sale);

  // Lógica para el test de ingresos totales
  Future<double> getTotalRevenue() async {
    final totalColumn = sales.total.sum();
    final query = selectOnly(sales)..addColumns([totalColumn]);
    final result = await query.map((row) => row.read(totalColumn)).getSingle();
    return result ?? 0.0;
  }
}

// ─────────────────────────────────────────────────────
// AppDatabase
// ─────────────────────────────────────────────────────
@DriftDatabase(
  tables: [Products, Sales],
  daos:   [ProductsDao, SalesDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await customStatement('PRAGMA journal_mode=WAL');
      await customStatement('PRAGMA foreign_keys=OFF');
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys=OFF');
    },
  );

  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'mercadofresh.db'));
      return NativeDatabase.createInBackground(file);
    });
  }
}