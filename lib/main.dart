import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'core/constants/app_colors.dart';
import 'core/router/app_router.dart';
import 'core/providers/theme_provider.dart';
import 'services/appearance_preferences_service.dart';

// Importar Firebase solo si no es web
// En web, estos imports no estarán disponibles y la app funcionará sin Firebase
import 'services/firebase_initializer_stub.dart'
    if (dart.library.io) 'services/firebase_initializer.dart'
    if (dart.library.html) 'services/firebase_initializer_stub.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Firebase solo en plataformas móviles (no web)
  await initializeFirebase();
  
  // Configurar orientación de pantalla (solo retrato)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Inicializar servicios
  final appearanceService = AppearancePreferencesService();
  final themeProvider = ThemeProvider(appearanceService);
  
  // Cargar preferencias guardadas
  await themeProvider.initialize();
  
  // Configurar estilo de la barra de estado según el tema inicial
  _updateSystemUIOverlay(themeProvider.isDarkTheme);
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const UanFilmsApp(),
    ),
  );
}

/// Actualizar estilo de la barra de estado según el tema
void _updateSystemUIOverlay(bool isDark) {
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: isDark 
          ? const Color(0xFF121212) 
          : const Color(0xFFFAFAFA),
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    ),
  );
}

/// Aplicación principal de UanFilms
class UanFilmsApp extends StatelessWidget {
  const UanFilmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        // Actualizar UI del sistema cuando cambia el tema
        _updateSystemUIOverlay(themeProvider.isDarkTheme);
        
        // Obtener color de acento seleccionado
        final accentColor = AppColors.accentColorsList[themeProvider.accentColorIndex];
        
        return MaterialApp(
          title: 'UanFilms',
          debugShowCheckedModeBanner: false,
          
          // Temas con color de acento dinámico
          theme: AppTheme.lightTheme(accentColor: accentColor),
          darkTheme: AppTheme.darkTheme(accentColor: accentColor),
          themeMode: themeProvider.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
          
          // Aplicar factor de escala de texto global
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(themeProvider.textScaleFactor),
              ),
              child: child!,
            );
          },
          
          // Ruta inicial (Pantalla de Bienvenida)
          initialRoute: AppRouter.splash,
          
          // Rutas de la aplicación
          routes: AppRouter.routes,
        );
      },
    );
  }
}
