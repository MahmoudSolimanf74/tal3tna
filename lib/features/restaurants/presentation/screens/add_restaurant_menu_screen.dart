import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/localization/app_strings.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/core/widgets/app_text_field.dart';
import 'package:tal3etna/core/widgets/empty_state.dart';
import 'package:tal3etna/core/widgets/menu_item_tile.dart';
import 'package:tal3etna/features/restaurants/data/models/menu_item_model.dart';
import 'package:tal3etna/features/restaurants/data/models/restaurant_model.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/add_restaurant_notifier.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';

class AddRestaurantMenuScreen extends ConsumerStatefulWidget {
  const AddRestaurantMenuScreen({super.key});

  @override
  ConsumerState<AddRestaurantMenuScreen> createState() => _AddRestaurantMenuScreenState();
}

class _AddRestaurantMenuScreenState extends ConsumerState<AddRestaurantMenuScreen> {
  void _showAddItemBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.cardRadius)),
      ),
      builder: (context) => const _AddItemBottomSheet(),
    );
  }

  Future<void> _onSave() async {
    final draft = ref.read(addRestaurantProvider);
    if (!draft.hasName) {
      context.showAppSnackBar('يرجى إدخال اسم المطعم أولاً', isError: true);
      return;
    }
    if (!draft.hasMenuItems) {
      context.showAppSnackBar('يرجى إضافة صنف واحد على الأقل في القائمة', isError: true);
      return;
    }

    final restaurant = RestaurantModel(
      id: const Uuid().v4(),
      name: draft.name,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      menuItems: draft.menuItems,
    );

    try {
      await ref.read(restaurantRepositoryProvider).save(restaurant);
      if (mounted) {
        context.showAppSnackBar(AppStrings.restaurantSaved);
        ref.read(addRestaurantProvider.notifier).reset();
        // Go back to the restaurants route or home
        while (context.canPop()) {
          context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        context.showAppSnackBar('حدث خطأ أثناء الحفظ: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(addRestaurantProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(draft.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton(
            onPressed: draft.hasMenuItems ? _onSave : null,
            child: Text(
              AppStrings.save,
              style: TextStyle(
                color: draft.hasMenuItems ? AppColors.accent : AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.menuItemsTitle,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppStrings.menuItemsSubtitle,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: draft.menuItems.isEmpty
                  ? EmptyState(
                      icon: Icons.menu_book_rounded,
                      title: AppStrings.noMenuItems,
                      subtitle: AppStrings.noMenuItemsHint,
                      action: ElevatedButton.icon(
                        onPressed: () => _showAddItemBottomSheet(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(AppStrings.addMenuItem),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(200, 48),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      itemCount: draft.menuItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = draft.menuItems[index];
                        return MenuItemTile(
                          item: item,
                          onDelete: () {
                            ref.read(addRestaurantProvider.notifier).removeMenuItem(item.id);
                          },
                        );
                      },
                    ),
            ),
            if (draft.menuItems.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showAddItemBottomSheet(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(AppStrings.addMenuItem),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _onSave,
                        child: const Text(AppStrings.save),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddItemBottomSheet extends ConsumerStatefulWidget {
  const _AddItemBottomSheet();

  @override
  ConsumerState<_AddItemBottomSheet> createState() => _AddItemBottomSheetState();
}

class _AddItemBottomSheetState extends ConsumerState<_AddItemBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _onAdd() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final price = double.parse(_priceController.text.replaceAll(',', '.'));

    final id = const Uuid().v4();
    ref.read(addRestaurantProvider.notifier).addMenuItem(
          MenuItemModel(id: id, name: name, price: price),
        );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.addMenuItem,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => context.pop(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _nameController,
              label: AppStrings.menuItemName,
              hint: AppStrings.menuItemNameHint,
              prefixIcon: Icons.fastfood_rounded,
              autofocus: true,
              textInputAction: TextInputAction.next,
              validator: AppTextField.requiredValidator,
            ),
            const SizedBox(height: 16),
            PriceTextField(
              controller: _priceController,
              onSubmitted: (_) => _onAdd(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _onAdd,
              child: const Text('إضافة لقائمة الطعام'),
            ),
          ],
        ),
      ),
    );
  }
}
