import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/extensions/date_extensions.dart';
import 'package:tal3etna/core/localization/app_strings.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/core/widgets/empty_state.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_providers.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_creation_notifier.dart';

class BillsScreen extends ConsumerWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(billsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.billsTitle),
        automaticallyImplyLeading: false, // Shell page
      ),
      body: SafeArea(
        child: billsAsync.when(
          data: (bills) {
            if (bills.isEmpty) {
              return EmptyState(
                icon: Icons.receipt_long_rounded,
                title: AppStrings.noBills,
                subtitle: AppStrings.noBillsHint,
                action: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(billCreationProvider.notifier).startNewBill();
                    context.push(AppRoutes.createBill);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(AppStrings.createNewBill),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 48),
                  ),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: bills.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final bill = bills[index];

                return InkWell(
                  onTap: () {
                    context.push(
                      AppRoutes.billDetail.replaceFirst(':id', bill.id),
                    );
                  },
                  borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                  child: Ink(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.seed.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.receipt_long_rounded,
                            color: AppColors.seed,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bill.title,
                                style: context.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.people_alt_rounded, size: 14, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${bill.people.length} أشخاص',
                                    style: context.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    bill.createdAt.toRelativeDate(),
                                    style: context.textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              bill.total.toCurrency(),
                              style: context.textTheme.titleMedium?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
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
          ref.read(billCreationProvider.notifier).startNewBill();
          context.push(AppRoutes.createBill);
        },
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
