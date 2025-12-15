import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/notificacion_page.dart';
import 'services/auth_service.dart';

// Navigator global
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Solicitar permisos de notificaciones
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // Obtener token FCM
  String? token = await messaging.getToken();
  debugPrint("Token FCM: $token");

  // App en primer plano
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    final notification = message.notification;
    if (notification != null && navigatorKey.currentContext != null) {
      ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
        SnackBar(
          content: Text(
            "${notification.title}: ${notification.body}",
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  });

  // App en segundo plano
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
    navigatorKey.currentState?.pushNamed('/notificacion');
  });

  // App cerrada completamente
  RemoteMessage? initialMessage =
  await FirebaseMessaging.instance.getInitialMessage();

  runApp(const MyApp());

  // Navegar después de que la app ya cargó
  if (initialMessage != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigatorKey.currentState?.pushNamed('/notificacion');
    });
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'MoviBus TURA',
      theme: ThemeData(primarySwatch: Colors.blue),

      // Rutas
      initialRoute: '/',
      routes: {
        '/': (context) => StreamBuilder(
          stream: AuthService().authStateChanges,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasData) {
              return const HomePage();
            }
            return const LoginPage();
          },
        ),
        '/notificacion': (context) => const NotificacionPage(),
      },
    );
  }
}
