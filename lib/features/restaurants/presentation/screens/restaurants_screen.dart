import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/localization/app_strings.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/core/widgets/empty_state.dart';
import 'package:tal3etna/core/widgets/restaurant_card.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/add_restaurant_notifier.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/restaurant_providers.dart';

class RestaurantsScreen extends ConsumerWidget {
  const RestaurantsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurantsAsync = ref.watch(restaurantsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.navRestaurants),
        automaticallyImplyLeading: false, // Shell screen, no back button
      ),
      body: SafeArea(
        child: restaurantsAsync.when(
          data: (restaurants) {
            if (restaurants.isEmpty) {
              return EmptyState(
                icon: Icons.restaurant_outlined,
                title: AppStrings.noRestaurants,
                subtitle: AppStrings.noRestaurantsHint,
                action: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(addRestaurantProvider.notifier).reset();
                    context.push(AppRoutes.addRestaurant);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(AppStrings.addRestaurant),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 48),
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: restaurants.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final restaurant = restaurants[index];
                return RestaurantCard(
                  restaurant: restaurant,
                  width: double.infinity,
                  onTap: () => context.push(
                    AppRoutes.restaurantDetail.replaceFirst(':id', restaurant.id),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'حدث خطأ',
            subtitle: err.toString(),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(addRestaurantProvider.notifier).reset();
          context.push(AppRoutes.addRestaurant);
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
