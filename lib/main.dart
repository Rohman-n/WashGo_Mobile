import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/auth_provider.dart';
import 'providers/worker_dashboard_provider.dart';
import 'providers/worker_history_provider.dart';
import 'providers/worker_profile_provider.dart';
import 'providers/order_history_provider.dart';
import 'providers/payment_provider.dart';
import 'providers/order_tracking_provider.dart';
import 'providers/order_provider.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_page.dart';
import 'screens/auth/register_page.dart';
import 'screens/pelanggan/pelanggan_home_screen.dart';
import 'screens/pelanggan/order_list_page.dart';
import 'screens/pelanggan/order_history_page.dart';
import 'screens/pelanggan/pelanggan_profile_page.dart';
import 'screens/pelanggan/order_tracking_page.dart';
import 'screens/pelanggan/schedule_page.dart';
import 'screens/pelanggan/order_summary_page.dart';
import 'screens/pelanggan/location_picker_page.dart';
import 'screens/pelanggan/package_list_page.dart';
import 'screens/pelanggan/package_detail_page.dart';
import 'screens/karyawan/karyawan_main_screen.dart';
import 'utils/app_constants.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  
  // Initialize Firebase (optional - skip if not configured)
  try {
    // Firebase disabled for now - uncomment when google-services.json is configured
    // await Firebase.initializeApp(
    //   options: DefaultFirebaseOptions.currentPlatform,
    // );
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
  }
  
  // Initialize Dio with interceptor
  AuthService.initializeDio();
  
  runApp(const WashGoApp());
}

class WashGoApp extends StatelessWidget {
  const WashGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => WorkerDashboardProvider()),
        ChangeNotifierProvider(create: (_) => WorkerHistoryProvider()),
        ChangeNotifierProvider(create: (_) => WorkerProfileProvider()),
        ChangeNotifierProvider(create: (_) => OrderHistoryProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => OrderTrackingProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
      ],
      child: MaterialApp(
        title: 'WashGo',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppConstants.primaryColor,
            primary: AppConstants.primaryColor,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(),
          useMaterial3: true,
        ),
        initialRoute: '/login',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/home': (context) {
            final args = ModalRoute.of(context)?.settings.arguments as Map?;
            return const PelangganHomeScreen();
          },
          '/pelanggan-home': (context) => const PelangganHomeScreen(),
          '/order-list': (context) => const OrderListPage(),
          '/pelanggan-profile': (context) => const PelangganProfilePage(),
          '/payment': (context) {
            final args = ModalRoute.of(context)?.settings.arguments as Map?;
            final orderId = args?['order_id'] as int? ?? 0;
            final order = args?['order'];
            if (order != null) {
              return const PelangganHomeScreen();
            }
            return const PelangganHomeScreen();
          },
          '/order-history': (context) => const OrderHistoryPage(),
          '/order-tracking': (context) {
            final args = ModalRoute.of(context)?.settings.arguments as Map?;
            final orderId = args?['order_id'] as int? ?? 0;
            final useFirebase = args?['use_firebase'] as bool? ?? true;
            return OrderTrackingPage(
              orderId: orderId,
              useFirebase: useFirebase,
            );
          },
          '/package-list': (context) => const PackageListPage(),
          '/package-detail': (context) {
            final args = ModalRoute.of(context)?.settings.arguments as int?;
            final packageId = args ?? 0;
            return PackageDetailPage(packageId: packageId);
          },
          '/location-picker': (context) => const LocationPickerPage(),
          '/schedule': (context) => const SchedulePage(),
          '/order-summary': (context) => const OrderSummaryPage(),
          '/worker-dashboard': (context) => const KaryawanMainScreen(),
        },
      ),
    );
  }
}