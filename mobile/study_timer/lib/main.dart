import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'i18n.dart' show AppLang;
import 'providers/ambient_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/timer_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  final auth = AuthProvider();
  await auth.init();
  final theme = ThemeProvider();
  await theme.load();
  final lang = AppLang();
  await lang.load();
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: theme),
      ChangeNotifierProvider.value(value: lang),
      ChangeNotifierProvider(create: (_) => TimerProvider()),
      ChangeNotifierProxyProvider<AuthProvider, AmbientProvider>(
        create: (_) => AmbientProvider(),
        update: (_, auth, ambient) {
          final a = ambient ?? AmbientProvider();
          if (!auth.isLoggedIn) a.stopSilently();
          return a;
        },
      ),
    ],
    child: const StudyApp(),
  ));
}

class StudyApp extends StatelessWidget {
  const StudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final lang = context.watch<AppLang>();
    return MaterialApp(
      key: ValueKey(lang.code),
      title: 'Study Timer',
      debugShowCheckedModeBanner: false,
      locale: lang.locale,
      supportedLocales: const [Locale('fr'), Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: theme.mode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
