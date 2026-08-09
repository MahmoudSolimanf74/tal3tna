import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/localization/app_strings.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/core/widgets/action_card.dart';
import 'package:tal3etna/core/widgets/empty_state.dart';
import 'package:tal3etna/core/widgets/restaurant_card.dart';
import 'package:tal3etna/core/widgets/section_header.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/restaurant_providers.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/add_restaurant_notifier.dart';

import 'dart:io';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.greetingMorning;
    if (hour < 17) return AppStrings.greetingAfternoon;
    if (hour < 21) return AppStrings.greetingEvening;
    return AppStrings.greetingDefault;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final restaurants = ref.watch(recentRestaurantsProvider);
    final userName = ref.watch(userNameProvider);
    final profileImagePath = ref.watch(profileImagePathProvider);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: _HomeHeader(
                greeting: _greeting(),
                userName: userName,
                profileImagePath: profileImagePath,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  ActionCard(
                    title: AppStrings.createNewBill,
                    subtitle: AppStrings.createNewBillSubtitle,
                    icon: Icons.receipt_long_rounded,
                    gradient: AppColors.primaryGradient,
                    onTap: () => context.push(AppRoutes.createBill),
                  ),
                  const SizedBox(height: 12),
                  ActionCard(
                    title: AppStrings.addRestaurant,
                    subtitle: AppStrings.addRestaurantSubtitle,
                    icon: Icons.restaurant_rounded,
                    gradient: AppColors.accentGradient,
                    onTap: () {
                      ref.read(addRestaurantProvider.notifier).reset();
                      context.push(AppRoutes.addRestaurant);
                    },
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: SectionHeader(
                title: AppStrings.savedRestaurants,
                actionLabel: '', 
                onActionTap: () {},
              ),
            ),
          ),
          restaurants.when(
            data: (list) {
              if (list.isEmpty) {
                return SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.restaurant_outlined,
                    title: AppStrings.noRestaurants,
                    subtitle: AppStrings.noRestaurantsHint,
                    action: TextButton.icon(
                      onPressed: () {
                        ref.read(addRestaurantProvider.notifier).reset();
                        context.push(AppRoutes.addRestaurant);
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(AppStrings.addRestaurant),
                    ),
                  ),
                );
              }
              return SliverToBoxAdapter(
                child: SizedBox(
                  height: 170,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final restaurant = list[index];
                      return RestaurantCard(
                        restaurant: restaurant,
                        onTap: () => context.push(
                          AppRoutes.restaurantDetail.replaceFirst(':id', restaurant.id),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.error_outline_rounded,
                title: 'حدث خطأ',
                subtitle: e.toString(),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.greeting,
    required this.userName,
    required this.profileImagePath,
  });

  final String greeting;
  final String userName;
  final String profileImagePath;

  @override
  Widget build(BuildContext context) {
    final displayName = userName.isNotEmpty ? '، $userName' : '';
    final initial = userName.isNotEmpty ? userName.characters.first.toUpperCase() : 'ط';

    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.seed.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: CircleAvatar(
              backgroundColor: AppColors.surface,
              backgroundImage: profileImagePath.isNotEmpty ? FileImage(File(profileImagePath)) : null,
              child: profileImagePath.isEmpty
                  ? Text(
                      initial,
                      style: const TextStyle(
                        color: AppColors.seed,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting$displayName 👋',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.homeSubtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
