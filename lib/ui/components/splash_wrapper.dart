import 'package:flutter/material.dart';
import 'splash_screen.dart';
import '../../core/router/app_router.dart';

/// Envoltura de la Pantalla de Bienvenida que maneja la navegación automática
class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  @override
  void initState() {
    super.initState();
    _navegarALogin();
  }

  /// Navega a la pantalla de inicio de sesión después de 3 segundos
  Future<void> _navegarALogin() async {
    await Future.delayed(const Duration(seconds: 3));
    
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

