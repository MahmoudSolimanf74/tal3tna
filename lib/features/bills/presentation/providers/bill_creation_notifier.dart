import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:tal3etna/features/bills/data/models/bill_item_model.dart';
import 'package:tal3etna/features/bills/data/models/bill_model.dart';
import 'package:tal3etna/features/restaurants/data/models/menu_item_model.dart';
import 'package:tal3etna/features/restaurants/data/models/restaurant_model.dart';
import 'package:tal3etna/shared/data/models/person_model.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/restaurant_providers.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Models
// ─────────────────────────────────────────────────────────────────────────────

/// A single item in a person's order (NO price – price is global).
class PersonOrderItem {
  const PersonOrderItem({
    required this.id,
    required this.name,
    this.quantity = 1,
  });

  final String id;
  final String name;
  final int quantity;

  PersonOrderItem copyWith({String? id, String? name, int? quantity}) {
    return PersonOrderItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Info about a unique item across the whole bill (for pricing screen).
class UniqueItemInfo {
  const UniqueItemInfo({
    required this.name,
    required this.totalQuantity,
    this.unitPrice = 0,
  });

  final String name;
  final int totalQuantity;
  final double unitPrice;

  double get total => unitPrice * totalQuantity;
}

// ─────────────────────────────────────────────────────────────────────────────
// State
// ─────────────────────────────────────────────────────────────────────────────

class BillCreationState {
  const BillCreationState({
    this.title = '',
    this.restaurantId,
    this.people = const [],
    this.selectedPersonId,
    this.personOrders = const {},
    this.itemPrices = const {},
    this.restaurantMenuItems = const [],
    this.groupImagePath = '',
  });

  final String title;
  final String? restaurantId;
  final List<PersonModel> people;
  final String? selectedPersonId;
  final Map<String, List<PersonOrderItem>> personOrders;
  final Map<String, double> itemPrices;
  final List<MenuItemModel> restaurantMenuItems;
  final String groupImagePath;

  // ─── Derived Helpers ───
  // ... (rest unchanged but including copyWith updates)

  PersonModel? get selectedPerson {
    if (selectedPersonId == null) return null;
    try {
      return people.firstWhere((p) => p.id == selectedPersonId);
    } catch (_) {
      return null;
    }
  }

  List<PersonOrderItem> get selectedPersonItems =>
      selectedPersonId == null ? [] : (personOrders[selectedPersonId!] ?? []);

  int personItemCount(String personId) =>
      (personOrders[personId] ?? []).length;

  int get totalItemCount {
    int count = 0;
    for (final items in personOrders.values) {
      for (final item in items) {
        count += item.quantity;
      }
    }
    return count;
  }

  List<UniqueItemInfo> get uniqueItems {
    final map = <String, ({String displayName, int totalQty})>{};
    for (final items in personOrders.values) {
      for (final item in items) {
        final key = item.name.toLowerCase().trim();
        final existing = map[key];
        if (existing != null) {
          map[key] =
              (displayName: existing.displayName, totalQty: existing.totalQty + item.quantity);
        } else {
          map[key] = (displayName: item.name, totalQty: item.quantity);
        }
      }
    }
    return map.entries
        .map((e) => UniqueItemInfo(
              name: e.value.displayName,
              totalQuantity: e.value.totalQty,
              unitPrice: itemPrices[e.key] ?? 0,
            ))
        .toList();
  }

  int get uniqueItemCount => uniqueItems.length;

  double get total {
    double sum = 0;
    for (final items in personOrders.values) {
      for (final item in items) {
        final price = itemPrices[item.name.toLowerCase().trim()] ?? 0;
        sum += price * item.quantity;
      }
    }
    return sum;
  }

  double personTotal(String personId) {
    final items = personOrders[personId] ?? [];
    return items.fold(0.0, (sum, item) {
      final price = itemPrices[item.name.toLowerCase().trim()] ?? 0;
      return sum + price * item.quantity;
    });
  }

  bool get allPricesSet =>
      uniqueItems.isNotEmpty &&
      uniqueItems.every((item) => item.unitPrice > 0);

  BillCreationState copyWith({
    String? title,
    String? restaurantId,
    List<PersonModel>? people,
    String? selectedPersonId,
    Map<String, List<PersonOrderItem>>? personOrders,
    Map<String, double>? itemPrices,
    List<MenuItemModel>? restaurantMenuItems,
    String? groupImagePath,
    bool clearSelectedPerson = false,
  }) {
    return BillCreationState(
      title: title ?? this.title,
      restaurantId: restaurantId ?? this.restaurantId,
      people: people ?? this.people,
      selectedPersonId: clearSelectedPerson
          ? null
          : (selectedPersonId ?? this.selectedPersonId),
      personOrders: personOrders ?? this.personOrders,
      itemPrices: itemPrices ?? this.itemPrices,
      restaurantMenuItems: restaurantMenuItems ?? this.restaurantMenuItems,
      groupImagePath: groupImagePath ?? this.groupImagePath,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Notifier
// ─────────────────────────────────────────────────────────────────────────────

class BillCreationNotifier extends StateNotifier<BillCreationState> {
  BillCreationNotifier(this.ref) : super(const BillCreationState());

  final Ref ref;

  void startNewBill() => state = const BillCreationState();

  void startNewBillFromRestaurant(RestaurantModel restaurant) {
    state = BillCreationState(
      title: restaurant.name,
      restaurantId: restaurant.id,
      restaurantMenuItems: restaurant.menuItems,
    );
  }

  void setTitle(String title) => state = state.copyWith(title: title);

  void clearAll() => state = BillCreationState(
        title: state.title,
        restaurantId: state.restaurantId,
        restaurantMenuItems: state.restaurantMenuItems,
      );

  // ─── People ───

  void addPerson(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (state.people.any(
        (e) => e.name.toLowerCase() == trimmed.toLowerCase())) {
      return;
    }

    final person = PersonModel(
      id: const Uuid().v4(),
      name: trimmed,
      lastUsedAt: DateTime.now(),
    );

    final newPeople = [...state.people, person];
    final newOrders =
        Map<String, List<PersonOrderItem>>.from(state.personOrders);
    newOrders[person.id] = [];

    state = state.copyWith(
      people: newPeople,
      personOrders: newOrders,
      selectedPersonId: state.selectedPersonId ?? person.id,
    );

    ref.read(settingsRepositoryProvider).saveRecentPerson(person);
  }

  void addPersonFromRecent(PersonModel person) {
    if (state.people.any((e) =>
        e.id == person.id ||
        e.name.toLowerCase() == person.name.toLowerCase())) {
      return;
    }

    final updatedPerson = PersonModel(
      id: person.id,
      name: person.name,
      lastUsedAt: DateTime.now(),
    );

    final newPeople = [...state.people, updatedPerson];
    final newOrders =
        Map<String, List<PersonOrderItem>>.from(state.personOrders);
    newOrders[updatedPerson.id] = [];

    state = state.copyWith(
      people: newPeople,
      personOrders: newOrders,
      selectedPersonId: state.selectedPersonId ?? updatedPerson.id,
    );

    ref.read(settingsRepositoryProvider).saveRecentPerson(updatedPerson);
  }

  void removePerson(String id) {
    final updatedPeople = state.people.where((e) => e.id != id).toList();
    final newOrders =
        Map<String, List<PersonOrderItem>>.from(state.personOrders);
    newOrders.remove(id);

    String? newSelected = state.selectedPersonId;
    if (newSelected == id) {
      newSelected = updatedPeople.isNotEmpty ? updatedPeople.first.id : null;
    }

    state = state.copyWith(
      people: updatedPeople,
      personOrders: newOrders,
      selectedPersonId: newSelected,
      clearSelectedPerson: newSelected == null,
    );
  }

  void selectPerson(String personId) =>
      state = state.copyWith(selectedPersonId: personId);

  // ─── Items (per person, name only) ───

  void addItemToPerson(String personId, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final newOrders =
        Map<String, List<PersonOrderItem>>.from(state.personOrders);
    final items = List<PersonOrderItem>.from(newOrders[personId] ?? []);

    // If item already exists for this person → increment quantity
    final idx =
        items.indexWhere((e) => e.name.toLowerCase() == trimmed.toLowerCase());
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity + 1);
    } else {
      items.add(PersonOrderItem(id: const Uuid().v4(), name: trimmed));
    }

    newOrders[personId] = items;
    state = state.copyWith(personOrders: newOrders);
  }

  void removeItemFromPerson(String personId, String itemId) {
    final newOrders =
        Map<String, List<PersonOrderItem>>.from(state.personOrders);
    final items = List<PersonOrderItem>.from(newOrders[personId] ?? []);
    items.removeWhere((e) => e.id == itemId);
    newOrders[personId] = items;
    state = state.copyWith(personOrders: newOrders);
  }

  void incrementItemQuantity(String personId, String itemId) =>
      _changeQty(personId, itemId, 1);

  void decrementItemQuantity(String personId, String itemId) =>
      _changeQty(personId, itemId, -1);

  void _changeQty(String personId, String itemId, int delta) {
    final newOrders =
        Map<String, List<PersonOrderItem>>.from(state.personOrders);
    final items = List<PersonOrderItem>.from(newOrders[personId] ?? []);
    final idx = items.indexWhere((e) => e.id == itemId);
    if (idx < 0) return;
    final newQty = items[idx].quantity + delta;
    if (newQty < 1) return;
    items[idx] = items[idx].copyWith(quantity: newQty);
    newOrders[personId] = items;
    state = state.copyWith(personOrders: newOrders);
  }

  // ─── Suggestions ───

  /// Items from other people's orders + restaurant menu for autocomplete.
  List<String> getSuggestions(String query) {
    final seen = <String>{};
    final suggestions = <String>[];

    // From restaurant menu
    for (final menuItem in state.restaurantMenuItems) {
      final key = menuItem.name.toLowerCase().trim();
      if (!seen.contains(key)) {
        seen.add(key);
        suggestions.add(menuItem.name);
      }
    }

    // From all people's orders
    for (final items in state.personOrders.values) {
      for (final item in items) {
        final key = item.name.toLowerCase().trim();
        if (!seen.contains(key)) {
          seen.add(key);
          suggestions.add(item.name);
        }
      }
    }

    if (query.trim().isEmpty) return suggestions;

    return suggestions
        .where((s) => s.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // ─── Pricing (Step 2) ───

  void setItemPrice(String itemName, double price) {
    final key = itemName.toLowerCase().trim();
    final newPrices = Map<String, double>.from(state.itemPrices);
    newPrices[key] = price;
    state = state.copyWith(itemPrices: newPrices);
  }

  /// Pre-fill prices from restaurant menu if available.
  void prefillPricesFromMenu() {
    final newPrices = Map<String, double>.from(state.itemPrices);
    for (final menuItem in state.restaurantMenuItems) {
      final key = menuItem.name.toLowerCase().trim();
      if (!newPrices.containsKey(key) || newPrices[key] == 0) {
        newPrices[key] = menuItem.price;
      }
    }
    state = state.copyWith(itemPrices: newPrices);
  }

  // ─── Summary Helpers ───

  /// Per-person shares with item details (uses global prices).
  Map<String, (List<({String name, int quantity, double unitPrice, double total})>, double)>
      calculateShares() {
    final shares =
        <String, (List<({String name, int quantity, double unitPrice, double total})>, double)>{};

    for (final person in state.people) {
      final items = state.personOrders[person.id] ?? [];
      final detailedItems = items.map((item) {
        final price = state.itemPrices[item.name.toLowerCase().trim()] ?? 0;
        return (
          name: item.name,
          quantity: item.quantity,
          unitPrice: price,
          total: price * item.quantity,
        );
      }).toList();
      final total = detailedItems.fold(0.0, (sum, i) => sum + i.total);
      shares[person.id] = (detailedItems, total);
    }

    return shares;
  }

  void setGroupImagePath(String path) {
    state = state.copyWith(groupImagePath: path);
  }

  // ─── Persistence ───

  Future<void> saveBill() async {
    final billItems = <BillItemModel>[];

    for (final entry in state.personOrders.entries) {
      final personId = entry.key;
      for (final item in entry.value) {
        final price = state.itemPrices[item.name.toLowerCase().trim()] ?? 0;
        billItems.add(BillItemModel(
          id: item.id,
          name: item.name,
          price: price,
          quantity: item.quantity,
          orderedBy: [personId],
          isShared: false,
        ));
      }
    }

    final bill = BillModel(
      id: const Uuid().v4(),
      title:
          state.title.trim().isNotEmpty ? state.title.trim() : 'فاتورة طلعتنا',
      createdAt: DateTime.now(),
      people: state.people,
      items: billItems,
      restaurantId: state.restaurantId,
      groupImagePath: state.groupImagePath,
    );

    await ref.read(billRepositoryProvider).save(bill);

    // Auto-update restaurant menu items if bill was created under a restaurant
    if (state.restaurantId != null) {
      try {
        final restaurantRepo = ref.read(restaurantRepositoryProvider);
        final restaurant = await restaurantRepo.getById(state.restaurantId!);
        if (restaurant != null) {
          final existingMenuNames = restaurant.menuItems
              .map((mi) => mi.name.toLowerCase().trim())
              .toSet();
          
          final newMenuItems = List<MenuItemModel>.from(restaurant.menuItems);
          var updated = false;

          for (final item in billItems) {
            final lowerName = item.name.toLowerCase().trim();
            if (!existingMenuNames.contains(lowerName)) {
              newMenuItems.add(MenuItemModel(
                id: const Uuid().v4(),
                name: item.name.trim(),
                price: item.price,
              ));
              existingMenuNames.add(lowerName);
              updated = true;
            }
          }

          if (updated) {
            final updatedRestaurant = restaurant.copyWith(
              menuItems: newMenuItems,
              updatedAt: DateTime.now(),
            );
            await restaurantRepo.save(updatedRestaurant);
            ref.invalidate(recentRestaurantsProvider);
            ref.invalidate(restaurantsProvider);
            ref.invalidate(restaurantByIdProvider(state.restaurantId!));
          }
        }
      } catch (_) {}
    }

    for (final person in state.people) {
      ref.read(settingsRepositoryProvider).saveRecentPerson(
            PersonModel(
                id: person.id, name: person.name, lastUsedAt: DateTime.now()),
          );
    }

    startNewBill();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Providers
// ─────────────────────────────────────────────────────────────────────────────

final billCreationProvider =
    StateNotifierProvider<BillCreationNotifier, BillCreationState>((ref) {
  return BillCreationNotifier(ref);
});

final recentPeopleProvider = FutureProvider<List<PersonModel>>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.getRecentPeople();
});
