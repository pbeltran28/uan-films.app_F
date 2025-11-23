/// PLANTILLA DE CONFIGURACIÓN DE CORREO ELECTRÓNICO
/// 
/// Este es un archivo de ejemplo. Para usar el servicio de correo:
/// 
/// 1. Copia este archivo y renómbralo a: email_config.dart
/// 2. Completa las credenciales reales
/// 3. Si subes a GitHub, agrega email_config.dart al .gitignore
/// 
/// Comando para copiar:
/// cp lib/core/constants/email_config.example.dart lib/core/constants/email_config.dart

class EmailConfig {
  // ========================================================================
  // CONFIGURACIÓN SMTP
  // ========================================================================
  
  /// Servidor SMTP
  /// 
  /// Ejemplos:
  /// - Gmail: 'smtp.gmail.com'
  /// - Outlook: 'smtp-mail.outlook.com'
  /// - Office 365: 'smtp.office365.com'
  /// - Para UAN: Consultar con TI
  static const String smtpHost = 'smtp.gmail.com';
  
  /// Puerto SMTP
  /// 
  /// Puertos comunes:
  /// - 465: SSL/TLS (Gmail, recomendado)
  /// - 587: STARTTLS (Outlook, Office 365)
  /// - 25: Sin cifrado (NO recomendado)
  static const int smtpPort = 465;
  
  /// Usar SSL/TLS
  /// 
  /// - true: Para puerto 465 (Gmail)
  /// - false: Para puerto 587 con STARTTLS
  static const bool useSSL = true;
  
  /// Email del remitente
  /// 
  /// Opciones:
  /// 1. Correo institucional: pbeltran28@uan.edu.co
  /// 2. Gmail dedicado: uanfilms.app@gmail.com (crear nueva cuenta)
  /// 3. Tu Gmail personal (solo para desarrollo)
  static const String senderEmail = 'TU_CORREO@ejemplo.com';
  
  /// Contraseña del correo
  /// 
  /// ⚠️ IMPORTANTE:
  /// 
  /// Para Gmail:
  /// 1. NO uses tu contraseña normal de Gmail
  /// 2. Debes generar una "Contraseña de aplicación":
  ///    - Ve a: https://myaccount.google.com/apppasswords
  ///    - Activa verificación en 2 pasos si no está activa
  ///    - Selecciona "Correo" y "Otro dispositivo"
  ///    - Copia la contraseña de 16 caracteres
  ///    - Pégala aquí (sin espacios)
  /// 
  /// Para correo institucional UAN:
  /// - Contacta al departamento de TI
  /// - Pregunta por configuración SMTP
  /// - Usa la contraseña que te indiquen
  static const String senderPassword = 'TU_CONTRASEÑA_AQUI';
  
  /// Nombre que aparecerá como remitente
  static const String senderName = 'UanFilms - Soporte';
  
  /// Email de respaldo (opcional)
  static const String? backupEmail = null;
  
  // ========================================================================
  // MÉTODOS DE VALIDACIÓN
  // ========================================================================
  
  /// Validar que la configuración está completa
  static bool isConfigured() {
    return senderPassword != 'TU_CONTRASEÑA_AQUI' && 
           senderPassword.isNotEmpty &&
           senderEmail != 'TU_CORREO@ejemplo.com' &&
           senderEmail.isNotEmpty &&
           smtpHost.isNotEmpty;
  }
  
  /// Obtener mensaje de error de configuración
  static String getConfigurationError() {
    if (!isConfigured()) {
      return 'La configuración de correo no está completa. '
             'Por favor, edita el archivo email_config.dart '
             'y configura las credenciales SMTP correctas. '
             'Ver INSTRUCCIONES_CONFIGURACION_CORREO.md para ayuda.';
    }
    return '';
  }
}

// ========================================================================
// GUÍA RÁPIDA DE CONFIGURACIÓN
// ========================================================================
//
// OPCIÓN 1: Gmail (Más Fácil para Desarrollo)
// ============================================
//
// 1. Crea una cuenta Gmail dedicada (ej: uanfilms.app@gmail.com)
//    O usa tu Gmail personal solo para desarrollo
//
// 2. Activa la verificación en 2 pasos:
//    https://myaccount.google.com/security
//
// 3. Genera una contraseña de aplicación:
//    https://myaccount.google.com/apppasswords
//    - Selecciona "Correo"
//    - Selecciona "Otro (nombre personalizado)"
//    - Escribe "UanFilms App"
//    - Click en "Generar"
//    - Copia la contraseña de 16 caracteres
//
// 4. Configura aquí:
//    static const String smtpHost = 'smtp.gmail.com';
//    static const int smtpPort = 465;
//    static const bool useSSL = true;
//    static const String senderEmail = 'tu_correo@gmail.com';
//    static const String senderPassword = 'xxxx xxxx xxxx xxxx';
//
// 5. ¡Listo! Prueba enviando un correo de recuperación
//
//
// OPCIÓN 2: Correo Institucional UAN
// ====================================
//
// 1. Contacta al departamento de TI de la UAN:
//    - Pregunta por configuración SMTP
//    - Solicita permisos para enviar desde apps externas
//
// 2. Obtén la información:
//    - Servidor SMTP
//    - Puerto (probablemente 587)
//    - Tipo de cifrado (SSL/TLS o STARTTLS)
//
// 3. Configura según te indiquen (ejemplo típico Office 365):
//    static const String smtpHost = 'smtp.office365.com';
//    static const int smtpPort = 587;
//    static const bool useSSL = false;
//    static const String senderEmail = 'pbeltran28@uan.edu.co';
//    static const String senderPassword = 'tu_contraseña_institucional';
//
// 4. Prueba la configuración
//
//
// OPCIÓN 3: Servicios de Terceros (Recomendado para Producción)
// ==============================================================
//
// Para producción, considera usar servicios especializados:
//
// - SendGrid: https://sendgrid.com/
//   * 100 correos/día gratis
//   * Fácil integración
//   * Analíticas incluidas
//
// - Mailgun: https://www.mailgun.com/
//   * 5000 correos/mes gratis
//   * API potente
//
// - AWS SES: https://aws.amazon.com/ses/
//   * Muy económico
//   * Escalable
//   * Requiere configuración AWS
//
// ========================================================================
// SEGURIDAD
// ========================================================================
//
// ⚠️ IMPORTANTE:
//
// 1. NUNCA subas este archivo con credenciales reales a GitHub
//
// 2. Agrega al .gitignore (descomenta la línea):
//    # lib/core/constants/email_config.dart
//
// 3. Usa variables de entorno en producción:
//    - flutter_dotenv
//    - Firebase Remote Config
//    - Backend API (más seguro)
//
// 4. Para producción, implementa un backend que envíe los correos
//    en lugar de enviarlos directamente desde la app móvil
//
// ========================================================================
// TROUBLESHOOTING
// ========================================================================
//
// Error: "Username and Password not accepted"
// Solución: Usar contraseña de aplicación de Google, no tu contraseña normal
//
// Error: "Connection timeout"
// Solución: Verificar puerto (465 para SSL, 587 para STARTTLS)
//
// Error: "El correo no llega"
// Solución: Revisar spam, esperar 1-2 minutos, verificar email destino
//
// Para más ayuda, lee:
// - INSTRUCCIONES_CONFIGURACION_CORREO.md (inicio rápido)
// - docs/RECUPERACION_CONTRASEÑA.md (guía completa)
//
// ========================================================================

