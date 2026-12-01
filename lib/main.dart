import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'controllers/favorite_controller.dart';
import 'core/app_routes.dart';
import 'core/app_theme.dart';
import 'core/current_user.dart';
import 'data/app_db.dart';
import 'models/favorite_university.dart';
import 'features/auth/login_page.dart';
import 'features/auth/register_page.dart';
import 'features/auth/splash_page.dart';
import 'features/feedback/feedback_page.dart';
import 'features/shell/main_shell.dart';
import 'screens/checklist_screen.dart';
import 'screens/itinerary_screen.dart';
import 'screens/notes_screen.dart';
import 'screens/quiz_screen.dart';
import 'services/notification_service.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Anggota 2: database lokal + format tanggal + notifikasi deadline.
  String? startupError;
  try {
    if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
    await initializeDateFormatting('id_ID');
    await CurrentUser.restore(); // siapa pemilik data lokal (juga saat offline)
    await AppDb.instance.db;
  } catch (e, st) {
    startupError = '$e\n\n$st';
  }
  // Hive (Modul 6): database NoSQL lokal untuk kampus favorit.
  try {
    await Hive.initFlutter();
    Hive.registerAdapter(FavoriteUniversityAdapter());
    await Hive.openBox<FavoriteUniversity>(FavoriteController.boxName);
  } catch (_) {
    // Hive gagal -> favorit tidak tersimpan, aplikasi tetap jalan
  }
  // Cloud (Supabase). Jika belum diisi/gagal, aplikasi tetap jalan offline.
  try {
    if (SupabaseConfig.isSet) {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        anonKey: SupabaseConfig.anonKey,
      );
    }
  } catch (_) {}
  try {
    await NotificationService.instance.init();
    await NotificationService.instance.rescheduleAll();
  } catch (_) {
    // notifikasi tidak boleh menghentikan aplikasi
  }

  // GetX dependency injection: daftarkan controller sekali, ambil dengan Get.find().
  Get.put(FavoriteController(), permanent: true);

  runApp(
    startupError == null
        ? const StudyTripApp()
        : MaterialApp(
            home: Scaffold(
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: SelectableText('Gagal memulai:\n$startupError'),
                ),
              ),
            ),
          ),
  );
}

class StudyTripApp extends StatelessWidget {
  const StudyTripApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StudyTrip',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashPage(),
        '/login': (_) => const LoginPage(),
        '/register': (_) => const RegisterPage(),
        '/home': (_) => const MainShell(),
        '/budget': (_) => const MainShell(initialIndex: 1),
        '/tools': (_) => const MainShell(initialIndex: 2),
        '/exploration': (_) => const MainShell(initialIndex: 3),
        '/profile': (_) => const MainShell(initialIndex: 4),
        '/checklist': (_) => const ChecklistScreen(),
        '/itinerary': (_) => const ItineraryScreen(),
        '/notes': (_) => const NotesScreen(),
        '/quiz': (_) => const QuizScreen(),
        '/feedback': (_) => const FeedbackPage(),
      },
    );
  }
}
