import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:order_tracking_app/features/auth/cubit/auth_state.dart';
import 'package:order_tracking_app/features/auth/repo/auth_repo.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._authRepo) : super(AuthInitial());
  final AuthRepo _authRepo;
  void login({required String email, required String password})async {
    emit(AuthLoading());

    final result = await _authRepo.loginWithEmailAndPassword(
      email: email,
      password: password,
    );

    result.fold(
      (error) => emit(AuthFailure(error)),
      (user) => emit(AuthSuccessLogin(user)),
    );
  }
  void register({required String email, required String password, required String username} ) async {
    emit(AuthLoading());

    final result = await _authRepo.registerWithEmailAndPassword(
      email: email,
      password: password,
      username: username
    );

    result.fold(
      (error) => emit(AuthFailure(error)),
      (message) => emit(AuthSuccessRegister(message)),
    );
  }



}