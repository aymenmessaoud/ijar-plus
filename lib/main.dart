import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'themes/app_colors.dart';
import 'themes/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/property_provider.dart';
import 'providers/locale_provider.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/ai_chat_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'services/navigation_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HousingApp());
}

/// Root widget configuring MultiProvider state, localization (AR/FR/EN),
/// and theme for the IJAR+ Wilaya Bechar real estate platform.
class HousingApp extends StatelessWidget {
  const HousingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..initializeSession()),
        ChangeNotifierProvider(create: (_) => PropertyProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, _) {
          return MaterialApp(
            title: 'IJAR+ | إيجار بلس',
            navigatorKey: NavigationService.navigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            locale: localeProvider.locale,
            supportedLocales: const [
              Locale('ar'),
              Locale('fr'),
              Locale('en'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

/// Routes the user based on persisted authentication state:
/// - While loading session: displays a clean splash indicator.
/// - Authenticated: routes to MainNavigationScreen.
/// - First launch (never logged in): routes to SignupScreen.
/// - Logged out previously: routes to LoginScreen.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/images/logo.png', height: 84, fit: BoxFit.contain),
              const SizedBox(height: 24),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (auth.isAuthenticated) {
      if (auth.currentUser?.isAdmin ?? false) {
        return const AdminDashboardScreen();
      }
      return const MainNavigationScreen();
    }

    return auth.shouldShowSignupFirst
        ? const SignupScreen()
        : const LoginScreen();
  }
}

/// Primary bottom-navigation shell adapting tabs to the authenticated user's role.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final locale = context.watch<LocaleProvider>();

    if (auth.currentUser?.isAdmin ?? false) {
      return const AdminDashboardScreen();
    }

    final screens = <Widget>[
      const HomeScreen(),
      const SearchScreen(),
      const AiChatScreen(),
      const MessagesScreen(),
      const ProfileScreen(),
    ];

    final destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.roofing_outlined, color: AppColors.navyLight),
        selectedIcon: const Icon(Icons.roofing_rounded, color: AppColors.navy, size: 26),
        label: locale.tr('nav_home'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.travel_explore_outlined, color: AppColors.navyLight),
        selectedIcon: const Icon(Icons.travel_explore_rounded, color: AppColors.navy, size: 26),
        label: locale.tr('nav_search'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.auto_awesome_outlined, color: AppColors.navyLight),
        selectedIcon: const Icon(Icons.auto_awesome_rounded, color: AppColors.navy, size: 26),
        label: locale.tr('nav_ai'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.forum_outlined, color: AppColors.navyLight),
        selectedIcon: const Icon(Icons.forum_rounded, color: AppColors.navy, size: 26),
        label: locale.tr('nav_messages'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.account_circle_outlined, color: AppColors.navyLight),
        selectedIcon: const Icon(Icons.account_circle_rounded, color: AppColors.navy, size: 26),
        label: locale.tr('nav_profile'),
      ),
    ];

    final safeIndex = _currentIndex >= screens.length ? 0 : _currentIndex;

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
          border: const Border(
            top: BorderSide(color: AppColors.borderLight, width: 1),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            indicatorColor: AppColors.softGold.withValues(alpha: 0.22),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                );
              }
              return const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: safeIndex,
            onDestinationSelected: (index) => setState(() => _currentIndex = index),
            backgroundColor: AppColors.white,
            elevation: 0,
            destinations: destinations,
          ),
        ),
      ),
    );
  }
}
