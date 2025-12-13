import 'package:get_it/get_it.dart';
import 'package:order_tracking_app/features/auth/cubit/auth_cubit.dart';
import 'package:order_tracking_app/features/auth/repo/auth_repo.dart';

GetIt sl = GetIt.instance;

Future<void> initServicesLocator() async {
  sl.registerSingleton<AuthRepo>(AuthRepo());
  sl.registerFactory(() => AuthCubit(sl<AuthRepo>()));
}
