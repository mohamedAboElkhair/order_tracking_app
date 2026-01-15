import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:order_tracking_app/core/routing/app_routes.dart';
import 'package:order_tracking_app/core/utils/service_locator.dart';
import 'package:order_tracking_app/features/order_screen/add_order_screen.dart';
import 'package:order_tracking_app/features/order_screen/cubit/orders_cubit.dart';
import 'package:order_tracking_app/features/order_screen/models/order_model.dart';
import 'package:order_tracking_app/features/order_screen/my_oders_screen.dart';
import 'package:order_tracking_app/features/order_screen/order_track_map_screen.dart';
import 'package:order_tracking_app/features/order_screen/place_picker_screen.dart';
import 'package:order_tracking_app/features/auth/cubit/auth_cubit.dart';
import 'package:order_tracking_app/features/auth/login_screen.dart';
import 'package:order_tracking_app/features/auth/register_screen.dart';
import 'package:order_tracking_app/features/home_screen/home_sceeen.dart';
import 'package:order_tracking_app/features/splash_screen/splash_screen.dart';

class RouterGenerationConfig {
  static GoRouter goRouter = GoRouter(
    initialLocation: AppRoutes.loginScreen,
    routes: [
      GoRoute(
        name: AppRoutes.splashScreen,
        path: AppRoutes.splashScreen,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: AppRoutes.loginScreen,
        path: AppRoutes.loginScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => sl<AuthCubit>(),
          child: const LoginScreen(),
        ),
      ),
      GoRoute(
        name: AppRoutes.registerScreen,
        path: AppRoutes.registerScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => sl<AuthCubit>(),
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        name: AppRoutes.homeScreen,
        path: AppRoutes.homeScreen,
        builder: (context, state) => const HomeSceeen(),
      ),
      GoRoute(
        name: AppRoutes.addOrderScreen,
        path: AppRoutes.addOrderScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => sl<OrdersCubit>(),
          child: const AddOrderScreen(),
        ),
      ),
      GoRoute(
        name: AppRoutes.placePickerScreen,
        path: AppRoutes.placePickerScreen,
        builder: (context, state) => const PlacePickerScreen(),
      ),
      GoRoute(
        name: AppRoutes.myOrdersScreen,
        path: AppRoutes.myOrdersScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => sl<OrdersCubit>(),
          child: const MyOrdersScreen(),
        ),
      ),
      GoRoute(
        name: AppRoutes.orderTrackMapScreen,
        path: AppRoutes.orderTrackMapScreen,
        builder: (context, state) {
          final order = state.extra as OrderModel;
          return BlocProvider(
            create: (context) => sl<OrdersCubit>(),
            child: OrderTrackMapScreen(order: order),
          );
        },
      ),
    ],
  );
}
