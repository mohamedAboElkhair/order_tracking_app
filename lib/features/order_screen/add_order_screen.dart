import 'dart:developer';

import 'package:animated_snack_bar/animated_snack_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:order_tracking_app/core/routing/app_routes.dart';
import 'package:order_tracking_app/core/styling/app_assets.dart';
import 'package:order_tracking_app/core/styling/app_styles.dart';
import 'package:order_tracking_app/core/utils/animated_snack_dialog.dart';
import 'package:order_tracking_app/core/widgets/custom_text_field.dart';
import 'package:order_tracking_app/core/widgets/primay_button_widget.dart';
import 'package:order_tracking_app/core/widgets/spacing_widgets.dart';
import 'package:order_tracking_app/features/order_screen/cubit/orders_cubit.dart';
import 'package:order_tracking_app/features/order_screen/cubit/orders_state.dart';
import 'package:order_tracking_app/features/order_screen/models/order_model.dart';
//import 'package:geocoding/geocoding.dart';

/*
order id
order name
order latitude
order longitude
user  latitude
user longitude
oreder user id
order data
order status 

*/
class AddOrderScreen extends StatefulWidget {
  const AddOrderScreen({super.key});

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final forKey = GlobalKey<FormState>();
  final TextEditingController orderIdController = TextEditingController();
  final TextEditingController orderNameController = TextEditingController();
  final TextEditingController orderArrivalDateController =
      TextEditingController();
  LatLng? orderLocton;
  LatLng? userLocation;
  DateTime? orderrrivedDate;
  String orderLocationDetalis = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create New Order')),
      body: SingleChildScrollView(
        child: BlocConsumer<OrdersCubit, OrdersState>(
          listener: (context, state) {
            if (state is AddOrderSuccessState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
              orderIdController.clear();
              orderNameController.clear();
              orderArrivalDateController.clear();
              setState(() {
                orderLocton = null;
                orderLocationDetalis = "";
              });
            } else if (state is OrdersErrorState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is OrdersLoadingState) {
              return const Center(child: CircularProgressIndicator());
            }
            return Form(
              key: forKey,

              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const HeightSpace(8),
                    //  Text("Create New Order", style: AppStyles.grey12MediumStyle),
                    const HeightSpace(20),
                    Center(
                      child: Image.asset(
                        AppAssets.order,
                        width: 190,
                        height: 190,
                      ),
                    ),

                    const HeightSpace(32),
                    Text("Order ID", style: AppStyles.black16w500Style),
                    CustomTextField(
                      controller: orderIdController,
                      hintText: "Enter Your Order ID",
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "Enter Your Email";
                        }
                        return null;
                      },
                    ),
                    const HeightSpace(16),
                    Text("Order Name", style: AppStyles.black16w500Style),
                    const HeightSpace(8),
                    CustomTextField(
                      controller: orderNameController,
                      hintText: "Enter Your order Name",
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "Enter Your order Name";
                        }
                        return null;
                      },
                    ),
                    Text(
                      "Order Arrival date",
                      style: AppStyles.black16w500Style,
                    ),
                    const HeightSpace(8),
                    CustomTextField(
                      readOnly: true,
                      controller: orderArrivalDateController,
                      hintText: "Enter Your Arrival Date",
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "Enter Your Arrival Date";
                        }
                        return null;
                      },
                      onTap: () {
                        showDatePicker(
                          context: context,
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030),
                          initialDate: DateTime.now(),
                        ).then((value) {
                          setState(() {
                            orderrrivedDate = value;
                            if (orderrrivedDate != null) {
                              String formattedDate = DateFormat(
                                'yyyy-MM-dd',
                              ).format(orderrrivedDate!);

                              orderArrivalDateController.text = formattedDate;
                            }
                          });
                        });
                      },
                    ),
                    const HeightSpace(16),
                    // Text("Order Location", style: AppStyles.black16w500Style),
                    PrimayButtonWidget(
                      icon: Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 25,
                      ),
                      buttonText: "Select Order Location",
                      onPress: () async {
                        final result = await context.push(
                          AppRoutes.placePickerScreen,
                        );
                        log(
                          'Place picker result: ${result.runtimeType} -> $result',
                        );

                        LatLng? latLng;
                        if (result is LatLng) {
                          latLng = result;
                        } else {
                          try {
                            final dyn = result as dynamic;
                            if (dyn?.latLng is LatLng) {
                              latLng = dyn.latLng as LatLng;
                            } else if (dyn?.position is LatLng) {
                              latLng = dyn.position as LatLng;
                            } else if (dyn?.latitude != null &&
                                dyn?.longitude != null) {
                              latLng = LatLng(
                                (dyn.latitude as num).toDouble(),
                                (dyn.longitude as num).toDouble(),
                              );
                            }
                          } catch (_) {
                            latLng = null;
                          }
                        }

                        if (latLng == null) {
                          log(
                            'Unsupported route result for location selection.',
                          );
                          return;
                        }

                        orderLocton = latLng;

                        try {
                          final placemarks = await placemarkFromCoordinates(
                            orderLocton!.latitude,
                            orderLocton!.longitude,
                          );

                          setState(() {
                            if (placemarks.isNotEmpty) {
                              final p = placemarks.first;
                              orderLocationDetalis =
                                  "${p.street ?? ''}, ${p.locality ?? ''}, ${p.country ?? ''}"
                                      .trim();
                            } else {
                              orderLocationDetalis = "";
                            }
                          });
                        } catch (e, st) {
                          log('Reverse geocoding failed: $e', stackTrace: st);
                          setState(() {
                            orderLocationDetalis = "";
                          });
                        }

                        log('Selected LatLng: $latLng');
                      },
                    ),
                    // ...existing code...
                    HeightSpace(10),
                    orderLocationDetalis.isNotEmpty
                        ? Text(
                            " ($orderLocationDetalis)",
                            style: AppStyles.black16w500Style,
                          )
                        : SizedBox.shrink(),

                    const HeightSpace(16),

                    PrimayButtonWidget(
                      buttonText: "Create Order",
                      onPress: () {
                        if (forKey.currentState!.validate()) {
                          if (orderLocton == null) {
                            showAnimatedSnackDialog(
                              context,
                              message: 'Please select order location',
                              type: AnimatedSnackBarType.warning,
                            );
                            return;
                          }
                          if (orderrrivedDate == null) {
                            showAnimatedSnackDialog(
                              context,
                              message: 'Please select order arrival date',
                              type: AnimatedSnackBarType.warning,
                            );
                            return;
                          }

                          // Check if user is authenticated
                          final currentUser = FirebaseAuth.instance.currentUser;
                          if (currentUser == null) {
                            showAnimatedSnackDialog(
                              context,
                              message: 'Please sign in to create orders',
                              type: AnimatedSnackBarType.error,
                            );
                            return;
                          }

                          OrderModel orderModel = OrderModel(
                            orderId: orderIdController.text.trim(),
                            orderName: orderNameController.text.trim(),
                            orderLatitude: orderLocton!.latitude,
                            orderLongitude: orderLocton!.longitude,
                            userLatitude: 0.0,
                            userLongitude: 0.0,
                            orderUserId: currentUser.uid,
                            orderDate: DateFormat(
                              "yyyy-MM-dd",
                            ).format(orderrrivedDate!),
                            orderStatus: 'Not Started',
                          );

                          context.read<OrdersCubit>().addOrder(orderModel);

                          log('Order Model: $orderModel');
                        }
                        // handleRegister();
                      },
                    ),
                    const HeightSpace(8),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
