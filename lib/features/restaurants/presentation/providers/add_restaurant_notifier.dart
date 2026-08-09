import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tal3etna/features/restaurants/data/models/menu_item_model.dart';
import 'package:tal3etna/features/settings/data/models/app_settings_model.dart';
import 'package:tal3etna/features/settings/data/repositories/settings_repository.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';

final settingsProvider = FutureProvider<AppSettingsModel>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.getSettings();
});

final userNameProvider = Provider<String>((ref) {
  return ref.watch(settingsProvider).maybeWhen(
        data: (settings) => settings.userName,
        orElse: () => '',
      );
});

final profileImagePathProvider = Provider<String>((ref) {
  return ref.watch(settingsProvider).maybeWhen(
        data: (settings) => settings.profileImagePath,
        orElse: () => '',
      );
});

/// Draft state for the Add Restaurant flow.
class AddRestaurantDraft {
  const AddRestaurantDraft({
    this.name = '',
    this.menuItems = const [],
  });

  final String name;
  final List<MenuItemModel> menuItems;

  bool get hasName => name.trim().isNotEmpty;
  bool get hasMenuItems => menuItems.isNotEmpty;

  AddRestaurantDraft copyWith({
    String? name,
    List<MenuItemModel>? menuItems,
  }) {
    return AddRestaurantDraft(
      name: name ?? this.name,
      menuItems: menuItems ?? this.menuItems,
    );
  }
}

class AddRestaurantNotifier extends StateNotifier<AddRestaurantDraft> {
  AddRestaurantNotifier() : super(const AddRestaurantDraft());

  void setName(String name) {
    state = state.copyWith(name: name);
  }

  void addMenuItem(MenuItemModel item) {
    state = state.copyWith(menuItems: [...state.menuItems, item]);
  }

  void updateMenuItem(MenuItemModel item) {
    state = state.copyWith(
      menuItems: state.menuItems
          .map((e) => e.id == item.id ? item : e)
          .toList(),
    );
  }

  void removeMenuItem(String id) {
    state = state.copyWith(
      menuItems: state.menuItems.where((e) => e.id != id).toList(),
    );
  }

  void reset() {
    state = const AddRestaurantDraft();
  }
}

final addRestaurantProvider =
    StateNotifierProvider<AddRestaurantNotifier, AddRestaurantDraft>(
  (ref) => AddRestaurantNotifier(),
);
