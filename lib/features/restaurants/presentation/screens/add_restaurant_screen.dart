import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/localization/app_strings.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/widgets/app_text_field.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/add_restaurant_notifier.dart';

class AddRestaurantScreen extends ConsumerStatefulWidget {
  const AddRestaurantScreen({super.key});

  @override
  ConsumerState<AddRestaurantScreen> createState() => _AddRestaurantScreenState();
}

class _AddRestaurantScreenState extends ConsumerState<AddRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(addRestaurantProvider);
    _nameController = TextEditingController(text: draft.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;
    ref.read(addRestaurantProvider.notifier).setName(_nameController.text.trim());
    context.push(AppRoutes.addRestaurantMenu);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.addRestaurant),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Text(
                  AppStrings.restaurantName,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'احفظ اسم المطعم عشان تقدر تختار عناصره بسرعة لاحقاً',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 32),
                AppTextField(
                  controller: _nameController,
                  label: AppStrings.restaurantName,
                  hint: AppStrings.restaurantNameHint,
                  prefixIcon: Icons.storefront_rounded,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _onNext(),
                  validator: AppTextField.requiredValidator,
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _onNext,
                  child: const Text(AppStrings.next),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
