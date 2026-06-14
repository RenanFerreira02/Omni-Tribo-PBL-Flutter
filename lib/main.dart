import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'repositories/alerts_repository.dart';
import 'repositories/missions_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/onboarding_screen.dart';
import 'services/notifications_service.dart';
import 'theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final alertsRepo = AlertsRepository();

  try {
    await Firebase.initializeApp();
    // Background handler deve ser registrado antes do runApp
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (_) {
    // Firebase não configurado — app roda com dados em memória
    // Para ativar: substitua android/app/google-services.json pelas credenciais reais
  }

  // Inicializa notificações locais e FCM (tolera ausência do Firebase)
  await NotificationsService.initialize(alertsRepo);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MissionsRepository()),
        ChangeNotifierProvider(create: (_) => UserRepository()),
        ChangeNotifierProvider.value(value: alertsRepo),
      ],
      child: const OmniTriboApp(),
    ),
  );
}

class OmniTriboApp extends StatelessWidget {
  const OmniTriboApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Omni-Tribo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: greenPrimary),
        scaffoldBackgroundColor: paper,
        useMaterial3: true,
      ),
      home: const OnboardingScreen(),
    );
  }
}
