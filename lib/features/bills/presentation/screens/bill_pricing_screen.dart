import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/extensions/date_extensions.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_creation_notifier.dart';

class BillPricingScreen extends ConsumerStatefulWidget {
  const BillPricingScreen({super.key});

  @override
  ConsumerState<BillPricingScreen> createState() => _BillPricingScreenState();
}

class _BillPricingScreenState extends ConsumerState<BillPricingScreen> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onContinueToSummary() {
    final draft = ref.read(billCreationProvider);
    final notifier = ref.read(billCreationProvider.notifier);

    // Validate that all prices are entered
    for (final item in draft.uniqueItems) {
      final text = _controllers[item.name.toLowerCase()]?.text.trim();
      final price = text != null ? double.tryParse(text.replaceAll(',', '.')) : null;
      if (price == null || price <= 0) {
        context.showAppSnackBar('الرجاء إدخال سعر صحيح لكل الأصناف', isError: true);
        return;
      }
      notifier.setItemPrice(item.name, price);
    }

    context.push(AppRoutes.billSummary);
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(billCreationProvider);
    final notifier = ref.read(billCreationProvider.notifier);
    final uniqueItems = draft.uniqueItems;

    // Prefill controller values
    for (final item in uniqueItems) {
      final key = item.name.toLowerCase();
      if (!_controllers.containsKey(key)) {
        final currentPrice = draft.itemPrices[key];
        _controllers[key] = TextEditingController(
          text: (currentPrice != null && currentPrice > 0)
              ? currentPrice.toStringAsFixed(2)
              : '',
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Column(
          children: [
            Text(
              draft.title.isNotEmpty ? draft.title : 'فاتورة جديدة',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'الخطوة ٢ من ٣ · تسعير الأصناف',
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.seed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header stats
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardElevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${uniqueItems.length} عناصر فريدة',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.seed,
                      ),
                    ),
                    Text(
                      '${draft.totalItemCount} طلبات إجمالاً',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'أدخلي سعر الوحدة الظاهر في الإيصال.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Item pricing inputs
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                itemCount: uniqueItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = uniqueItems[index];
                  final controller = _controllers[item.name.toLowerCase()]!;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Text(
                              'الكمية الإجمالية: ${item.totalQuantity}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppColors.inputFill,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.attach_money_rounded,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: controller,
                                keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true),
                                textInputAction: index == uniqueItems.length - 1
                                    ? TextInputAction.done
                                    : TextInputAction.next,
                                decoration: const InputDecoration(
                                  hintText: '0.00',
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                ),
                                onChanged: (value) {
                                  final val = double.tryParse(
                                      value.replaceAll(',', '.'));
                                  if (val != null) {
                                    notifier.setItemPrice(item.name, val);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Continue
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: const Border(
                  top: BorderSide(color: AppColors.divider),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _onContinueToSummary,
                child: const Text('متابعة التلخيص ←'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
