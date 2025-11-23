/// Validadores para formularios con protección contra inyección SQL
class Validators {
  Validators._();

  // Lista de patrones peligrosos para inyección SQL (solo para nombres)
  static const _sqlInjectionPatterns = [
    "'", '"', ';', '--', '/*', '*/', 'xp_', 'sp_', 'DROP', 
    'INSERT', 'DELETE', 'UPDATE', 'CREATE', 'ALTER', 'SELECT',
    'UNION', 'EXEC', 'EXECUTE', 'SCRIPT', '<', '>',
  ];

  /// Sanitiza una cadena removiendo caracteres peligrosos
  static String sanitizeInput(String input) {
    // Remover espacios al inicio y final
    String sanitized = input.trim();
    
    // Remover múltiples espacios consecutivos
    sanitized = sanitized.replaceAll(RegExp(r'\s+'), ' ');
    
    return sanitized;
  }

  /// Detecta patrones de inyección SQL
  static bool _containsSqlInjection(String value) {
    final upperValue = value.toUpperCase();
    
    for (final pattern in _sqlInjectionPatterns) {
      if (upperValue.contains(pattern.toUpperCase())) {
        return true;
      }
    }
    
    return false;
  }

  /// Valida que un campo no esté vacío
  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }

  /// Valida formato de email con protección mejorada
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo electrónico es requerido';
    }

    final cleanValue = sanitizeInput(value);

    // Validar longitud máxima razonable
    if (cleanValue.length > 254) {
      return 'El correo es demasiado largo';
    }

    // Regex para validación de email
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9][a-zA-Z0-9._+-]*@[a-zA-Z0-9][a-zA-Z0-9.-]*\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(cleanValue)) {
      return 'Ingresa un correo electrónico válido';
    }

    // Validar que tenga al menos un punto después del @
    final parts = cleanValue.split('@');
    if (parts.length != 2) {
      return 'Ingresa un correo electrónico válido';
    }

    final domain = parts[1];
    if (!domain.contains('.')) {
      return 'El dominio del correo debe contener un punto';
    }

    // Validar que el dominio no termine en punto
    if (domain.endsWith('.')) {
      return 'El dominio del correo no es válido';
    }

    // Validar longitud de la parte local (antes del @)
    if (parts[0].length > 64) {
      return 'La parte local del correo es demasiado larga';
    }

    return null;
  }

  /// Valida longitud mínima
  static String? minLength(String? value, int length, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName es requerido';
    }

    if (value.length < length) {
      return '$fieldName debe tener al menos $length caracteres';
    }

    return null;
  }

  /// Valida contraseña con requisitos de seguridad mejorados
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es requerida';
    }

    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }

    if (value.length > 128) {
      return 'La contraseña es demasiado larga';
    }

    // Validar que tenga al menos una letra mayúscula
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Debe contener al menos una mayúscula';
    }

    // Validar que tenga al menos una letra minúscula
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Debe contener al menos una minúscula';
    }

    // Validar que tenga al menos un número
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Debe contener al menos un número';
    }

    return null;
  }

  /// Valida que dos contraseñas coincidan
  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }

    if (value != password) {
      return 'Las contraseñas no coinciden';
    }

    return null;
  }

  /// Valida nombre completo con protección contra inyección SQL
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es requerido';
    }

    final cleanValue = sanitizeInput(value);

    if (cleanValue.length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }

    if (cleanValue.length > 100) {
      return 'El nombre es demasiado largo';
    }

    // Verificar caracteres especiales no permitidos
    // Solo permitir letras, acentos, ñ, espacios, guiones y apóstrofes
    final nameRegex = RegExp(
      r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s\-']+$",
      unicode: true,
    );

    if (!nameRegex.hasMatch(cleanValue)) {
      return 'El nombre solo puede contener letras y espacios';
    }

    // Detectar patrones de inyección SQL adicionales
    if (_containsSqlInjection(cleanValue)) {
      return 'El nombre contiene caracteres no permitidos';
    }

    // Validar que no contenga números
    if (RegExp(r'\d').hasMatch(cleanValue)) {
      return 'El nombre no puede contener números';
    }

    // Validar que no contenga múltiples guiones o apóstrofes consecutivos
    if (RegExp(r"[-']{2,}").hasMatch(cleanValue)) {
      return 'El nombre contiene caracteres repetidos no válidos';
    }

    // Validar que cada palabra empiece con letra (permite iniciales de 1 carácter)
    final words = cleanValue.split(RegExp(r'\s+'));
    for (final word in words) {
      if (word.isNotEmpty && !RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ]').hasMatch(word)) {
        return 'Cada nombre debe comenzar con una letra';
      }
    }

    return null;
  }

  /// Valida año
  static String? year(String? value) {
    if (value == null || value.isEmpty) {
      return 'El año es requerido';
    }

    // Solo permitir dígitos
    if (!RegExp(r'^\d+$').hasMatch(value)) {
      return 'El año solo puede contener números';
    }

    final year = int.tryParse(value);
    if (year == null) {
      return 'Ingresa un año válido';
    }

    final currentYear = DateTime.now().year;
    const minYear = 1895; // Año aproximado del inicio del cine
    
    if (year < minYear) {
      return 'El año debe ser mayor o igual a $minYear';
    }
    
    if (year > currentYear) {
      return 'El año no puede ser mayor al año actual ($currentYear)';
    }

    return null;
  }

  /// Valida título de película con protección contra inyección SQL
  static String? movieTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El título es requerido';
    }

    final cleanValue = sanitizeInput(value);

    if (cleanValue.length < 1) {
      return 'El título debe tener al menos 1 carácter';
    }

    if (cleanValue.length > 200) {
      return 'El título es demasiado largo';
    }

    // Detectar patrones de inyección SQL
    if (_containsSqlInjection(cleanValue)) {
      return 'El título contiene caracteres no permitidos';
    }

    // Permitir letras, números, espacios y algunos caracteres especiales comunes en títulos
    final titleRegex = RegExp(
      r"^[a-zA-Z0-9áéíóúÁÉÍÓÚñÑüÜ\s\-:,.!?&'()]+$",
      unicode: true,
    );

    if (!titleRegex.hasMatch(cleanValue)) {
      return 'El título contiene caracteres no válidos';
    }

    return null;
  }

  /// Valida sinopsis de película con protección contra inyección SQL
  static String? movieSynopsis(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La sinopsis es requerida';
    }

    final cleanValue = sanitizeInput(value);

    if (cleanValue.length < 10) {
      return 'La sinopsis debe tener al menos 10 caracteres';
    }

    if (cleanValue.length > 1000) {
      return 'La sinopsis es demasiado larga';
    }

    // Detectar patrones de inyección SQL
    if (_containsSqlInjection(cleanValue)) {
      return 'La sinopsis contiene caracteres no permitidos';
    }

    return null;
  }
}

