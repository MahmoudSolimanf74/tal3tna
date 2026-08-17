import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/localization/app_strings.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/core/widgets/app_text_field.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_creation_notifier.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_providers.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/restaurant_providers.dart';
import 'package:tal3etna/features/restaurants/presentation/providers/add_restaurant_notifier.dart';
import 'package:tal3etna/features/settings/data/models/app_settings_model.dart';
import 'package:tal3etna/shared/data/local/hive_service.dart';
import 'package:tal3etna/shared/data/models/person_model.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final name = ref.read(userNameProvider);
      _nameController.text = name;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfileName() async {
    if (!_formKey.currentState!.validate()) return;

    final currentSettings = ref.read(settingsProvider).value ?? AppSettingsModel();
    final updatedSettings = currentSettings.copyWith(userName: _nameController.text.trim());

    try {
      await ref.read(settingsRepositoryProvider).saveSettings(updatedSettings);
      ref.invalidate(settingsProvider);
      if (mounted) {
        context.showAppSnackBar('تم تحديث الاسم بنجاح');
        FocusScope.of(context).unfocus();
      }
    } catch (e) {
      if (mounted) {
        context.showAppSnackBar('فشل تحديث الاسم: $e', isError: true);
      }
    }
  }

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        final currentSettings = ref.read(settingsProvider).value ?? AppSettingsModel();
        final updatedSettings = currentSettings.copyWith(profileImagePath: pickedFile.path);
        
        await ref.read(settingsRepositoryProvider).saveSettings(updatedSettings);
        ref.invalidate(settingsProvider);
        if (mounted) {
          context.showAppSnackBar('تم تحديث صورة الملف الشخصي');
        }
      }
    } catch (e) {
      if (mounted) {
        context.showAppSnackBar('حدث خطأ أثناء اختيار الصورة: $e', isError: true);
      }
    }
  }

  void _showEditPersonDialog(PersonModel person) {
    final controller = TextEditingController(text: person.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل اسم الصديق'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'الاسم الجديد'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                final updated = PersonModel(
                  id: person.id,
                  name: newName,
                  lastUsedAt: person.lastUsedAt,
                );
                await ref.read(settingsRepositoryProvider).saveRecentPerson(updated);
                ref.invalidate(recentPeopleProvider);
                if (ctx.mounted) Navigator.of(ctx).pop();
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _deletePerson(PersonModel person) async {
    await HiveService.recentPeopleBox.delete(person.id);
    ref.invalidate(recentPeopleProvider);
    if (mounted) {
      context.showAppSnackBar('تم حذف الصديق بنجاح');
    }
  }

  @override
  Widget build(BuildContext context) {
    final billsCount = ref.watch(billsProvider).maybeWhen(
          data: (list) => list.length,
          orElse: () => 0,
        );
    final restaurantsCount = ref.watch(restaurantsProvider).maybeWhen(
          data: (list) => list.length,
          orElse: () => 0,
        );
    final recentPeopleAsync = ref.watch(recentPeopleProvider);
    final profileImagePath = ref.watch(profileImagePathProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.profileTitle),
        automaticallyImplyLeading: false, // Shell page
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile Avatar/Greeting Header
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _pickProfileImage,
                        child: Stack(
                          children: [
                            Container(
                              width: 86,
                              height: 86,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.seed.withValues(alpha: 0.3),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: CircleAvatar(
                                  radius: 40,
                                  backgroundColor: AppColors.surface,
                                  backgroundImage: profileImagePath.isNotEmpty
                                      ? FileImage(File(profileImagePath))
                                      : null,
                                  child: profileImagePath.isEmpty
                                      ? const Icon(Icons.person_rounded, size: 44, color: AppColors.seed)
                                      : null,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: AppColors.seed,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _nameController.text.isNotEmpty ? _nameController.text : 'مستخدم طلعتنا',
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'عضو شلة التقسيم السريع 🚀',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Statistics Section
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'الفواتير المكتملة',
                        value: '$billsCount',
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.seed,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StatCard(
                        title: 'المطاعم المحفوظة',
                        value: '$restaurantsCount',
                        icon: Icons.storefront_rounded,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Settings Cards
                Text(
                  'إعدادات الحساب',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _nameController,
                        label: AppStrings.yourName,
                        hint: AppStrings.yourNameHint,
                        prefixIcon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _saveProfileName(),
                        validator: AppTextField.requiredValidator,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _saveProfileName,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.seed.withValues(alpha: 0.15),
                          foregroundColor: AppColors.seed,
                          elevation: 0,
                        ),
                        child: const Text('تحديث الاسم'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Recent People Management Settings
                Text(
                  'إدارة الأصدقاء المحفوظين',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                recentPeopleAsync.when(
                  data: (people) {
                    if (people.isEmpty) {
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: const Center(
                          child: Text(
                            'لا يوجد أصدقاء محفوظون بعد',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      );
                    }
                    return Container(
                      height: 240,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: people.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, idx) {
                          final person = people[idx];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.seed.withValues(alpha: 0.1),
                              child: Text(
                                person.name.characters.first.toUpperCase(),
                                style: const TextStyle(
                                    color: AppColors.seed, fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(
                              person.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_rounded, color: AppColors.seed),
                                  onPressed: () => _showEditPersonDialog(person),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_forever_rounded, color: AppColors.error),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: Text('حذف ${person.name}؟'),
                                        content: const Text('سيتم إزالة هذا الشخص من قائمة الاقتراحات السريعة.'),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.of(ctx).pop(),
                                            child: const Text('إلغاء'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              _deletePerson(person);
                                              Navigator.of(ctx).pop();
                                            },
                                            style: TextButton.styleFrom(foregroundColor: AppColors.error),
                                            child: const Text('حذف'),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, _) => Center(child: Text('خطأ: $err')),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: context.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: context.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
