import 'order.dart';

class PaginatedOrders {
  const PaginatedOrders({
    required this.orders,
    required this.page,
    required this.perPage,
    required this.total,
    required this.hasNext,
  });

  final List<Order> orders;
  final int page;
  final int perPage;
  final int total;
  final bool hasNext;
}
