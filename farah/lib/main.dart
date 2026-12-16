import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';

// 🟩 إعدادات Firebase للويب
const FirebaseOptions webFirebaseOptions = FirebaseOptions(
  apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
  authDomain: "farah-app-caa99.firebaseapp.com",
  projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
  storageBucket: "farah-app-caa99.firebasestorage.app",
  messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
  appId: String.fromEnvironment('FIREBASE_APP_ID'),
  measurementId: String.fromEnvironment('FIREBASE_MEASUREMENT_ID'),
);

// 🟩 إعدادات Supabase
const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> realMain() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ إجبار التطبيق على استخدام IPv4
  HttpOverrides.global = _MyHttpOverrides();

  // ✅ Firebase (مع حماية من الفشل)
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(options: webFirebaseOptions);
    } else {
      await Firebase.initializeApp();
    }
  } catch (e, st) {
    debugPrint('Firebase init error: $e\n$st');
  }

  // ✅ Supabase (لا نوقف التطبيق إن فشل)
  try {
    if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
      await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
    } else {
      debugPrint('⚠️ Supabase URL/KEY فارغة — تأكد من GitHub Secrets');
    }
  } catch (e, st) {
    debugPrint('Supabase init error: $e\n$st');
  }

  runApp(
    const ProviderScope(
      child: FarahApp(),
    ),
  );
}

void main() {
  runZonedGuarded(() async {
    await realMain();
  }, (error, stack) {
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: SelectableText(
                'خطأ في بدء التطبيق:\n\n$error\n\n$stack',
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
          ),
        ),
      ),
    ));
  });
}

// ✅ كلاس إجبار الاتصال عبر IPv4
class _MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) => true;
  }
}

class FarahApp extends ConsumerWidget {
  const FarahApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const Color primaryColor = Color(0xFFD81B60);

    return MaterialApp(
      title: 'فرح',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'LY'),
      supportedLocales: const [Locale('ar', 'LY'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      home: const OnboardingScreen(),
    );
  }
}
