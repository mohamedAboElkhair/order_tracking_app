import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:order_tracking_app/features/order_screen/cubit/orders_state.dart';
import 'package:order_tracking_app/features/order_screen/models/order_model.dart';
import 'package:order_tracking_app/features/order_screen/repo/order_repo.dart';

class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit(this._orderRepo) : super(OrdersInitialState());
  final OrderRepo _orderRepo;

  void addOrder(OrderModel order) async {
    emit(OrdersLoadingState());
    try {
      final result = await _orderRepo.addOrder(orderModel: order);
      result.fold(
        (error) => emit(OrdersErrorState(error)),
        (success) => emit(AddOrderSuccessState(success)),
      );
    } catch (e) {
      emit(OrdersErrorState('Failed to add order: $e'));
    }
  }

  Future<void> fetchOrders() async {
    emit(OrdersLoadingState());
    try {
      // Simulate fetching orders from a repository or service
      await Future.delayed(Duration(seconds: 2));
      List<OrderModel> orders = []; // Replace with actual data fetching logic
      emit(OrdersLoadedState(orders));
    } catch (e) {
      emit(OrdersErrorState('Failed to load orders: $e'));
    }
  }

  void getOrders() async {
    emit(GettingOrdersState());
    try {
      log('Calling fetchOrders from repo...');
      final result = await _orderRepo.fetchOrders();
      result.fold(
        (error) {
          log('Error fetching orders: $error');
          emit(ErrorGettingOrdersState(error));
        },
        (orders) {
          log('Successfully fetched ${orders.length} orders');
          emit(GetedOrdersState(orders));
        },
      );
    } catch (e) {
      log('Exception in getOrders: $e');
      emit(ErrorGettingOrdersState('Failed to fetch orders: $e'));
    }
  }
}
