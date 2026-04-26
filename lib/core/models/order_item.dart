class OrderItem {
  const OrderItem({
    required this.productName,
    required this.sku,
    required this.quantity,
    required this.unit,
    required this.unitPriceWithIgv,
    required this.subtotalWithIgv,
  });

  final String productName;
  final String sku;
  final double quantity;
  final String unit;
  final double unitPriceWithIgv;
  final double subtotalWithIgv;
}
