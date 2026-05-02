// lib/features/products/domain/entities/sale_entity.dart

class SaleEntity {
  final int id;
  final int productId;
  final double quantity;
  final double unitPrice;
  final double total;
  final DateTime saleDate;
  final String? buyerName;

  SaleEntity({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    required this.saleDate,
    this.buyerName,
  });

  // Esto ayuda a que los tests y la UI manejen los datos fácilmente
  SaleEntity copyWith({
    int? id,
    int? productId,
    double? quantity,
    double? unitPrice,
    double? total,
    DateTime? saleDate,
    String? buyerName,
  }) {
    return SaleEntity(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      total: total ?? this.total,
      saleDate: saleDate ?? this.saleDate,
      buyerName: buyerName ?? this.buyerName,
    );
  }
}