import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/extensions/date_extensions.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/features/bills/data/models/bill_item_model.dart';
import 'package:tal3etna/features/bills/data/models/bill_model.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_providers.dart';
import 'package:tal3etna/shared/providers/repository_providers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart' as path_provider;

class BillDetailScreen extends ConsumerWidget {
  const BillDetailScreen({
    super.key,
    required this.billId,
  });

  final String billId;

  Map<String, (List<(BillItemModel, double)>, double)> _calculateShares(BillModel bill) {
    final shares = <String, (List<(BillItemModel, double)>, double)>{};

    for (final person in bill.people) {
      shares[person.id] = ([], 0.0);
    }

    if (bill.total == 0) return shares;

    for (final item in bill.items) {
      final itemTotal = item.total;

      if (item.isShared || item.orderedBy.isEmpty) {
        final peopleCount = bill.people.length;
        if (peopleCount == 0) continue;
        final portion = itemTotal / peopleCount;

        for (final person in bill.people) {
          final current = shares[person.id]!;
          shares[person.id] = (
            [...current.$1, (item, portion)],
            current.$2 + portion,
          );
        }
      } else {
        final peopleCount = item.orderedBy.length;
        final portion = itemTotal / peopleCount;

        for (final pId in item.orderedBy) {
          if (!shares.containsKey(pId)) continue;
          final current = shares[pId]!;
          shares[pId] = (
            [...current.$1, (item, portion)],
            current.$2 + portion,
          );
        }
      }
    }

    return shares;
  }

  String _generateShareText(BillModel bill, Map<String, (List<(BillItemModel, double)>, double)> shares) {
    final buffer = StringBuffer();
    buffer.writeln(' طلعتنا: ${bill.title} 🧾');
    buffer.writeln('التاريخ: ${bill.createdAt.toDisplayDate()}');
    buffer.writeln('الإجمالي: ${bill.total.toCurrency()}');
    buffer.writeln('----------------------------------');

    for (final person in bill.people) {
      final personShare = shares[person.id];
      if (personShare == null) continue;

      buffer.writeln('👤 ${person.name}: ${personShare.$2.toCurrency()}');
      for (final (item, portion) in personShare.$1) {
        if (item.isShared) {
          buffer.writeln('  • [مشترك] ${item.name}: ${portion.toCurrency()}');
        } else {
          final count = item.orderedBy.length;
          final portionText = count > 1 ? ' (تقسيم $count)' : '';
          buffer.writeln('  • ${item.name}$portionText: ${portion.toCurrency()}');
        }
      }
      buffer.writeln('----------------------------------');
    }

    buffer.writeln('قسمت بواسطة تطبيق طلعتنا 🚀');
    return buffer.toString();
  }

  Future<void> _deleteBill(BuildContext context, WidgetRef ref, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الفاتورة'),
        content: Text('هل أنت متأكد من حذف فاتورة "$title"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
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
        await ref.read(billRepositoryProvider).delete(billId);
        if (context.mounted) {
          context.showAppSnackBar('تم حذف الفاتورة');
          context.pop();
        }
      } catch (e) {
        if (context.mounted) {
          context.showAppSnackBar('فشل حذف الفاتورة: $e', isError: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billAsync = ref.watch(billByIdProvider(billId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل الفاتورة'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => context.pop(),
        ),
        actions: billAsync.maybeWhen(
          data: (bill) => bill == null
              ? null
              : [
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                    onPressed: () => _deleteBill(context, ref, bill.title),
                  ),
                ],
          orElse: () => null,
        ),
      ),
      body: SafeArea(
        child: billAsync.when(
          data: (bill) {
            if (bill == null) {
              return const Center(
                child: Text('الفاتورة غير موجودة'),
              );
            }

            final shares = _calculateShares(bill);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Card
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bill.title,
                                    style: context.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'تاريخ طلعتنا: ${bill.createdAt.toDisplayDate()} • ${bill.people.length} أشخاص',
                                    style: context.textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (bill.groupImagePath.isNotEmpty) ...[
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => Dialog(
                                      backgroundColor: Colors.transparent,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(16),
                                            child: Image.file(
                                              File(bill.groupImagePath),
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: CircleAvatar(
                                              backgroundColor: Colors.black.withValues(alpha: 0.5),
                                              child: IconButton(
                                                icon: const Icon(Icons.close, color: Colors.white),
                                                onPressed: () => Navigator.of(ctx).pop(),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    File(bill.groupImagePath),
                                    width: 60,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ] else ...[
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () async {
                                  try {
                                    final picker = ImagePicker();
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

                                        // Update the bill in repository
                                        final updatedBill = BillModel(
                                          id: bill.id,
                                          title: bill.title,
                                          createdAt: bill.createdAt,
                                          people: bill.people,
                                          items: bill.items,
                                          restaurantId: bill.restaurantId,
                                          groupImagePath: targetFile.path,
                                        );

                                        await ref.read(billRepositoryProvider).save(updatedBill);
                                        ref.invalidate(billByIdProvider(bill.id));
                                        
                                        if (context.mounted) {
                                          context.showAppSnackBar('تمت إضافة الصورة بنجاح');
                                        }
                                      }
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      context.showAppSnackBar('فشل إضافة الصورة: $e', isError: true);
                                    }
                                  }
                                },
                                child: Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: AppColors.seed.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.seed.withValues(alpha: 0.3),
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add_a_photo_rounded,
                                    color: AppColors.seed,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'المبلغ الإجمالي:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              bill.total.toCurrency(),
                              style: context.textTheme.headlineMedium?.copyWith(
                                color: AppColors.accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // List of participants and their shares
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: bill.people.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final person = bill.people[index];
                      final personShare = shares[person.id];

                      if (personShare == null) return const SizedBox.shrink();

                      return Card(
                        color: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.cardRadius - 4),
                          side: const BorderSide(color: AppColors.divider),
                        ),
                        child: Theme(
                          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.seed.withValues(alpha: 0.15),
                              child: Text(
                                person.name.characters.first.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.seed,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              person.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            trailing: Text(
                              personShare.$2.toCurrency(),
                              style: const TextStyle(
                                color: AppColors.accent,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            children: personShare.$1.isEmpty
                                ? [
                                    const Text(
                                      'لم يتم تحديد أصناف مخصصة',
                                      style: TextStyle(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                                    )
                                  ]
                                : personShare.$1.map((itemShare) {
                                    final item = itemShare.$1;
                                    final portion = itemShare.$2;
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.name + (item.isShared ? ' (مشترك)' : ''),
                                              style: const TextStyle(color: AppColors.textSecondary),
                                            ),
                                          ),
                                          Text(
                                            portion.toCurrency(),
                                            style: const TextStyle(fontWeight: FontWeight.w600),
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
                ),

                // Share Button
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final text = _generateShareText(bill, shares);
                      await Share.share(text);
                    },
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('مشاركة التلخيص'),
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
          error: (err, _) => Center(
            child: Text('حدث خطأ: $err'),
          ),
        ),
      ),
    );
  }
}
