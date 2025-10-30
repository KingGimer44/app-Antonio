import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart' as custom;
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/turnos_screen.dart';
import 'screens/crear_turno_screen.dart';
import 'screens/reportes_screen.dart';
import 'screens/perfil_screen.dart';
import 'widgets/loading_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Configurar Firebase Auth para desarrollo
  if (kDebugMode) {
    try {
      FirebaseAuth.instance.setSettings(
        appVerificationDisabledForTesting: true,
      );
    } catch (e) {
      debugPrint('Error configurando Firebase Auth: $e');
    }
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => custom.AuthProvider()),
      ],
      child: Consumer<custom.AuthProvider>(
        builder: (context, authProvider, _) {
          return MaterialApp.router(
            title: 'Sistema de Turnos',
            theme: ThemeData(
              primarySwatch: Colors.blue,
              useMaterial3: true,
            ),
            routerConfig: _createRouter(authProvider),
          );
        },
      ),
    );
  }

  GoRouter _createRouter(custom.AuthProvider authProvider) {
    return GoRouter(
      initialLocation: authProvider.isAuthenticated ? '/home' : '/login',
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isLoading = authProvider.isLoading;

        // Si está cargando, no redirigir
        if (isLoading) return null;

        final currentPath = state.uri.toString();
        final isAuthRoute = currentPath == '/login' || currentPath == '/register';
        
        // Si no está autenticado y no está en una ruta de auth, ir a login
        if (!isAuthenticated && !isAuthRoute) {
          return '/login';
        }
        
        // Si está autenticado y está en una ruta de auth, ir a home
        if (isAuthenticated && isAuthRoute) {
          return '/home';
        }
        
        // En cualquier otro caso, no redirigir
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/turnos',
          builder: (context, state) => const TurnosScreen(),
        ),
        GoRoute(
          path: '/crear-turno',
          builder: (context, state) => const CrearTurnoScreen(),
        ),
        GoRoute(
          path: '/reportes',
          builder: (context, state) => const ReportesScreen(),
        ),
        GoRoute(
          path: '/perfil',
          builder: (context, state) => const PerfilScreen(),
        ),
      ],
    );
  }
}