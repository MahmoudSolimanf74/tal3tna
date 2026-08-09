import 'package:tal3etna/features/settings/data/models/app_settings_model.dart';
import 'package:tal3etna/shared/data/local/hive_service.dart';
import 'package:tal3etna/shared/data/models/person_model.dart';

abstract class SettingsRepository {
  Future<AppSettingsModel> getSettings();
  Future<void> saveSettings(AppSettingsModel settings);
  Future<List<PersonModel>> getRecentPeople();
  Future<void> saveRecentPerson(PersonModel person);
}

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl();

  @override
  Future<AppSettingsModel> getSettings() async {
    final data = HiveService.settingsBox.get(HiveService.settingsKey);
    if (data == null) return AppSettingsModel();
    return AppSettingsModel.fromMap(data);
  }

  @override
  Future<void> saveSettings(AppSettingsModel settings) async {
    await HiveService.settingsBox.put(
      HiveService.settingsKey,
      settings.toMap(),
    );
  }

  @override
  Future<List<PersonModel>> getRecentPeople() async {
    final box = HiveService.recentPeopleBox;
    final recent = box.values.map((e) => PersonModel.fromMap(e)).toList();

    // Count frequencies from bills
    final billsBox = HiveService.billsBox;
    final frequencies = <String, int>{};
    for (final billData in billsBox.values) {
      try {
        final peopleList = billData['people'] as List?;
        if (peopleList != null) {
          for (final personMap in peopleList) {
            final name = (personMap['name'] as String?)?.toLowerCase().trim();
            if (name != null) {
              frequencies[name] = (frequencies[name] ?? 0) + 1;
            }
          }
        }
      } catch (_) {}
    }

    return recent..sort((a, b) {
      final aFreq = (frequencies[a.name.toLowerCase().trim()] ?? 0) + a.usageCount;
      final bFreq = (frequencies[b.name.toLowerCase().trim()] ?? 0) + b.usageCount;
      if (aFreq != bFreq) {
        return bFreq.compareTo(aFreq); // Sort by highest frequency
      }
      final aDate = a.lastUsedAt ?? DateTime(1970);
      final bDate = b.lastUsedAt ?? DateTime(1970);
      return bDate.compareTo(aDate);
    });
  }

  @override
  Future<void> saveRecentPerson(PersonModel person) async {
    final box = HiveService.recentPeopleBox;
    
    // Find if there is an existing person with the same name (case-insensitive) or ID
    final existingKey = box.keys.firstWhere(
      (k) {
        final entry = box.get(k);
        if (entry == null) return false;
        final name = entry['name'] as String?;
        return entry['id'] == person.id ||
            (name != null && name.toLowerCase().trim() == person.name.toLowerCase().trim());
      },
      orElse: () => null,
    );

    if (existingKey != null) {
      final existingData = box.get(existingKey)!;
      final existingPerson = PersonModel.fromMap(existingData);
      final updated = PersonModel(
        id: existingPerson.id,
        name: person.name,
        lastUsedAt: person.lastUsedAt ?? DateTime.now(),
        usageCount: existingPerson.usageCount + 1,
      );
      await box.put(existingKey, updated.toMap());
    } else {
      final newPerson = PersonModel(
        id: person.id,
        name: person.name,
        lastUsedAt: person.lastUsedAt ?? DateTime.now(),
        usageCount: person.usageCount > 0 ? person.usageCount : 1,
      );
      await box.put(person.id, newPerson.toMap());
    }
  }
}
