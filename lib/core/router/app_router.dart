import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tal3etna/core/router/app_routes.dart';
import 'package:tal3etna/core/widgets/main_shell.dart';
import 'package:tal3etna/features/bills/presentation/screens/bills_screen.dart';
import 'package:tal3etna/features/bills/presentation/screens/create_bill_screen.dart';
import 'package:tal3etna/features/bills/presentation/screens/bill_pricing_screen.dart';
import 'package:tal3etna/features/bills/presentation/screens/bill_summary_screen.dart';
import 'package:tal3etna/features/bills/presentation/screens/bill_detail_screen.dart';
import 'package:tal3etna/features/home/presentation/screens/home_screen.dart';
import 'package:tal3etna/features/profile/presentation/screens/profile_screen.dart';
import 'package:tal3etna/features/restaurants/presentation/screens/add_restaurant_menu_screen.dart';
import 'package:tal3etna/features/restaurants/presentation/screens/add_restaurant_screen.dart';
import 'package:tal3etna/features/restaurants/presentation/screens/restaurant_detail_screen.dart';
import 'package:tal3etna/features/restaurants/presentation/screens/restaurants_screen.dart';
import 'package:tal3etna/future_features/cloud_sync_placeholder.dart';
import 'package:tal3etna/future_features/ocr_scan_placeholder.dart';
import 'package:tal3etna/future_features/payment_links_placeholder.dart';
import 'package:tal3etna/future_features/qr_bill_placeholder.dart';
import 'package:tal3etna/future_features/receipt_scan_placeholder.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.home,
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.home,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.bills,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: BillsScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.profile,
          pageBuilder: (context, state) => const NoTransitionPage(
            child: ProfileScreen(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.restaurants,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const RestaurantsScreen(),
    ),
    GoRoute(
      path: AppRoutes.addRestaurant,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddRestaurantScreen(),
    ),
    GoRoute(
      path: AppRoutes.addRestaurantMenu,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const AddRestaurantMenuScreen(),
    ),
    GoRoute(
      path: AppRoutes.restaurantDetail,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return RestaurantDetailScreen(restaurantId: id);
      },
    ),
    GoRoute(
      path: AppRoutes.createBill,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CreateBillScreen(),
    ),
    GoRoute(
      path: AppRoutes.billPricing,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BillPricingScreen(),
    ),
    GoRoute(
      path: AppRoutes.billSummary,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const BillSummaryScreen(),
    ),
    GoRoute(
      path: AppRoutes.billDetail,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return BillDetailScreen(billId: id);
      },
    ),
    GoRoute(
      path: AppRoutes.ocrScan,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const OcrScanPlaceholder(),
    ),
    GoRoute(
      path: AppRoutes.receiptScan,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const ReceiptScanPlaceholder(),
    ),
    GoRoute(
      path: AppRoutes.qrBill,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const QrBillPlaceholder(),
    ),
    GoRoute(
      path: AppRoutes.paymentLinks,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const PaymentLinksPlaceholder(),
    ),
    GoRoute(
      path: AppRoutes.cloudSync,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const CloudSyncPlaceholder(),
    ),
  ],
);
