import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../core/constants/email_config.dart';

/// Servicio para envío de correos electrónicos
class EmailService {
  static final EmailService instance = EmailService._internal();
  
  EmailService._internal();

  /// Enviar correo de recuperación de contraseña
  Future<EmailResult> sendPasswordResetEmail({
    required String recipientEmail,
    required String recipientName,
    required String resetToken,
  }) async {
    try {
      // Configurar servidor SMTP
      final smtpServer = SmtpServer(
        EmailConfig.smtpHost,
        port: EmailConfig.smtpPort,
        ssl: EmailConfig.useSSL,
        username: EmailConfig.senderEmail,
        password: EmailConfig.senderPassword,
      );

      // Crear enlace de recuperación (en producción, sería una URL de tu app)
      // Por ahora, incluimos el token en el mensaje
      final resetLink = 'uanfilms://reset-password?token=$resetToken&email=$recipientEmail';

      // Crear mensaje
      final message = Message()
        ..from = Address(EmailConfig.senderEmail, EmailConfig.senderName)
        ..recipients.add(recipientEmail)
        ..subject = 'Recuperación de contraseña - UanFilms'
        ..html = _buildPasswordResetEmailHtml(
          recipientName: recipientName,
          resetToken: resetToken,
          resetLink: resetLink,
        );

      // Enviar correo
      final sendReport = await send(message, smtpServer);
      
      return EmailResult(
        success: true,
        message: 'Correo enviado exitosamente',
        details: 'Mensaje enviado: ${sendReport.toString()}',
      );
    } on MailerException catch (e) {
      return EmailResult(
        success: false,
        message: 'Error al enviar correo',
        details: 'Error: ${e.toString()}',
      );
    } catch (e) {
      return EmailResult(
        success: false,
        message: 'Error inesperado al enviar correo',
        details: 'Error: ${e.toString()}',
      );
    }
  }

  /// Construir HTML del correo de recuperación de contraseña
  String _buildPasswordResetEmailHtml({
    required String recipientName,
    required String resetToken,
    required String resetLink,
  }) {
    return '''
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recuperación de Contraseña</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #0f0f0f;
            color: #e0e0e0;
            margin: 0;
            padding: 0;
        }
        .container {
            max-width: 600px;
            margin: 40px auto;
            background-color: #1a1a1a;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.5);
        }
        .header {
            background: linear-gradient(135deg, #dc1f26 0%, #b71c1c 100%);
            padding: 30px;
            text-align: center;
        }
        .header h1 {
            margin: 0;
            color: #ffffff;
            font-size: 28px;
            font-weight: 600;
        }
        .content {
            padding: 40px 30px;
        }
        .greeting {
            font-size: 18px;
            margin-bottom: 20px;
            color: #ffffff;
        }
        .message {
            line-height: 1.6;
            margin-bottom: 30px;
            color: #b0b0b0;
        }
        .token-box {
            background-color: #2a2a2a;
            border-left: 4px solid #dc1f26;
            padding: 20px;
            margin: 25px 0;
            border-radius: 4px;
        }
        .token-label {
            font-size: 12px;
            color: #808080;
            margin-bottom: 8px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        .token-code {
            font-family: 'Courier New', monospace;
            font-size: 24px;
            color: #dc1f26;
            font-weight: bold;
            letter-spacing: 2px;
            word-break: break-all;
        }
        .button {
            display: inline-block;
            background-color: #dc1f26;
            color: #ffffff;
            padding: 14px 32px;
            text-decoration: none;
            border-radius: 6px;
            font-weight: 600;
            margin: 10px 0;
            transition: background-color 0.3s;
        }
        .button:hover {
            background-color: #b71c1c;
        }
        .warning {
            background-color: #2a2a2a;
            border-left: 4px solid #ffa726;
            padding: 15px;
            margin: 25px 0;
            border-radius: 4px;
            color: #ffa726;
            font-size: 14px;
        }
        .footer {
            background-color: #0f0f0f;
            padding: 25px;
            text-align: center;
            font-size: 13px;
            color: #606060;
        }
        .footer a {
            color: #dc1f26;
            text-decoration: none;
        }
        .instructions {
            background-color: #2a2a2a;
            padding: 20px;
            border-radius: 6px;
            margin: 20px 0;
        }
        .instructions ol {
            margin: 10px 0;
            padding-left: 20px;
            color: #b0b0b0;
        }
        .instructions li {
            margin: 10px 0;
            line-height: 1.5;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🎬 UanFilms</h1>
        </div>
        
        <div class="content">
            <div class="greeting">
                Hola, $recipientName
            </div>
            
            <div class="message">
                Recibimos una solicitud para restablecer la contraseña de tu cuenta en UanFilms. 
                Si no realizaste esta solicitud, puedes ignorar este correo de forma segura.
            </div>
            
            <div class="token-box">
                <div class="token-label">Tu código de recuperación:</div>
                <div class="token-code">$resetToken</div>
            </div>
            
            <div class="instructions">
                <strong style="color: #ffffff;">Instrucciones para restablecer tu contraseña:</strong>
                <ol>
                    <li>Abre la aplicación UanFilms</li>
                    <li>Ve a la pantalla de "Olvidé mi contraseña"</li>
                    <li>Ingresa el código de recuperación mostrado arriba</li>
                    <li>Crea tu nueva contraseña</li>
                </ol>
            </div>
            
            <div class="warning">
                ⚠️ <strong>Importante:</strong> Este código expirará en 1 hora por seguridad. 
                Si no lo usas antes de que expire, deberás solicitar un nuevo código.
            </div>
            
            <div class="message" style="margin-top: 30px; font-size: 14px;">
                Si tienes problemas para restablecer tu contraseña, no dudes en contactarnos.
            </div>
        </div>
        
        <div class="footer">
            <p>Este es un correo automático, por favor no respondas a este mensaje.</p>
            <p>© 2025 UanFilms. Todos los derechos reservados.</p>
            <p>Universidad Antonio Nariño</p>
        </div>
    </div>
</body>
</html>
    ''';
  }

