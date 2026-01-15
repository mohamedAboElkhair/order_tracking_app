import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:order_tracking_app/core/routing/app_routes.dart';
import 'package:order_tracking_app/core/widgets/primay_button_widget.dart';
import 'package:order_tracking_app/core/widgets/spacing_widgets.dart';
import 'package:order_tracking_app/features/order_screen/cubit/orders_cubit.dart';
import 'package:order_tracking_app/features/order_screen/cubit/orders_state.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch orders when screen loads
    context.read<OrdersCubit>().getOrders();
    log('Fetching orders...');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<OrdersCubit>().getOrders();
              log('Refreshing orders...');
            },
          ),
        ],
      ),
      body: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          log('Current state: ${state.runtimeType}');

          if (state is GettingOrdersState || state is OrdersLoadingState) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is ErrorGettingOrdersState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<OrdersCubit>().getOrders(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is GetedOrdersState) {
            log('Orders received: ${state.orders.length}');

            if (state.orders.isEmpty) {
              return const Center(child: Text('No orders found'));
            }

            return Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView.builder(
                itemCount: state.orders.length,
                itemBuilder: (context, index) {
                  final order = state.orders[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order ID: ${order.orderId}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text('Customer: ${order.orderName}'),
                          const SizedBox(height: 4),
                          Text('Status: ${order.orderStatus}'),
                          const SizedBox(height: 4),
                          Text('Date: ${order.orderDate}'),
                          const SizedBox(height: 4),
                          Text(
                            'Location: (${order.orderLatitude}, ${order.orderLongitude})',
                          ),
                          HeightSpace(4),

                          Text(
                            'date: (${order.orderDate},/ Status: ${order.orderStatus})',
                          ),
                          HeightSpace(15),
                          PrimayButtonWidget(
                            buttonText: 'Track Order',
                            onPress: () {
                              GoRouter.of(context).pushNamed(
                                AppRoutes.orderTrackMapScreen,
                                extra: order,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          }

          return const Center(child: Text('No data available'));
        },
      ),
    );
  }
}
