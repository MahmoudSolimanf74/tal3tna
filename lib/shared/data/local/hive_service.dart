import 'package:hive_flutter/hive_flutter.dart';
import 'package:tal3etna/core/constants/hive_boxes.dart';

/// Initializes and provides access to Hive boxes.
class HiveService {
  HiveService._();

  static const String _settingsKey = 'app_settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<Map>(HiveBoxes.restaurants),
      Hive.openBox<Map>(HiveBoxes.bills),
      Hive.openBox<Map>(HiveBoxes.recentPeople),
      Hive.openBox<Map>(HiveBoxes.settings),
    ]);
  }

  static Box<Map> get restaurantsBox => Hive.box<Map>(HiveBoxes.restaurants);
  static Box<Map> get billsBox => Hive.box<Map>(HiveBoxes.bills);
  static Box<Map> get recentPeopleBox => Hive.box<Map>(HiveBoxes.recentPeople);
  static Box<Map> get settingsBox => Hive.box<Map>(HiveBoxes.settings);

  static String get settingsKey => _settingsKey;
}