  /// Enviar correo de bienvenida (opcional)
  Future<EmailResult> sendWelcomeEmail({
    required String recipientEmail,
    required String recipientName,
  }) async {
    try {
      final smtpServer = SmtpServer(
        EmailConfig.smtpHost,
        port: EmailConfig.smtpPort,
        ssl: EmailConfig.useSSL,
        username: EmailConfig.senderEmail,
        password: EmailConfig.senderPassword,
      );

      final message = Message()
        ..from = Address(EmailConfig.senderEmail, EmailConfig.senderName)
        ..recipients.add(recipientEmail)
        ..subject = '¡Bienvenido a UanFilms! 🎬'
        ..html = '''
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <style>
        body { font-family: Arial, sans-serif; background-color: #0f0f0f; color: #e0e0e0; }
        .container { max-width: 600px; margin: 40px auto; background-color: #1a1a1a; border-radius: 12px; }
        .header { background: linear-gradient(135deg, #dc1f26 0%, #b71c1c 100%); padding: 30px; text-align: center; }
        .header h1 { margin: 0; color: #ffffff; font-size: 28px; }
        .content { padding: 40px 30px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🎬 ¡Bienvenido a UanFilms!</h1>
        </div>
        <div class="content">
            <p>Hola, $recipientName</p>
            <p>Gracias por unirte a UanFilms, tu nueva comunidad de amantes del cine.</p>
            <p>Estamos emocionados de tenerte con nosotros. ¡Empieza a descubrir y calificar tus películas favoritas!</p>
        </div>
    </div>
</body>
</html>
        ''';

      await send(message, smtpServer);
      
      return EmailResult(
        success: true,
        message: 'Correo de bienvenida enviado',
      );
    } catch (e) {
      return EmailResult(
        success: false,
        message: 'Error al enviar correo de bienvenida',
        details: e.toString(),
      );
    }
  }
}

/// Resultado de operación de envío de correo
class EmailResult {
  final bool success;
  final String message;
  final String? details;

  EmailResult({
    required this.success,
    required this.message,
    this.details,
  });
}

