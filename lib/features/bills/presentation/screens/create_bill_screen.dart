import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/constants/app_constants.dart';
import 'package:tal3etna/core/extensions/context_extensions.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/theme/app_colors.dart';
import 'package:tal3etna/features/bills/presentation/providers/bill_creation_notifier.dart';

class CreateBillScreen extends ConsumerStatefulWidget {
  const CreateBillScreen({super.key});

  @override
  ConsumerState<CreateBillScreen> createState() => _CreateBillScreenState();
}

class _CreateBillScreenState extends ConsumerState<CreateBillScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    // Show title dialog on first open if no title set.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final draft = ref.read(billCreationProvider);
      if (draft.title.isEmpty && draft.people.isEmpty) {
        _showTitleDialog();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // ─── Title Dialog ───

  void _showTitleDialog() {
    final controller =
        TextEditingController(text: ref.read(billCreationProvider).title);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('اسم الفاتورة'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'مثال: عشاء الجمعة',
            prefixIcon: Icon(Icons.receipt_long_rounded),
          ),
          onSubmitted: (val) {
            ref
                .read(billCreationProvider.notifier)
                .setTitle(val.trim().isNotEmpty ? val.trim() : 'فاتورة جديدة');
            Navigator.of(ctx).pop();
          },
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              final val = controller.text.trim();
              ref.read(billCreationProvider.notifier).setTitle(
                  val.isNotEmpty ? val : 'فاتورة جديدة');
              Navigator.of(ctx).pop();
            },
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
  }

  // ─── Add Person Bottom Sheet ───

  void _showAddPersonSheet() {
    final controller = TextEditingController();
    final recentPeopleAsync = ref.read(recentPeopleProvider);
    final draft = ref.read(billCreationProvider);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppConstants.cardRadius)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'إضافة شخص',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Recent people
              recentPeopleAsync.maybeWhen(
                data: (recentPeople) {
                  final filtered = recentPeople
                      .where((rp) => !draft.people
                          .any((p) => p.name.toLowerCase() == rp.name.toLowerCase()))
                      .take(5)
                      .toList();
                  if (filtered.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'أصدقاء سابقون:',
                        style: Theme.of(ctx).textTheme.labelMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: filtered.map((person) {
                          return ActionChip(
                            label: Text(person.name),
                            avatar: const Icon(Icons.person_outline_rounded,
                                size: 16),
                            onPressed: () {
                              ref
                                  .read(billCreationProvider.notifier)
                                  .addPersonFromRecent(person);
                              ref.invalidate(recentPeopleProvider);
                              Navigator.of(ctx).pop();
                            },
                            backgroundColor: AppColors.cardElevated,
                            side: const BorderSide(color: AppColors.divider),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                    ],
                  );
                },
                orElse: () => const SizedBox.shrink(),
              ),

              // Name input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'اسم الشخص',
                        hintText: 'مثال: أحمد',
                        prefixIcon: Icon(Icons.person_add_alt_1_rounded),
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          ref
                              .read(billCreationProvider.notifier)
                              .addPerson(value);
                          Navigator.of(ctx).pop();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.seed,
                      borderRadius:
                          BorderRadius.circular(AppConstants.buttonRadius),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add_rounded, color: Colors.white),
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          ref
                              .read(billCreationProvider.notifier)
                              .addPerson(controller.text);
                          Navigator.of(ctx).pop();
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  // ─── Navigation ───

  void _onContinueToPricing() {
    final draft = ref.read(billCreationProvider);

    if (draft.people.length < 2) {
      context.showAppSnackBar(
          'أضف شخصين على الأقل لتقسيم الفاتورة', isError: true);
      return;
    }

    final hasAnyItems =
        draft.personOrders.values.any((items) => items.isNotEmpty);
    if (!hasAnyItems) {
      context.showAppSnackBar('أضف صنف واحد على الأقل', isError: true);
      return;
    }

    // Pre-fill prices from restaurant menu (if any).
    ref.read(billCreationProvider.notifier).prefillPricesFromMenu();

    context.push(AppRoutes.billPricing);
  }

  // ─── Build ───

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(billCreationProvider);
    final notifier = ref.read(billCreationProvider.notifier);
    final selectedPerson = draft.selectedPerson;

    // Suggestions for selected person (exclude items they already have).
    final suggestions = notifier.getSuggestions(_searchController.text);
    final filteredSuggestions = selectedPerson == null
        ? suggestions
        : suggestions.where((s) {
            return !draft.selectedPersonItems
                .any((pi) => pi.name.toLowerCase() == s.toLowerCase());
          }).toList();

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
        setState(() => _showSuggestions = false);
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
            onPressed: () => context.pop(),
          ),
          title: Column(
            children: [
              GestureDetector(
                onTap: _showTitleDialog,
                child: Text(
                  draft.title.isNotEmpty ? draft.title : 'فاتورة جديدة',
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'الخطوة ١ من ٣ · أضيفي الطلبات',
                style: context.textTheme.bodySmall?.copyWith(
                  color: AppColors.seed,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                notifier.clearAll();
                setState(() {});
              },
              child: const Text(
                'مسح الكل',
                style: TextStyle(
                    color: AppColors.seed, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              // ─── People Section ───
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'مين معانا؟',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showAddPersonSheet,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('إضافة شخص'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.seed,
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Person Chips
              if (draft.people.isEmpty)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(
                    'اضغط "إضافة شخص" للبدء',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else
                Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: draft.people.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final person = draft.people[index];
                      final isSelected = person.id == draft.selectedPersonId;
                      final initial =
                          person.name.characters.first.toUpperCase();

                      return GestureDetector(
                        onTap: () => notifier.selectPerson(person.id),
                        onLongPress: () {
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('حذف ${person.name}؟'),
                              content: const Text(
                                  'سيتم حذف الشخص وجميع طلباته من الفاتورة'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(ctx).pop(),
                                  child: const Text('إلغاء'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    notifier.removePerson(person.id);
                                    Navigator.of(ctx).pop();
                                  },
                                  style: TextButton.styleFrom(
                                      foregroundColor: AppColors.error),
                                  child: const Text('حذف'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.seed
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.seed
                                  : AppColors.divider,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color:
                                          AppColors.seed.withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    )
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: isSelected
                                    ? Colors.white.withValues(alpha: 0.25)
                                    : AppColors.avatarColor(index)
                                        .withValues(alpha: 0.15),
                                child: Text(
                                  initial,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.avatarColor(index),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                person.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 16),

              // ─── Selected Person's Order Section ───
              if (selectedPerson != null) ...[
                // Search & Add Item
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppConstants.cardRadius),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                color: AppColors.seed,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.add_rounded,
                                    color: Colors.white, size: 22),
                                padding: EdgeInsets.zero,
                                onPressed: () {
                                  final name =
                                      _searchController.text.trim();
                                  if (name.isNotEmpty) {
                                    notifier.addItemToPerson(
                                        selectedPerson.id, name);
                                    _searchController.clear();
                                    setState(
                                        () => _showSuggestions = false);
                                    _searchFocusNode.unfocus();
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                onChanged: (_) => setState(() {
                                  _showSuggestions =
                                      _searchController.text.isNotEmpty;
                                }),
                                onTap: () =>
                                    setState(() => _showSuggestions = true),
                                onSubmitted: (value) {
                                  if (value.trim().isNotEmpty) {
                                    notifier.addItemToPerson(
                                        selectedPerson.id, value.trim());
                                    _searchController.clear();
                                    setState(
                                        () => _showSuggestions = false);
                                  }
                                },
                                textDirection: TextDirection.rtl,
                                decoration: InputDecoration(
                                  hintText:
                                      'أضيفي طلب ${selectedPerson.name}',
                                  prefixIcon: const Icon(
                                      Icons.search_rounded,
                                      size: 20),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 12),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Suggestions
                        if (_showSuggestions &&
                            filteredSuggestions.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          const Divider(height: 1),
                          ConstrainedBox(
                            constraints:
                                const BoxConstraints(maxHeight: 140),
                            child: ListView.builder(
                              shrinkWrap: true,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                              itemCount: filteredSuggestions.length,
                              itemBuilder: (context, index) {
                                final suggestion =
                                    filteredSuggestions[index];
                                return ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: const Icon(
                                      Icons.fastfood_rounded,
                                      size: 18,
                                      color: AppColors.accent),
                                  title: Text(
                                    suggestion,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                  onTap: () {
                                    notifier.addItemToPerson(
                                        selectedPerson.id, suggestion);
                                    _searchController.clear();
                                    setState(
                                        () => _showSuggestions = false);
                                    _searchFocusNode.unfocus();
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // OCR Banner
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.cardElevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.document_scanner_rounded,
                            color: AppColors.seed, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'صوّري المنيو وسنجهّز العناصر والأسعار',
                            style: context.textTheme.bodySmall?.copyWith(
                              color: AppColors.seed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_back_ios_new_rounded,
                            size: 14, color: AppColors.seed),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Order Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'طلب ${selectedPerson.name}',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${draft.selectedPersonItems.length} عناصر',
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Items List
                Expanded(
                  child: draft.selectedPersonItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.restaurant_menu_rounded,
                                  size: 48,
                                  color: AppColors.textSecondary
                                      .withValues(alpha: 0.3)),
                              const SizedBox(height: 12),
                              Text(
                                'لم يتم إضافة أصناف بعد',
                                style:
                                    context.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 4),
                          itemCount: draft.selectedPersonItems.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final item = draft.selectedPersonItems[index];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.divider),
                              ),
                              child: Row(
                                children: [
                                  // Quantity controls
                                  Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _QtyButton(
                                          icon: Icons.remove_rounded,
                                          enabled: item.quantity > 1,
                                          onTap: () =>
                                              notifier
                                                  .decrementItemQuantity(
                                                      selectedPerson.id,
                                                      item.id),
                                        ),
                                        Container(
                                          width: 32,
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${item.quantity}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        _QtyButton(
                                          icon: Icons.add_rounded,
                                          enabled: true,
                                          onTap: () =>
                                              notifier
                                                  .incrementItemQuantity(
                                                      selectedPerson.id,
                                                      item.id),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 16),

                                  // Item name
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      textDirection: TextDirection.rtl,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),

                                  // Delete
                                  IconButton(
                                    icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        size: 22),
                                    color: AppColors.textSecondary,
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () {
                                      notifier.removeItemFromPerson(
                                          selectedPerson.id, item.id);
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ] else if (draft.people.isEmpty) ...[
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.group_add_rounded,
                            size: 64,
                            color: AppColors.textSecondary
                                .withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        Text(
                          'ابدأ بإضافة الأشخاص',
                          style: context.textTheme.titleMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _showAddPersonSheet,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('إضافة شخص'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // ─── Bottom Bar ───
              if (draft.people.isNotEmpty)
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
                    onPressed: _onContinueToPricing,
                    child: const Text('متابعة التسعير ←'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small +/- quantity button widget.
class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.seed : AppColors.divider,
        ),
      ),
    );
  }
}
