import 'package:sqflite/sqflite.dart';
import '../data/local/app_database.dart';
import '../data/local/dao/problem_report_dao.dart';
import '../data/local/model/problem_report_model.dart';
import 'auth_service.dart';

/// Servicio para manejar ayuda y soporte
class HelpSupportService {
  static final HelpSupportService instance = HelpSupportService._internal();
  
  HelpSupportService._internal();

  final ProblemReportDao _reportDao = ProblemReportDao();

  /// Obtener base de datos
  Future<Database> get _database async => await AppDatabase.instance.database;

  /// Enviar reporte de problema
  Future<bool> submitProblemReport({
    required String description,
    String? email,
  }) async {
    try {
      final currentUser = AuthService.instance.currentUser;
      
      // Si no hay usuario en memoria, intentar cargarlo desde la sesión
      if (currentUser == null) {
        await AuthService.instance.loadCurrentUser();
      }

      final db = await _database;
      
      final report = ProblemReportModel(
        userId: AuthService.instance.currentUser?.id,
        description: description,
        email: email ?? AuthService.instance.currentUser?.email,
        status: 'pending',
      );

      await _reportDao.insert(db, report);
      return true;
    } catch (e) {
      print('Error al enviar reporte de problema: $e');
      return false;
    }
  }

  /// Obtener reportes del usuario actual
  Future<List<ProblemReportModel>> getUserReports() async {
    try {
      final currentUser = AuthService.instance.currentUser;
      
      if (currentUser == null || currentUser.id == null) {
        return [];
      }

      final db = await _database;
      return await _reportDao.findByUserId(db, currentUser.id!);
    } catch (e) {
      print('Error al obtener reportes: $e');
      return [];
    }
  }

  /// Buscar en ayuda (simulado - podría conectarse a un servicio real)
  Future<List<Map<String, String>>> searchHelp(String query) async {
    // Simulación de búsqueda - en producción podría conectarse a una API
    await Future.delayed(const Duration(milliseconds: 300));
    
    final allHelpItems = _getAllHelpItems();
    
    if (query.isEmpty) {
      return allHelpItems;
    }

    final lowerQuery = query.toLowerCase();
    return allHelpItems.where((item) {
      return item['title']!.toLowerCase().contains(lowerQuery) ||
             item['content']!.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Obtener todas las preguntas frecuentes
  List<Map<String, String>> getFrequentlyAskedQuestions() {
    return [
      {
        'question': '¿Cómo creo una cuenta?',
        'answer': 'Puedes crear una cuenta usando tu correo electrónico y contraseña, o iniciar sesión con Google. Ve a la pantalla de registro y completa el formulario.',
      },
      {
        'question': '¿Cómo agrego una película a mi lista?',
        'answer': 'Busca la película que deseas agregar, abre sus detalles y presiona el botón "Agregar a Mi Lista".',
      },
      {
        'question': '¿Cómo califico una película?',
        'answer': 'Ve a los detalles de la película y presiona el botón "Calificar". Puedes dar una calificación de 1 a 5 estrellas y escribir una reseña opcional.',
      },
      {
        'question': '¿Puedo cambiar mi contraseña?',
        'answer': 'Sí, ve a Configuración > Perfil > Cambiar Contraseña. Necesitarás tu contraseña actual para cambiarla.',
      },
      {
        'question': '¿Cómo recupero mi contraseña?',
        'answer': 'En la pantalla de inicio de sesión, presiona "¿Olvidaste tu contraseña?" y sigue las instrucciones que recibirás por correo.',
      },
      {
        'question': '¿Cómo cambio mi foto de perfil?',
        'answer': 'Ve a Configuración > Editar Perfil y presiona en tu foto de perfil. Podrás tomar una nueva foto o seleccionar una de tu galería.',
      },
    ];
  }

  /// Obtener todos los tutoriales
  List<Map<String, String>> getTutorials() {
    return [
      {
        'title': 'Primeros Pasos',
        'content': '1. Crea una cuenta o inicia sesión\n2. Explora las películas populares\n3. Agrega películas a tu lista\n4. Califica y reseña tus películas favoritas',
      },
      {
        'title': 'Cómo Buscar Películas',
        'content': 'Usa la barra de búsqueda en la pantalla principal. Puedes buscar por título, género o año. También puedes usar filtros para refinar tu búsqueda.',
      },
      {
        'title': 'Gestión de Tu Lista',
        'content': 'Tu lista personal te permite guardar películas que quieres ver más tarde. Puedes agregar, eliminar y organizar tus películas desde la sección "Mi Lista".',
      },
      {
        'title': 'Reseñas y Calificaciones',
        'content': 'Puedes calificar películas de 1 a 5 estrellas y escribir reseñas detalladas. Tus reseñas serán visibles para otros usuarios según tu configuración de privacidad.',
      },
      {
        'title': 'Configuración de Privacidad',
        'content': 'Ve a Configuración > Privacidad y Seguridad para controlar quién puede ver tu perfil y actividad. Puedes hacer tu perfil privado y ajustar la visibilidad de tus reseñas.',
      },
    ];
  }

  /// Obtener información de contacto
  Map<String, String> getContactInfo() {
    return {
      'email': 'soporte@uanfilms.com',
      'phone': '+57 300 123 4567',
      'hours': 'Lunes a Viernes: 9:00 AM - 6:00 PM',
      'address': 'Universidad Antonio Nariño\nBogotá, Colombia',
    };
  }

  /// Obtener todos los items de ayuda para búsqueda
  List<Map<String, String>> _getAllHelpItems() {
    final items = <Map<String, String>>[];
    
    // Agregar preguntas frecuentes
    for (var faq in getFrequentlyAskedQuestions()) {
      items.add({
        'title': faq['question']!,
        'content': faq['answer']!,
        'type': 'faq',
      });
    }
    
    // Agregar tutoriales
    for (var tutorial in getTutorials()) {
      items.add({
        'title': tutorial['title']!,
        'content': tutorial['content']!,
        'type': 'tutorial',
      });
    }
    
    return items;
  }
}

