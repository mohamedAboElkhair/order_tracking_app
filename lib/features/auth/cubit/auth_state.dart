import 'package:order_tracking_app/features/auth/models/user_model.dart';

abstract class AuthState {}
class AuthInitial extends AuthState {}
class AuthLoading extends AuthState {}
class AuthSuccessLogin extends AuthState { 
final UserModel user;
AuthSuccessLogin(this.user);
}
class AuthSuccessRegister extends AuthState {
  final String message;
  AuthSuccessRegister(this.message);
}
class AuthFailure extends AuthState {
  final String error;
  AuthFailure(this.error);
}
