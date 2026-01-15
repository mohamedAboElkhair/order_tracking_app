import 'dart:async';

import 'package:custom_info_window/custom_info_window.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:order_tracking_app/core/styling/app_assets.dart';
import 'package:order_tracking_app/core/utils/locstion_services.dart';
import 'package:order_tracking_app/core/widgets/spacing_widgets.dart';
import 'dart:developer';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:order_tracking_app/features/order_screen/models/order_model.dart';

class OrderTrackMapScreen extends StatefulWidget {
  final OrderModel order;
  const OrderTrackMapScreen({super.key, required this.order});

  @override
  State<OrderTrackMapScreen> createState() => _OrderTrackMapScreenState();
}

class _OrderTrackMapScreenState extends State<OrderTrackMapScreen> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  CustomInfoWindowController customInfoWindowController =
      CustomInfoWindowController();

  static const CameraPosition intialCameraPosition = CameraPosition(
    target: LatLng(30.0596113, 31.1760626),
    zoom: 15.5,
  );

  Set<Marker> markers = {};
  LatLng? currentUserLocation;

  Future<void> _animateToPosition(LatLng position) async {
    final GoogleMapController controller = await _controller.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: position, zoom: 16),
      ),
    );
  }

  getCurrentPositionAndAnimateToIT() async {
    try {
      Position position = await LocstionServices.determinePosition();
      currentUserLocation = LatLng(position.latitude, position.longitude);
      _animateToPosition(LatLng(position.latitude, position.longitude));
    } catch (e) {
      log(e.toString());
    }
  }

  @override
  void initState() {
    getLocationThenLoadMarkers();
    super.initState();
  }

  getLocationThenLoadMarkers() async {
    await getCurrentPositionAndAnimateToIT();
    await loadOrderLocatioAndUsernMarker(widget.order);
  }

  Future<void> loadOrderLocatioAndUsernMarker(OrderModel order) async {
    final Uint8List markerIcon = await LocstionServices.getBytesFromAsset(
      AppAssets.order,
      50,
    );
    final Uint8List userMarkerIcon = await LocstionServices.getBytesFromAsset(
      AppAssets.truck,
      50,
    );

    final Marker marker = Marker(
      icon: BitmapDescriptor.bytes(markerIcon),
      markerId: MarkerId(order.orderId.toString()),
      position: LatLng(
        order.orderLatitude ?? 30.0596113,
        order.orderLongitude ?? 31.1760626,
      ),
      onTap: () {
        customInfoWindowController.addInfoWindow!(
          Expanded(
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: SizedBox(
                  height: 200,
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
                      const SizedBox(height: 4),
                      Text('Customer: ${order.orderName}'),
                      const SizedBox(height: 4),
                      Text('Status: ${order.orderStatus}'),
                      const SizedBox(height: 4),
                      Text('Date: ${order.orderDate}'),
                      const SizedBox(height: 4),
                      Text(
                        'Location: (${order.orderLatitude}, ${order.orderLongitude})',
                      ),
                      const SizedBox(height: 4),

                      Text(
                        'date: (${order.orderDate},/ Status: ${order.orderStatus})',
                      ),
                      // PrimayButtonWidget(
                      //   buttonText: 'Track Order',
                      //   onPress: () {},
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          LatLng(
            order.orderLatitude ?? 30.0596113,
            order.orderLongitude ?? 31.1760626,
          ),
        );
      },
    );
    final Marker truckMarker = Marker(
      icon: BitmapDescriptor.bytes(userMarkerIcon),
      markerId: MarkerId(FirebaseAuth.instance.currentUser!.uid),
      position: LatLng(
        currentUserLocation?.latitude ?? 30.0596113,
        currentUserLocation?.longitude ?? 31.1760626,
      ),
      onTap: () {
        customInfoWindowController.addInfoWindow!(
          Expanded(
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: Padding(
                padding: const EdgeInsets.all(5.0),
                child: SizedBox(
                  height: 200,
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
                      const SizedBox(height: 4),
                      Text('Customer: ${order.orderName}'),
                      const SizedBox(height: 4),
                      Text('Status: ${order.orderStatus}'),
                      const SizedBox(height: 4),
                      Text('Date: ${order.orderDate}'),
                      const SizedBox(height: 4),
                      Text(
                        'Location: (${order.orderLatitude}, ${order.orderLongitude})',
                      ),
                      const SizedBox(height: 4),

                      Text(
                        'date: (${order.orderDate},/ Status: ${order.orderStatus})',
                      ),
                      // PrimayButtonWidget(
                      //   buttonText: 'Track Order',
                      //   onPress: () {},
                      // ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          LatLng(
            currentUserLocation?.latitude ?? 30.0596113,
            currentUserLocation?.longitude ?? 31.1760626,
          ),
        );
      },
    );
    //  markers.add(marker);
    markers.addAll([marker, truckMarker]);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final LatLng orderTarget = LatLng(
      widget.order.orderLatitude ?? intialCameraPosition.target.latitude,
      widget.order.orderLongitude ?? intialCameraPosition.target.longitude,
    );

    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            mapType: MapType.terrain,
            initialCameraPosition: intialCameraPosition,
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
              customInfoWindowController.googleMapController = controller;
            },
            onTap: (argument) {
              customInfoWindowController.hideInfoWindow!();
            },
            onCameraMove: (position) {
              customInfoWindowController.onCameraMove!();
            },
            markers: markers,
          ),

          // CustomInfoWindow(
          CustomInfoWindow(
            controller: customInfoWindowController,
            height: 230,
            width: 200,
            offset: 50,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    customInfoWindowController.dispose();
    super.dispose();
  }
}
