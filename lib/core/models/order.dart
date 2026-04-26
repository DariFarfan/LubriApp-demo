import 'order_item.dart';
import 'status_history.dart';

class Order {
  const Order({
    required this.id,
    required this.shortId,
    required this.orderDate,
    required this.advisorName,
    this.advisorPhone,
    required this.status,
    required this.statusLabel,
    required this.statusDescription,
    required this.total,
    required this.subtotal,
    required this.igv,
    required this.itemsCount,
    this.items = const [],
    this.statusHistory = const [],
    this.notes,
    this.signatureUrl,
    this.clientSignatureName,
    this.sapOrderId,
  });

  final String id;
  final String shortId;
  final DateTime orderDate;
  final String advisorName;
  final String? advisorPhone;
  final String status;
  final String statusLabel;
  final String statusDescription;
  final double total;
  final double subtotal;
  final double igv;
  final int itemsCount;
  final List<OrderItem> items;
  final List<StatusHistory> statusHistory;
  final String? notes;
  final String? signatureUrl;
  final String? clientSignatureName;
  final String? sapOrderId;
}

enum OrderStatus {
  synced,
  validated,
  processingSap,
  inSap,
  dispatched,
  delivered,
  rejected,
  sapError,
  cancelled;

  static OrderStatus fromString(String value) {
    return switch (value) {
      'synced' || 'validated' || 'processing_sap' => OrderStatus.synced,
      'in_sap' => OrderStatus.inSap,
      'dispatched' => OrderStatus.dispatched,
      'delivered' => OrderStatus.delivered,
      'rejected' => OrderStatus.rejected,
      'sap_error' => OrderStatus.sapError,
      'cancelled' => OrderStatus.cancelled,
      _ => OrderStatus.synced,
    };
  }

  bool get isActive =>
      this == OrderStatus.synced ||
      this == OrderStatus.inSap ||
      this == OrderStatus.dispatched;

  bool get isTerminal =>
      this == OrderStatus.delivered ||
      this == OrderStatus.cancelled ||
      this == OrderStatus.rejected;
}
