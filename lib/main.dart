import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:smart_construction_worker_management_system/features/worker/logic/worker_provider.dart';
import 'package:smart_construction_worker_management_system/features/site/logic/site_provider.dart';
import 'package:smart_construction_worker_management_system/features/attendance/logic/attendance_provider.dart';
import 'package:smart_construction_worker_management_system/features/salary/logic/advance_provider.dart';
import 'package:smart_construction_worker_management_system/core/theme/app_theme.dart';
import 'package:smart_construction_worker_management_system/features/dashboard/ui/splash_screen.dart';
import 'package:smart_construction_worker_management_system/core/logic/locale_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smart_construction_worker_management_system/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SmartConstructApp());
}

class SmartConstructApp extends StatelessWidget {
  const SmartConstructApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WorkerProvider()),
        ChangeNotifierProvider(create: (_) => SiteProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => AdvanceProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            title: 'SmartConstruct',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            locale: provider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('hi'),
              Locale('gu'),
            ],
            home: const SplashScreen(),
            builder: (context, child) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: child!,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
