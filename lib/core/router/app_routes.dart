/// Route path constants for GoRouter.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String bills = '/bills';
  static const String restaurants = '/restaurants';
  static const String profile = '/profile';

  // Restaurant flow
  static const String addRestaurant = '/restaurants/add';
  static const String addRestaurantMenu = '/restaurants/add/menu';
  static const String restaurantDetail = '/restaurants/:id';

  // Bill flow
  static const String createBill = '/bills/create';
  static const String billPricing = '/bills/create/pricing';
  static const String billSummary = '/bills/create/summary';
  static const String billDetail = '/bills/:id';

  // Future features
  static const String ocrScan = '/future/ocr';
  static const String receiptScan = '/future/receipt';
  static const String qrBill = '/future/qr';
  static const String paymentLinks = '/future/payment';
  static const String cloudSync = '/future/sync';
}
