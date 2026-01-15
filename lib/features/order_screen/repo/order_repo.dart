import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:order_tracking_app/features/order_screen/models/order_model.dart';

class OrderRepo {
  FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  Future<Either<String, String>> addOrder({
    required OrderModel orderModel,
  }) async {
    try {
      log('Saving order to Firestore: ${orderModel.toJson()}');

      await firebaseFirestore.collection('orders').doc().set({
        "orderId": orderModel.orderId,
        "orderName": orderModel.orderName,
        "orderLatitude": orderModel.orderLatitude,
        "orderLongitude": orderModel.orderLongitude,
        "userLatitude": orderModel.userLatitude,
        "userLongitude": orderModel.userLongitude,
        "orderUserId": orderModel.orderUserId,
        "orderDate": orderModel.orderDate,
        "orderStatus": orderModel.orderStatus,
      });

      log('Order saved successfully to Firestore');
      return Right("Order added successfully");
    } on FirebaseAuthException catch (e) {
      log('FirebaseAuthException: ${e.message}');
      return Left(e.message ?? 'An unknown error occurred');
    } catch (e) {
      log('Error saving order: $e');
      return Left('Error occurred: $e');
    }
  }

  Future<Either<String, List<OrderModel>>> fetchOrders() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      log('Fetching orders for user: ${currentUser?.uid}');

      if (currentUser == null) {
        return const Left('User not authenticated');
      }

      QuerySnapshot<Map<String, dynamic>> snapshot = await firebaseFirestore
          .collection('orders')
          .where("orderUserId", isEqualTo: currentUser.uid)
          .get();

      log('Firestore query returned ${snapshot.docs.length} documents');

      List<OrderModel> orders = [];
      for (var doc in snapshot.docs) {
        log('Document data: ${doc.data()}');
        orders.add(OrderModel.fromMap(doc.data()));
      }

      log('Successfully parsed ${orders.length} orders');
      return Right(orders);
    } catch (e, st) {
      log('Error fetching orders: $e', stackTrace: st);
      return Left('Error fetching orders: $e');
    }
  }
}
