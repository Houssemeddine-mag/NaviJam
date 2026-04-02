import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/region_selection_screen.dart';
import 'screens/map_screen.dart';
import 'services/storage_service.dart';
import 'services/driving_monitor_service.dart';
import 'models/region.dart';
import 'config/api_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  ApiConfig.validate();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const NaviJamApp());
}

class NaviJamApp extends StatelessWidget {
  const NaviJamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NaviJam - Traffic Watcher',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      home: const SplashScreen(),
      routes: {
        '/region-selection': (context) => const RegionSelectionScreen(),
        '/map': (context) {
          final region = ModalRoute.of(context)!.settings.arguments as Region?;
          return MapScreen(region: region ?? Region.predefinedRegions.first);
        },
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await Future.delayed(const Duration(seconds: 1));

    final storage = await StorageService.getInstance();
    final hasSeenRegionSelector = await storage.hasSeenRegionSelector();

    if (!mounted) return;

    // Start background driving monitor
    DrivingMonitorService().startMonitoring();

    if (hasSeenRegionSelector) {
      final selectedRegion = await storage.getSelectedRegion();

      if (selectedRegion != null) {
        Navigator.of(context).pushReplacementNamed(
          '/map',
          arguments: selectedRegion,
        );
      } else {
        Navigator.of(context).pushReplacementNamed('/region-selection');
      }
    } else {
      Navigator.of(context).pushReplacementNamed('/region-selection');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.traffic,
              size: 100,
              color: Colors.white,
            ),
            SizedBox(height: 24),
            Text(
              'NaviJam',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Traffic Watcher',
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
            SizedBox(height: 48),
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
