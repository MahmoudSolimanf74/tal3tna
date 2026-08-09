import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tal3etna/features/bills/data/repositories/bill_repository.dart';
import 'package:tal3etna/features/restaurants/data/repositories/restaurant_repository.dart';
import 'package:tal3etna/features/settings/data/repositories/settings_repository.dart';

final restaurantRepositoryProvider = Provider<RestaurantRepository>(
  (ref) => RestaurantRepositoryImpl(),
);

final billRepositoryProvider = Provider<BillRepository>(
  (ref) => BillRepositoryImpl(),
);

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(),
);
