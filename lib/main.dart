import 'features/equipment/equipment_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/services/openai_service.dart';
import 'core/services/weather_service.dart';
import 'core/services/government_schemes_service.dart';
import 'core/services/language_service.dart';
import 'core/utils/app_colors.dart';
import 'features/fertilizers/fertilizers_screen.dart';
import 'features/home/home_screen.dart';
import 'features/crop_ai/crop_ai_screen.dart';
import 'features/insecticides/insecticides_screen.dart';
import 'features/irrigation/irrigation_screen.dart';
import 'features/pest_detection/pest_detection_screen.dart';
import 'features/crop_recommendation/crop_recommendation_screen.dart';
import 'features/pesticides/pesticides_screen.dart';
import 'features/weather/weather_screen.dart';
import 'features/government_schemes/government_schemes_screen.dart';
import 'l10n/app_localizations.dart';
import 'features/soil_health/soil_health_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Get saved language
  final savedLanguage = await LanguageService.getCurrentLanguage();

  runApp(
    MultiProvider(
      providers: [
        Provider<OpenAIService>(create: (_) => OpenAIService()),
        Provider<WeatherService>(create: (_) => WeatherService()),
        Provider<GovernmentSchemesService>(
            create: (_) => GovernmentSchemesService()),
      ],
      child: MyApp(initialLanguage: savedLanguage),
    ),
  );
}

class MyApp extends StatefulWidget {
  final String initialLanguage;

  const MyApp({super.key, required this.initialLanguage});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Locale _locale;

  @override
  void initState() {
    super.initState();
    _locale = Locale(widget.initialLanguage);
  }

  void _changeLanguage(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CropAdvisor',
      debugShowCheckedModeBanner: false,

      // Localization - CRITICAL: This must be set for language changes to work
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LanguageService.supportedLocales,

      theme: ThemeData(
        primarySwatch: AppColors.primarySwatch,
        primaryColor: AppColors.primaryColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),

      home: MainNavigationScreen(onLanguageChanged: _changeLanguage),

      routes: {
        '/home': (context) => const HomeScreen(),
        '/crop-ai': (context) => const CropAIScreen(),
        '/pest-detection': (context) => const PestDetectionScreen(),
        '/crop-recommendation': (context) => const CropRecommendationScreen(),
        '/weather': (context) => const WeatherScreen(),
        '/government-schemes': (context) => const GovernmentSchemesScreen(),
        '/soil-health': (context) => const SoilHealthScreen(),
        '/irrigation': (context) => const IrrigationScreen(),
        '/equipment': (context) => const EquipmentScreen(),
        '/pesticides': (context) => const PesticidesScreen(),
        '/fertizilers': (context) => const FertilizersScreen(),
        '/insecticides': (context) => const InsecticidesScreen(),
      },
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final Function(Locale) onLanguageChanged;

  const MainNavigationScreen({
    super.key,
    required this.onLanguageChanged,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<Widget> get _screens => [
        HomeScreen(
            onLanguageChanged: widget.onLanguageChanged), // Pass the callback
        const CropAIScreen(),
        const PestDetectionScreen(),
        const WeatherScreen(),
        const GovernmentSchemesScreen(),
      ];

  void _onItemTapped(int index) {
    if (_currentIndex == index) return;

    setState(() {
      _currentIndex = index;
    });

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        selectedItemColor: AppColors.primaryColor,
        unselectedItemColor: AppColors.textSecondary,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home),
            label: localizations.home,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.psychology_outlined),
            activeIcon: const Icon(Icons.psychology),
            label: localizations.aiAssistant,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bug_report_outlined),
            activeIcon: const Icon(Icons.bug_report),
            label: localizations.pestDetection,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.cloud_outlined),
            activeIcon: const Icon(Icons.cloud),
            label: localizations.weather,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.account_balance_outlined),
            activeIcon: const Icon(Icons.account_balance),
            label: localizations.schemes,
          ),
        ],
      ),
    );
  }
}
