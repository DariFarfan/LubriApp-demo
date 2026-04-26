import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/mock/mock_data.dart';
import '../../core/models/order.dart';

// ─── Simple providers ─────────────────────────────────────────────────────────

final activeOrdersProvider = FutureProvider<List<Order>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return mockOrders
      .where((o) => OrderStatus.fromString(o.status).isActive)
      .toList();
});

final recentDeliveredOrdersProvider = FutureProvider<List<Order>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 500));
  return mockOrders.where((o) => o.status == 'delivered').take(3).toList();
});

final orderDetailProvider =
    FutureProvider.family<Order, String>((ref, orderId) async {
  await Future.delayed(const Duration(milliseconds: 300));
  return mockOrders.firstWhere((o) => o.id == orderId);
});

final isOfflineProvider = StreamProvider<bool>((ref) async* {
  yield false; // Always online in mock mode
});

// ─── Paginated orders ─────────────────────────────────────────────────────────

class PaginatedOrdersState {
  const PaginatedOrdersState({
    required this.orders,
    required this.currentPage,
    required this.hasNext,
    this.isLoadingMore = false,
  });

  final List<Order> orders;
  final int currentPage;
  final bool hasNext;
  final bool isLoadingMore;

  PaginatedOrdersState copyWith({
    List<Order>? orders,
    int? currentPage,
    bool? hasNext,
    bool? isLoadingMore,
  }) =>
      PaginatedOrdersState(
        orders: orders ?? this.orders,
        currentPage: currentPage ?? this.currentPage,
        hasNext: hasNext ?? this.hasNext,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      );
}

class PaginatedOrdersNotifier
    extends AutoDisposeFamilyAsyncNotifier<PaginatedOrdersState, String> {
  @override
  Future<PaginatedOrdersState> build(String status) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return PaginatedOrdersState(
      orders: _filter(status),
      currentPage: 1,
      hasNext: false,
    );
  }

  List<Order> _filter(String status) => switch (status) {
        'active' => mockOrders
            .where((o) => OrderStatus.fromString(o.status).isActive)
            .toList(),
        'delivered' =>
          mockOrders.where((o) => o.status == 'delivered').toList(),
        _ => List.of(mockOrders),
      };

  Future<void> loadMore() async {} // No pagination in mock mode

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build(arg));
  }
}

final paginatedOrdersProvider = AsyncNotifierProvider.autoDispose
    .family<PaginatedOrdersNotifier, PaginatedOrdersState, String>(
  PaginatedOrdersNotifier.new,
);
