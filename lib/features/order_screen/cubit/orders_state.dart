import 'package:order_tracking_app/features/order_screen/models/order_model.dart';

abstract class OrdersState {}
class OrdersInitialState extends OrdersState {}
class OrdersLoadingState extends OrdersState {}
class AddOrderSuccessState extends OrdersState {
  final String message;
  AddOrderSuccessState(this.message);
}
class OrdersLoadedState extends OrdersState {
  final List<OrderModel> orders;
  OrdersLoadedState(this.orders);
}
class OrdersErrorState extends OrdersState {
  final String message;
  OrdersErrorState(this.message);
}
class GettingOrdersState extends OrdersState {}

class GetedOrdersState extends OrdersState {
  final List<OrderModel> orders;
  GetedOrdersState(this.orders);
}
class ErrorGettingOrdersState extends OrdersState {
  final String message;
  ErrorGettingOrdersState(this.message);
}
