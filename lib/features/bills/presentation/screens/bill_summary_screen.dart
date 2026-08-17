import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/extensions/date_extensions.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart' as path_provider;
import 'package:image_picker/image_picker.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_creation_notifier.dart';

class BillSummaryScreen extends ConsumerWidget {
  const BillSummaryScreen({super.key});

  String _generateShareText(BillCreationState draft,
      Map<String, (List<({String name, int quantity, double unitPrice, double total})>, double)> shares) {
    final buffer = StringBuffer();
    final title = draft.title.isNotEmpty ? draft.title : 'فاتورة طلعتنا';
    buffer.writeln('🧾 طلعتنا: $title');
    buffer.writeln('الإجمالي: ${draft.total.toCurrency()}');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━');

    if (draft.uniqueItems.isNotEmpty) {
      buffer.writeln('📦 الأصناف المطلوبة بالكامِل:');
      for (final item in draft.uniqueItems) {
        buffer.writeln('  • ${item.name} × ${item.totalQuantity}: ${item.total.toCurrency()}');
      }
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━');
    }

    for (final person in draft.people) {
      final personShare = shares[person.id];
      if (personShare == null) continue;

      buffer.writeln('👤 ${person.name}: ${personShare.$2.toCurrency()}');
      for (final item in personShare.$1) {
        final qtyLabel = item.quantity > 1 ? ' ×${item.quantity}' : '';
        buffer.writeln('  • ${item.name}$qtyLabel: ${item.total.toCurrency()}');
      }
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━');
    }

    buffer.writeln('تم التقسيم بسرعة عبر تطبيق طلعتنا 🚀');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(billCreationProvider);
    final notifier = ref.read(billCreationProvider.notifier);
    final shares = notifier.calculateShares();

    Future<void> shareSummary() async {
      final shareText = _generateShareText(draft, shares);
      await Share.share(shareText);
    }

    Future<void> saveAndClose() async {
      try {
        final picker = ImagePicker();
        final wantPhoto = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('هل تريد إضافة صورة للشلة؟ 📸'),
            content: const Text('يمكنك التقاط أو اختيار صورة لتوثيق طلعتكم وحفظها مع تفاصيل هذه الفاتورة.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('لاحقاً'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('نعم، التقط صورة'),
              ),
            ],
          ),
        );

        if (!context.mounted) return;

        if (wantPhoto == true) {
          final source = await showDialog<ImageSource>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('اختيار مصدر الصورة'),
              content: const Text('هل تود التقاط صورة الآن بالكاميرا أم اختيار صورة من الاستوديو؟'),
              actions: [
                TextButton.icon(
                  onPressed: () => Navigator.of(ctx).pop(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('الكاميرا'),
                ),
                TextButton.icon(
                  onPressed: () => Navigator.of(ctx).pop(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('الاستوديو'),
                ),
              ],
            ),
          );

          if (source != null) {
            final pickedFile = await picker.pickImage(source: source);
            if (pickedFile != null) {
              final appDir = await path_provider.getApplicationDocumentsDirectory();
              final targetDir = Directory('${appDir.path}/group_images');
              if (!await targetDir.exists()) {
                await targetDir.create(recursive: true);
              }
              
              final fileName = 'group_${DateTime.now().millisecondsSinceEpoch}.jpg';
              final targetFile = File('${targetDir.path}/$fileName');
              await File(pickedFile.path).copy(targetFile.path);
              
              notifier.setGroupImagePath(targetFile.path);
            }
          }
        }

        await notifier.saveBill();
        if (context.mounted) {
          context.showAppSnackBar('تم حفظ الفاتورة بنجاح');
          context.go(AppRoutes.home);
        }
      } catch (e) {
        if (context.mounted) {
          context.showAppSnackBar('فشل حفظ الفاتورة: $e', isError: true);
        }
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
              'الخطوة ٣ من ٣ · الملخص',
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
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Bill Header Card (Dark Theme Style Header)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppColors.darkGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.cardDark.withValues(alpha: 0.15),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'إجمالي الفاتورة',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              draft.total.toCurrency(),
                              style: context.textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 32,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.people_alt_rounded,
                                      color: AppColors.textSecondary, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${draft.people.length} أشخاص · ${draft.totalItemCount} عناصر',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Full Bill Breakdown inside the dark card
                            if (draft.uniqueItems.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              const Divider(color: Colors.white24, height: 1),
                              const SizedBox(height: 14),
                              const Row(
                                children: [
                                  Icon(Icons.receipt_long_rounded,
                                      color: AppColors.accent, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'تفاصيل الفاتورة الكلية',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  children: draft.uniqueItems.map((item) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '• ${item.name} × ${item.totalQuantity}',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            item.total.toCurrency(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      child: Text(
                        'من يدفع كم؟',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Per-Person Breakdown
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: draft.people.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final person = draft.people[index];
                        final personShare = shares[person.id];

                        if (personShare == null) return const SizedBox.shrink();

                        final items = personShare.$1;
                        final total = personShare.$2;
                        final initial =
                            person.name.characters.first.toUpperCase();

                        return Card(
                          color: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: AppColors.divider),
                          ),
                          child: Theme(
                            data: Theme.of(context)
                                .copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              initiallyExpanded: false,
                              leading: CircleAvatar(
                                radius: 20,
                                backgroundColor: AppColors.avatarColor(index)
                                    .withValues(alpha: 0.12),
                                child: Text(
                                  initial,
                                  style: TextStyle(
                                    color: AppColors.avatarColor(index),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                person.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Text(
                                '${items.length} عناصر',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Text(
                                total.toCurrency(),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              childrenPadding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              children: items.isEmpty
                                  ? [
                                      const Text(
                                        'لا توجد أصناف',
                                        style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontStyle: FontStyle.italic),
                                      )
                                    ]
                                  : items.map((item) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 6),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${item.name}${item.quantity > 1 ? ' ×${item.quantity}' : ''}',
                                                style: const TextStyle(
                                                    color: AppColors.textSecondary,
                                                    fontSize: 14),
                                              ),
                                            ),
                                            Text(
                                              item.total.toCurrency(),
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Bottom CTA Buttons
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
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: shareSummary,
                      icon: const Icon(Icons.share_rounded, size: 20),
                      label: const Text('مشاركة'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: saveAndClose,
                      icon: const Icon(Icons.send_rounded, size: 20),
                      label: const Text('حفظ الفاتورة'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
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
