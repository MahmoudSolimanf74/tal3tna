import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tal3etna/features/restaurants/data/models/restaurant_model.dart';
import 'package:tal3etna/features/restaurants/data/repositories/restaurant_repository.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';

final restaurantsProvider = StreamProvider<List<RestaurantModel>>((ref) {
  final repo = ref.watch(restaurantRepositoryProvider);
  return repo.watchAll();
});

final restaurantByIdProvider =
    FutureProvider.family<RestaurantModel?, String>((ref, id) {
  final repo = ref.watch(restaurantRepositoryProvider);
  return repo.getById(id);
});

final recentRestaurantsProvider = Provider<AsyncValue<List<RestaurantModel>>>((ref) {
  final restaurants = ref.watch(restaurantsProvider);
  return restaurants.whenData((list) => list.take(5).toList());
});
