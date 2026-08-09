import 'package:flutter/material.dart';

/// Centralized Arabic strings for the app.
class AppStrings {
  AppStrings._();

  // Navigation
  static const String navHome = 'الرئيسية';
  static const String navBills = 'الفواتير';
  static const String navRestaurants = 'المطاعم';
  static const String navProfile = 'حسابي';

  // Home
  static const String greetingMorning = 'صباح الخير';
  static const String greetingAfternoon = 'مساء الخير';
  static const String greetingEvening = 'مساء النور';
  static const String greetingDefault = 'أهلاً';
  static const String homeSubtitle = 'قسّم الفاتورة بسرعة مع أصدقائك';
  static const String createNewBill = 'فاتورة جديدة';
  static const String createNewBillSubtitle = 'ابدأ تقسيم فاتورة جديدة';
  static const String addRestaurant = 'إضافة مطعم';
  static const String addRestaurantSubtitle = 'احفظ قائمة مطعمك المفضل';
  static const String savedRestaurants = 'مطاعمك المحفوظة';
  static const String viewAll = 'عرض الكل';
  static const String noRestaurants = 'لا توجد مطاعم محفوظة بعد';
  static const String noRestaurantsHint = 'أضف مطعمك المفضل لتسريع تقسيم الفواتير';
  static const String menuItems = 'عناصر';
  static const String lastUpdated = 'آخر تحديث';

  // Restaurant flow
  static const String restaurantName = 'اسم المطعم';
  static const String restaurantNameHint = 'مثال: مطعم البيك';
  static const String next = 'التالي';
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String addMenuItem = 'إضافة عنصر';
  static const String menuItemName = 'اسم العنصر';
  static const String menuItemNameHint = 'مثال: وجبة دجاج';
  static const String price = 'السعر';
  static const String priceHint = '0.00';
  static const String currency = 'ر.س';
  static const String menuItemsTitle = 'عناصر القائمة';
  static const String menuItemsSubtitle = 'أضف الأصناف اللي تطلبها دايم';
  static const String noMenuItems = 'لم تضف عناصر بعد';
  static const String noMenuItemsHint = 'اضغط + لإضافة أول عنصر';
  static const String restaurantSaved = 'تم حفظ المطعم بنجاح';
  static const String editRestaurant = 'تعديل المطعم';
  static const String deleteRestaurant = 'حذف المطعم';
  static const String createBillFromRestaurant = 'إنشاء فاتورة';

  // Bills (placeholders)
  static const String billsTitle = 'فواتيرك';
  static const String noBills = 'لا توجد فواتير بعد';
  static const String noBillsHint = 'أنشئ فاتورة جديدة من الرئيسية';

  // Profile (placeholders)
  static const String profileTitle = 'حسابي';
  static const String settings = 'الإعدادات';
  static const String darkMode = 'الوضع الداكن';
  static const String yourName = 'اسمك';
  static const String yourNameHint = 'أدخل اسمك للتحية';

  // Validation
  static const String fieldRequired = 'هذا الحقل مطلوب';
  static const String invalidPrice = 'أدخل سعراً صحيحاً';

  // Future features
  static const String comingSoon = 'قريباً';
  static const String ocrScan = 'مسح القائمة';
  static const String receiptScan = 'مسح الفاتورة';
  static const String qrBill = 'فاتورة تعاونية';
  static const String paymentLinks = 'روابط الدفع';
  static const String cloudSync = 'مزامنة سحابية';
}

extension AppStringsX on BuildContext {
  AppStrings get strings => AppStrings._();
}
