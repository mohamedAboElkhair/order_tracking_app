import 'dart:developer';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:order_tracking_app/core/routing/app_routes.dart';
import 'package:order_tracking_app/core/styling/app_assets.dart';
import 'package:order_tracking_app/core/styling/app_styles.dart';
import 'package:order_tracking_app/core/widgets/custom_text_field.dart';
import 'package:order_tracking_app/core/widgets/primay_button_widget.dart';
import 'package:order_tracking_app/core/widgets/spacing_widgets.dart';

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
  String? orderLocationInfo = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Order')),
      body: SingleChildScrollView(
        child: Form(
          key: forKey,

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HeightSpace(28),
                SizedBox(
                  width: 335,
                  child: Text(
                    "Create an account",
                    style: AppStyles.primaryHeadLinesStyle,
                  ),
                ),
                const HeightSpace(8),
                SizedBox(
                  width: 335,
                  child: Text(
                    "Create New Order",
                    style: AppStyles.grey12MediumStyle,
                  ),
                ),
                const HeightSpace(20),
                Center(
                  child: Image.asset(AppAssets.order, width: 190, height: 190),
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
                Text("Order Arrival date", style: AppStyles.black16w500Style),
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
                orderLocationInfo?.isNotEmpty ?? false
                    ? Text(orderLocationInfo!)
                    : SizedBox.shrink(),
                const HeightSpace(16),
                // Text("Order Location", style: AppStyles.black16w500Style),
                PrimayButtonWidget(
                  icon: Icon(Icons.location_on, color: Colors.white, size: 25),
                  buttonText: "Select Order Location",
                  onPress: () async {
                    LatLng? lating = await context.push<LatLng?>(
                      AppRoutes.placePickerScreen,
                    );
                    if (lating != null) {
                      setState(() async {
                        orderLocton = lating;
                        List<Placemark> placemarks =
                            await placemarkFromCoordinates(
                              orderLocton!.latitude,
                              orderLocton!.longitude,
                            );
                        orderLocationInfo =
                            placemarks.first.country! +
                            " " +
                            placemarks.first.locality!;
                      });
                    }
                    log(lating.toString());
                  },
                ),
                const HeightSpace(16),

                PrimayButtonWidget(
                  buttonText: "Create Order",
                  onPress: () {
                    // handleRegister();
                  },
                ),
                const HeightSpace(8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
