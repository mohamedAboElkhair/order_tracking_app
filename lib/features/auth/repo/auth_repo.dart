import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:order_tracking_app/features/auth/models/user_model.dart';

class AuthRepo {
  FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  Future<Either<String, UserModel>> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential user = await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      QuerySnapshot<Map<String, dynamic>> userSnapshot = await firebaseFirestore
          .collection('users')
          .where('uid', isEqualTo: user.user!.uid)
          .get();
      final userData = userSnapshot.docs.first.data();
      UserModel userModel = UserModel.fromMap(userData);
      log(userModel.toString());
      return Right(userModel);
    } on FirebaseAuthException catch (e) {
      return Left(e.message ?? 'An unknown error occurred');
    } catch (e) {
      return Left('An unknown error occurred');
    }
  }

  Future<Either<String, String>> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String username,
  }) async {
    try {
      UserCredential user = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await firebaseFirestore.collection('users').doc(user.user!.uid).set({
        'uid': user.user!.uid,
        'email': email,
        'username': username,
      });
      // Save additional user info to Firestore

      return Right("Account created successfully");
    } on FirebaseAuthException catch (e) {
      return Left(e.message ?? 'An unknown error occurred');
    } catch (e) {
      return Left('An unknown error occurred');
    }
  }
}
