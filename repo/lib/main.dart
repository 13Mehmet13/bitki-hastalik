import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:alarm/alarm.dart';
import 'dart:async';
import 'core/services/alarm_service.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/home/presentation/onboarding_screen.dart';
import 'features/home/presentation/settings_screen.dart';
import 'features/home/presentation/app_shell_screen.dart';
import 'features/home/presentation/auth_screen.dart';
import 'features/care/presentation/alarm_ring_screen.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AlarmService.instance.init();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  StreamSubscription<dynamic>? _ringSub;
  bool _alarmScreenOpen = false;

  @override
  void initState() {
    super.initState();
    _ringSub = Alarm.ringing.listen((ringingSet) {
      final nav = _navKey.currentState;
      if (nav == null) return;
      final ringing = ringingSet.alarms.toList();
      if (ringing.isNotEmpty && !_alarmScreenOpen) {
        _alarmScreenOpen = true;
        nav
            .push(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => AlarmRingScreen(alarm: ringing.first),
          ),
        )
            .whenComplete(() {
          _alarmScreenOpen = false;
        });
      } else if (ringing.isEmpty && _alarmScreenOpen) {
        nav.maybePop();
      }
    });
  }

  @override
  void dispose() {
    _ringSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeControllerProvider);
    const seed = Color(0xFF0E9F6E);
    return MaterialApp(
      navigatorKey: _navKey,
      title: 'Bitki Hastalık Tespiti',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
          surface: const Color(0xFFF3F7F5),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F7F5),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0x1A000000)),
          ),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          scrolledUnderElevation: 0,
          backgroundColor: Color(0xFFF3F7F5),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x1A000000)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0x1A000000)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF0E9F6E), width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0E9F6E),
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          elevation: 0,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0x3317B26A),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color:
                  selected ? const Color(0xFF0B5E44) : const Color(0xFF344054),
            );
          }),
        ),
        snackBarTheme:
            const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        snackBarTheme:
            const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      ),
      themeMode: mode,
      supportedLocales: const [Locale('tr')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: '/auth',
      routes: {
        '/auth': (_) => const AuthScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/app': (_) => const AppShellScreen(),
        '/home': (_) => const HomeScreen(),
        '/settings': (_) => const SettingsScreen(),
      },
    );
  }
}
