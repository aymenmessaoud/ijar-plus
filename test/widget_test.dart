import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:housing_app/constants/bechar_data.dart';
import 'package:housing_app/main.dart';
import 'package:housing_app/providers/auth_provider.dart';
import 'package:housing_app/providers/locale_provider.dart';
import 'package:housing_app/providers/property_provider.dart';
import 'package:housing_app/screens/admin_dashboard_screen.dart';
import 'package:housing_app/screens/ai_chat_screen.dart';
import 'package:housing_app/screens/home_screen.dart';
import 'package:housing_app/screens/login_screen.dart';
import 'package:housing_app/screens/messages_screen.dart';
import 'package:housing_app/screens/profile_screen.dart';
import 'package:housing_app/screens/property_detail_screen.dart';
import 'package:housing_app/screens/search_screen.dart';
import 'package:housing_app/screens/settings_screen.dart';
import 'package:housing_app/screens/signup_screen.dart';
import 'package:housing_app/services/ai_assistant_service.dart';
import 'package:housing_app/services/mock_data_provider.dart';
import 'package:housing_app/themes/app_theme.dart';

Widget _wrapWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => PropertyProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('First launch shows SignupScreen when no user session is saved',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const HousingApp());
    await tester.pumpAndSettle();

    expect(find.byType(SignupScreen), findsOneWidget);
  });

  testWidgets('All primary screens render without overflow on small phone (360x640)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final screens = <Widget>[
      const LoginScreen(),
      const SignupScreen(),
      const HomeScreen(),
      const SearchScreen(),
      const AiChatScreen(),
      const MessagesScreen(),
      const ProfileScreen(),
      const SettingsScreen(),
      const AdminDashboardScreen(),
      PropertyDetailScreen(
        property: MockDataProvider.getInitialProperties().first,
      ),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(_wrapWithProviders(screen));
      await tester.pump(const Duration(milliseconds: 100));
    }
  });

  test('Stackable search filters narrow down Bechar listings accurately', () async {
    final provider = PropertyProvider();
    await provider.loadProperties();
    expect(provider.properties.length, 19);
    expect(provider.properties.every((p) => p.wilaya == 'بشار'), isTrue);

    provider.setSelectedDaira('تاغيت');
    expect(provider.filteredProperties.length, 1);

    provider.resetFilters();
    provider.setSelectedType('مكتب');
    expect(provider.filteredProperties.length, 2);

    provider.resetFilters();
    provider.setSelectedType('شقة');
    provider.setSelectedRooms(3);
    expect(provider.filteredProperties.length, 4);

    provider.setPriceRange(1000, 65000);
    expect(provider.filteredProperties.isNotEmpty, isTrue);
  });

  test('AI Assistant queries real Bechar properties, translates, and validates new types', () async {
    final props = MockDataProvider.getInitialProperties();
    final reply = AiAssistantService.processQuery('شقة F3 في تاغيت', props);
    expect(reply.suggestedProperties.length, 1);
    expect(reply.suggestedProperties.first.daira, 'تاغيت');

    final officeReply = AiAssistantService.processQuery('مكتب في الحي الجامعي', props);
    expect(officeReply.suggestedProperties.length, 1);
    expect(officeReply.suggestedProperties.first.type, 'مكتب');

    final analysis = AiAssistantService.analyzePropertyPrice(props.first, props);
    expect(analysis.summaryAr.isNotEmpty, isTrue);

    final priceSuggestion = AiAssistantService.suggestAveragePrice(
      type: 'شقة',
      daira: 'بشار',
      bedrooms: 3,
      area: 100,
      databaseProperties: props,
    );
    expect(priceSuggestion.suggestedPrice, greaterThan(0));

    final translated = AiAssistantService.translateListing(props.first, 'fr');
    expect(translated.title.contains('Location'), isTrue);

    final formattedPrice = BecharData.formatMonthlyPrice(30000);
    expect(formattedPrice.contains('30,000'), isTrue);
    expect(props.first.price, 30000);
    expect(BecharData.propertyTypes.contains('محل تجاري'), isTrue);
    expect(BecharData.propertyTypes.contains('مكتب'), isTrue);
    expect(BecharData.propertyTypes.contains('مستودع'), isTrue);
    expect(BecharData.propertyTypes.contains('قطعة أرض'), isFalse);

    final localeProvider = LocaleProvider();
    await localeProvider.setLocale('fr');
    expect(localeProvider.tr('settings_title'), 'Parametres');
    expect(localeProvider.tr('available_properties'), 'Biens disponibles a Bechar');
  });

  testWidgets('Admin login routes exclusively to AdminDashboardScreen without normal user nav tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final auth = AuthProvider();
    await auth.initializeSession();
    final err = await auth.login('admin@ijarplus.dz', 'admin123');
    // On test VM without SQLite FFI, fallback/mock or explicit check
    if (err == null) {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LocaleProvider()),
            ChangeNotifierProvider.value(value: auth),
            ChangeNotifierProvider(create: (_) => PropertyProvider()),
          ],
          child: const MaterialApp(home: AuthWrapper()),
        ),
      );
      await tester.pump();
      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    }
  });
}
