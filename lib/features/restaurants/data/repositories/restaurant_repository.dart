import 'package:tal3etna/features/restaurants/data/models/restaurant_model.dart';
import 'package:tal3etna/shared/data/local/hive_service.dart';

abstract class RestaurantRepository {
  Future<List<RestaurantModel>> getAll();
  Future<RestaurantModel?> getById(String id);
  Future<void> save(RestaurantModel restaurant);
  Future<void> delete(String id);
  Stream<List<RestaurantModel>> watchAll();
}

class RestaurantRepositoryImpl implements RestaurantRepository {
  RestaurantRepositoryImpl();

  @override
  Future<List<RestaurantModel>> getAll() async {
    final box = HiveService.restaurantsBox;
    return box.values
        .map((e) => RestaurantModel.fromMap(e))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<RestaurantModel?> getById(String id) async {
    final data = HiveService.restaurantsBox.get(id);
    if (data == null) return null;
    return RestaurantModel.fromMap(data);
  }

  @override
  Future<void> save(RestaurantModel restaurant) async {
    await HiveService.restaurantsBox.put(
      restaurant.id,
      restaurant.toMap(),
    );
  }

  @override
  Future<void> delete(String id) async {
    await HiveService.restaurantsBox.delete(id);
  }

  @override
  Stream<List<RestaurantModel>> watchAll() async* {
    final box = HiveService.restaurantsBox;
    yield await getAll();
    await for (final _ in box.watch()) {
      yield await getAll();
    }
  }
}
