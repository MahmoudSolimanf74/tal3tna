import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/localization/app_strings.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/core/widgets/empty_state.dart';
import 'package:tal3etna/core/widgets/menu_item_tile.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/restaurant_providers.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_creation_notifier.dart';

class RestaurantDetailScreen extends ConsumerWidget {
  const RestaurantDetailScreen({
    super.key,
    required this.restaurantId,
  });

  final String restaurantId;

  Future<void> _deleteRestaurant(BuildContext context, WidgetRef ref, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteRestaurant),
        content: Text('هل أنت متأكد من حذف مطعم "$name"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(restaurantRepositoryProvider).delete(restaurantId);
        if (context.mounted) {
          context.showAppSnackBar('تم حذف المطعم');
          context.pop();
        }
      } catch (e) {
        if (context.mounted) {
          context.showAppSnackBar('فشل حذف المطعم: $e', isError: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurantAsync = ref.watch(restaurantByIdProvider(restaurantId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المطعم'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => context.pop(),
        ),
        actions: restaurantAsync.maybeWhen(
          data: (restaurant) => restaurant == null
              ? null
              : [
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                    onPressed: () => _deleteRestaurant(context, ref, restaurant.name),
                    tooltip: AppStrings.deleteRestaurant,
                  ),
                ],
          orElse: () => null,
        ),
      ),
      body: SafeArea(
        child: restaurantAsync.when(
          data: (restaurant) {
            if (restaurant == null) {
              return const EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'المطعم غير موجود',
                subtitle: 'ربما تم حذفه مسبقاً',
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.seed.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.restaurant_rounded,
                          size: 32,
                          color: AppColors.seed,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              restaurant.name,
                              style: context.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${restaurant.itemCount} ${AppStrings.menuItems}',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Text(
                    AppStrings.menuItemsTitle,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: restaurant.menuItems.isEmpty
                      ? const EmptyState(
                          icon: Icons.menu_book_rounded,
                          title: 'قائمة الطعام فارغة',
                          subtitle: 'لا توجد عناصر مضافة إلى هذا المطعم',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: restaurant.menuItems.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = restaurant.menuItems[index];
                            return MenuItemTile(item: item);
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ref.read(billCreationProvider.notifier).startNewBillFromRestaurant(restaurant);
                      context.push(AppRoutes.createBill);
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(AppStrings.createBillFromRestaurant),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.seed,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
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
    );
  }
}
