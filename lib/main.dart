import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'providers/budget_provider.dart';
import 'theme/app_theme.dart';
import 'models/models.dart';
import 'screens/main_navigation.dart';
import 'screens/setup_screen.dart';

// Inisialisasi Notifikasi Lokal
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inisialisasi Hive
  await Hive.initFlutter();

  // 2. Register Adapters
  Hive.registerAdapter(TransactionTypeAdapter());
  Hive.registerAdapter(CategoryAdapter());
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(BudgetAdapter());

  // 3. Buka Box dengan penanganan error (PENTING: Menghindari double vs String error)
  try {
    await Hive.openBox<Transaction>('transactions');
    await Hive.openBox<Budget>('budgets');
    await Hive.openBox<Category>('categories');
    await Hive.openBox('report_settings');
  } catch (e) {
    // Jika database lama corrupt atau tidak sinkron, bersihkan data agar bisa jalan lagi
    debugPrint('Database corrupt, melakukan reset: $e');
    await Hive.deleteBoxFromDisk('transactions');
    await Hive.deleteBoxFromDisk('budgets');
    await Hive.deleteBoxFromDisk('categories');
    await Hive.deleteBoxFromDisk('report_settings');
    
    await Hive.openBox<Transaction>('transactions');
    await Hive.openBox<Budget>('budgets');
    await Hive.openBox<Category>('categories');
    await Hive.openBox('report_settings');
  }

  // 4. Inisialisasi Notifikasi
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  await initializeDateFormatting('id_ID', null);
  runApp(const BudgetApp());
}

class BudgetApp extends StatelessWidget {
  const BudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BudgetProvider()..init(),
      child: MaterialApp(
        title: 'BudgetKu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: Consumer<BudgetProvider>(
          builder: (context, provider, _) {
            // Jika nama belum di-set, arahkan ke SetupScreen
            if (provider.userName == 'Pengguna') {
              return const SetupScreen();
            }
            // Hapus 'const' di sini untuk menghindari error "Not a constant expression"
            return MainNavigation();
          },
        ),
      ),
    );
  }
}
