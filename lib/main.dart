import 'package:care_emergency_app/screens/home_screen.dart';
import 'package:care_emergency_app/screens/login_screen.dart';
import 'package:care_emergency_app/services/auth_service.dart';
import 'package:care_emergency_app/services/firestore_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CareEmergencyApp());
}

class CareEmergencyApp extends StatefulWidget {
  const CareEmergencyApp({super.key});

  @override
  State<CareEmergencyApp> createState() => _CareEmergencyAppState();
}

class _CareEmergencyAppState extends State<CareEmergencyApp> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '介護施設 非常時連絡アプリ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B5FFF)),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 18),
          bodyMedium: TextStyle(fontSize: 16),
          titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          labelStyle: TextStyle(fontSize: 18),
        ),
      ),
      home: StreamBuilder(
        stream: _authService.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return HomeScreen(
              authService: _authService,
              firestoreService: _firestoreService,
            );
          }
          return LoginScreen(authService: _authService);
        },
      ),
    );
  }
}
