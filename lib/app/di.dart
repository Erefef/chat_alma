import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/constants/app_constants.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Пока просто инициализируем Supabase без регистрации зависимостей
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );
}