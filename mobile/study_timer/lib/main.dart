
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/ambient_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';
import 'providers/timer_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();
await NotificationService.instance.init();
final auth = AuthProvider();
await auth.init();
final themeProvider = ThemeProvider();
await themeProvider.load();
runApp(MultiProvider(
providers: [
ChangeNotifierProvider.value(value: auth),
ChangeNotifierProvider.value(value: themeProvider),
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
return MaterialApp(
title: 'Study Timer',
debugShowCheckedModeBanner: false,
themeMode: theme.mode,
theme: AppTheme.light(),
darkTheme: AppTheme.dark(),
home: auth.isLoggedIn ? const HomeScreen() : const LoginScreen(),
);
}
}

