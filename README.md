# 🎬 UanFilms

**UanFilms** es una aplicación móvil moderna de reseñas de películas desarrollada con Flutter, diseñada con un elegante tema oscuro y arquitectura limpia.

---

## 📱 Descripción

UanFilms permite a los cinéfilos descubrir películas, escribir reseñas, calificar sus favoritas y crear listas personalizadas. La aplicación integra The Movie Database API (TMDb) con almacenamiento local SQFlite.

---

## 1. 🏗️ Infraestructura

### Backend/Servicios
- **Firebase**: Autenticación con Google Sign-In
- **TMDb API**: Información de películas (trending, búsqueda, detalles)
- **SMTP (Mailer)**: Recuperación de contraseña por email

### Base de Datos Local
- **SQFlite**: Base de datos SQLite local (`uanfilms.db`, versión 7)
  - **users**: Usuarios registrados
  - **user_movies**: Lista personal de películas
  - **reviews**: Reseñas y calificaciones
  - **notifications**: Notificaciones del usuario
  - **notification_settings**: Configuración de notificaciones
  - **review_likes**: Likes en reseñas
  - **review_comments**: Comentarios en reseñas
  - **movie_cache**: Caché de películas de TMDb (modo offline)
- **SharedPreferences**: Preferencias de usuario (tema, sesión)

### Plataformas
- **Android**: Gradle (Kotlin DSL), google-services.json
- **iOS**: Soportado (configuración pendiente)

---

## 2. 🛠️ Tecnologías y Herramientas

### Framework
- **Flutter SDK**: ^3.9.2
- **Dart**: ^3.9.2

### Gestión de Estado
- **Provider**: State management (ThemeProvider)

### Autenticación
- **Firebase Auth**: ^4.15.3
- **Google Sign-In**: ^6.2.1
- **Crypto**: ^3.0.3 (SHA-256 para contraseñas)

### Base de Datos
- **SQFlite**: ^2.3.0
- **Path**: ^1.9.0

### Networking
- **HTTP**: ^1.0.0 (Peticiones TMDb API)
- **Cached Network Image**: ^3.3.1 (Cache de posters)

### UI/UX
- **Flutter SVG**: ^2.0.10 (Logos vectoriales)
- **Image Picker**: ^1.0.7 (Fotos de perfil)
- **Cupertino Icons**: ^1.0.8
- **Material Design 3**: Dark theme

### Testing y Generación
- **Flutter Test**: Tests unitarios
- **Build Runner**: ^2.4.7 (Generación de código)
- **JSON Serializable**: ^6.7.1

---

## 3. 📁 Estructura del Proyecto

```
lib/
├── main.dart                          # Punto de entrada
├── firebase_options.dart              # Configuración Firebase
│
├── core/                              # Núcleo de la app
│   ├── constants/                     # Constantes globales
│   │   ├── api_constants.dart         # API keys y URLs TMDb
│   │   ├── app_colors.dart            # Paleta de colores
│   │   ├── app_theme.dart             # Temas claro/oscuro
│   │   ├── app_typography.dart        # Tipografías
│   │   ├── email_config.dart          # Configuración SMTP
│   │   └── genre_constants.dart       # Géneros de películas
│   ├── providers/
│   │   └── theme_provider.dart        # Proveedor de tema
│   ├── router/
│   │   └── app_router.dart            # Sistema de rutas
│   └── utils/
│       └── validators.dart            # Validaciones de formularios
│
├── data/                              # Capa de datos
│   ├── local/
│   │   ├── app_database.dart          # Gestor SQFlite (Singleton)
│   │   ├── dao/                       # Data Access Objects
│   │   │   ├── user_dao.dart          # CRUD usuarios
│   │   │   ├── movie_dao.dart         # CRUD lista personal
│   │   │   ├── review_dao.dart        # CRUD reseñas
│   │   │   ├── notification_dao.dart  # CRUD notificaciones
│   │   │   ├── review_like_dao.dart   # CRUD likes en reseñas
│   │   │   ├── review_comment_dao.dart # CRUD comentarios
│   │   │   └── movie_cache_dao.dart    # Caché de películas
│   │   └── model/                     # Modelos de datos
│   │       ├── user_model.dart        # Usuario
│   │       ├── movie_*.dart           # Películas
│   │       ├── review_model.dart      # Reseñas
│   │       ├── notification_model.dart # Notificaciones
│   │       └── review_*.dart          # Likes y comentarios
│   └── repository/                    # Lógica de negocio
│       ├── movie_repository.dart
│       ├── review_repository.dart
│       ├── notification_repository.dart
│       └── review_interaction_repository.dart
│
├── services/                          # Servicios externos
│   ├── auth_service.dart              # Autenticación (email + Google)
│   ├── movie_api_service.dart         # Integración TMDb API con caché offline
│   ├── email_service.dart             # Envío de correos
│   ├── image_service.dart             # Gestión de imágenes
│   └── appearance_preferences_service.dart # Preferencias UI
│
└── ui/                                # Interfaz de usuario
    ├── components/                    # Componentes reutilizables
    │   ├── custom_app_bar.dart
    │   ├── custom_bottom_nav_bar.dart
    │   ├── custom_button.dart
    │   ├── custom_input_field.dart
    │   ├── movie_card.dart
    │   ├── rating_stars.dart
    │   ├── genre_chip.dart
    │   └── splash_screen.dart
    ├── movies/                        # Pantallas de películas
    │   ├── home_screen.dart           # Inicio (trending, populares)
    │   ├── search_screen.dart         # Búsqueda + filtros
    │   ├── my_list_screen.dart        # Lista personal
    │   ├── movie_details_screen.dart  # Detalles de película
    │   ├── rate_movie_screen.dart     # Calificar y reseñar
    │   ├── add_movie_screen.dart      # Agregar película
    │   └── edit_movie_screen.dart     # Editar película
    ├── settings/                      # Pantallas de configuración
    │   ├── profile_screen.dart
    │   ├── edit_profile_screen.dart
    │   ├── change_password_screen.dart
    │   ├── appearance_screen.dart     # Tema, color, tamaño fuente
    │   ├── privacy_screen.dart
    │   ├── notifications_screen.dart
    │   └── user_stats_screen.dart     # Estadísticas
    ├── users/                         # Pantallas de autenticación
    │   ├── login_screen.dart
    │   ├── register_screen.dart
    │   ├── forgot_password_screen.dart
    │   └── reset_password_screen.dart
    └── theme/                         # Configuración de tema
        ├── color_schemes.dart
        ├── dark_theme.dart
        └── typography.dart
```

---

## 4. 📄 Archivos Principales

### Core
| Archivo | Función |
|---------|---------|
| `main.dart` | Inicializa Firebase, configura Provider, define MaterialApp |
| `app_router.dart` | Define 20+ rutas de navegación |
| `app_theme.dart` | Temas claro/oscuro con color de acento dinámico |
| `app_colors.dart` | 8 colores de acento validados en Adobe Color |
| `validators.dart` | Validaciones avanzadas (XSS, SQL Injection, contraseñas seguras) |

### Data Layer
| Archivo | Función |
|---------|---------|
| `app_database.dart` | Singleton SQFlite, migraciones, seed data |
| `user_dao.dart` | Login, registro, actualización, eliminación lógica |
| `movie_dao.dart` | Gestión de lista personal (agregar, quitar, verificar) |
| `review_dao.dart` | CRUD de reseñas con calificaciones |
| `user_model.dart` | Modelo con serialización JSON |

### Services
| Archivo | Función |
|---------|---------|
| `auth_service.dart` | Login email/password + Google, gestión sesión |
| `movie_api_service.dart` | Trending, búsqueda, detalles, cast (TMDb API) |
| `email_service.dart` | Envío de tokens de recuperación |
| `image_service.dart` | Selección y almacenamiento de fotos |

### UI - Películas
| Archivo | Función |
|---------|---------|
| `home_screen.dart` | Trending, Populares, Próximos estrenos |
| `search_screen.dart` | Búsqueda + filtros por género |
| `my_list_screen.dart` | Lista personal con tabs (Todas, Vistas, Por Ver) |
| `movie_details_screen.dart` | Sinopsis, cast, reseñas, botones de acción |
| `rate_movie_screen.dart` | Calificar (estrellas) y escribir reseña |

### UI - Autenticación
| Archivo | Función |
|---------|---------|
| `login_screen.dart` | Login email o Google |
| `register_screen.dart` | Registro con validaciones |
| `forgot_password_screen.dart` | Solicitud de token |
| `reset_password_screen.dart` | Cambio con token |

### UI - Configuración
| Archivo | Función |
|---------|---------|
| `profile_screen.dart` | Perfil, estadísticas, opciones |
| `edit_profile_screen.dart` | Editar nombre, email, foto |
| `appearance_screen.dart` | Tema, color acento, tamaño fuente |
| `user_stats_screen.dart` | Películas, reseñas, calificación promedio |

---

## 5. 🎨 Componentes y Funcionalidades

### 🗄️ Base de Datos (SQFlite)

**Versión**: 7 | **Nombre**: `uanfilms.db`

| Tabla | Columnas principales | Función |
|-------|----------------------|---------|
| `users` | id, email, password_hash, full_name, photo_url, auth_provider, google_id | Usuarios registrados |
| `user_movies` | id, user_id, tmdb_id, title, synopsis, year, genres, poster_url | Lista personal de películas |
| `reviews` | id, user_id, movie_id, tmdb_id, movie_title, rating, review, poster_path | Reseñas y calificaciones |
| `notifications` | id, user_id, type, title, message, is_read | Notificaciones del usuario |
| `notification_settings` | id, user_id, silence_all, new_reviews, replies_and_reactions, etc. | Configuración de notificaciones |
| `review_likes` | id, review_id, user_id | Likes en reseñas |
| `review_comments` | id, review_id, user_id, comment | Comentarios en reseñas |
| `movie_cache` | id, tmdb_id, cache_type, genre_id, search_query, movie_data, expires_at | Caché de películas TMDb |

**Características:**
- Foreign keys habilitadas
- Migraciones automáticas
- Caché offline con expiración automática
- Datos de prueba en debug: `demo@uanfilms.com / demo123`

### 🎯 DAOs (Data Access Objects)

**UserDao:**
- `insert()` - Crear usuario
- `getUserByEmail()` - Login
- `update()` - Actualizar perfil
- `delete()` - Eliminación lógica

**MovieDao:**
- `addToList()` - Agregar película
- `removeFromList()` - Quitar película
- `getUserMovies()` - Obtener lista
- `isInList()` - Verificar existencia

**ReviewDao:**
- `insertReview()` - Crear reseña
- `updateReview()` - Editar reseña
- `getReviewsByUser()` - Reseñas del usuario
- `deleteReview()` - Eliminar reseña

### 🖼️ Pantallas

**Total: 20+ pantallas**

1. **Splash** → Logo animado
2. **Login** → Email/password + Google
3. **Registro** → Validaciones exhaustivas
4. **Recuperación** → Token por email
5. **Home** → Trending, populares, próximos
6. **Búsqueda** → Filtros por género
7. **Mi Lista** → Películas guardadas
8. **Detalles** → Sinopsis, cast, reseñas
9. **Calificar** → Estrellas + texto
10. **Perfil** → Estadísticas y configuración

### 🔐 Autenticación

**Dos métodos:**
1. **Email/Password**: SHA-256, almacenado en SQFlite
2. **Google Sign-In**: Firebase Auth

**Recuperación:**
- Token único generado
- Email enviado con enlace
- Validación y cambio de contraseña

### 🎨 Personalización

**AppearancePreferencesService** guarda:
- Tema (claro/oscuro)
- Color de acento (8 opciones)
- Tamaño de fuente (0.8x - 1.2x)

### 📊 Estadísticas

- Total de películas en lista
- Total de reseñas escritas
- Calificación promedio
- Géneros favoritos (próximamente)

---

## 🚀 Instalación

### Prerrequisitos
- Flutter SDK ^3.9.2
- Dart SDK ^3.9.2
- Android Studio / VS Code con extensión Flutter
- Emulador Android o dispositivo físico

### Pasos de Instalación

1. **Clonar el repositorio**
```bash
git clone https://github.com/pbeltran28/uan-films.app.git
cd uan-films.app
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Configurar Firebase (opcional, para Google Sign-In)**
   - Crea un proyecto en Firebase Console
   - Descarga `google-services.json` y colócalo en `android/app/`
   - Obtén el SHA-1 de tu certificado: `.\obtener_sha1.ps1`
   - Agrega el SHA-1 en Firebase Console > Configuración del proyecto > Aplicaciones Android
   - Habilita Google Sign-In en Authentication > Sign-in method

4. **Configurar email SMTP (opcional, para recuperación de contraseña)**
   - Copia `lib/core/constants/email_config.example.dart` a `email_config.dart`
   - Configura tus credenciales SMTP (Gmail, Outlook, etc.)

5. **Configurar API Key de TMDb**
   - Obtén tu API Key en: https://www.themoviedb.org/settings/api
   - Agrega tu API Key en `lib/core/constants/api_constants.dart`

6. **Ejecutar la aplicación**
```bash
flutter run
```

### Usuarios de Prueba (Modo Debug)
```
Email: demo@uanfilms.com
Password: demo123

Email: admin@uanfilms.com
Password: admin123

Email: test@test.com
Password: test123
```

---

## 🎯 Componentes Reutilizables

| Componente | Descripción |
|------------|-------------|
| `CustomButton` | Botones primarios, outlined, text |
| `CustomInputField` | Campos de texto con validación |
| `CustomAppBar` | Barra superior con título y acciones |
| `CustomBottomNavBar` | Navegación inferior (4 tabs) |
| `MovieCard` | Tarjeta de película con poster |
| `RatingStars` | Calificación por estrellas (interactivo) |
| `GenreChip` | Chip de género con color |
| `SectionHeader` | Encabezado de sección |
| `SplashScreen` | Pantalla de carga animada |
| `GoogleLogo` | Logo de Google vectorial |

---

## 🎨 Paleta de Colores

### Tema Oscuro (Default)
| Color | Hex | Uso |
|-------|-----|-----|
| **Primary** | #FFC107 | Amarillo/Dorado - Botones, acentos |
| **Background** | #121212 | Fondo principal |
| **Surface** | #1E1E1E | Cards, contenedores |
| **Text Primary** | #FFFFFF | Texto principal |
| **Text Secondary** | #B3B3B3 | Texto secundario |
| **Error** | #CF6679 | Errores y alertas |

### Colores de Acento Disponibles
1. Amarillo/Dorado (default)
2. Rojo
3. Rosa
4. Púrpura
5. Azul
6. Cian
7. Verde
8. Naranja

*Todos validados en [Adobe Color](https://color.adobe.com/es/create/color-contrast-analyzer)*

---

## 📝 Convenciones de Código

- **Archivos**: `snake_case` (ej: `login_screen.dart`)
- **Clases**: `PascalCase` (ej: `LoginScreen`)
- **Variables**: `camelCase` (ej: `isLoading`)
- **Constantes**: `camelCase` con prefijo opcional (ej: `primaryColor`)
- Uso de `const` siempre que sea posible
- Trailing commas para mejor legibilidad
- Comentarios en español
- Líneas de código < 80 caracteres (recomendado)

---

## ✅ Estado de Implementación

### ✅ Completado
- [x] Autenticación (email/password + Google Sign-In)
- [x] Base de datos SQFlite (8 tablas)
- [x] Integración TMDb API con caché offline
- [x] Sistema de reseñas y calificaciones
- [x] Sistema de notificaciones
- [x] Likes y comentarios en reseñas
- [x] Lista personal de películas
- [x] Gestión de perfil y configuración
- [x] Recuperación de contraseña por email
- [x] Personalización de apariencia (tema, color, fuente)
- [x] Validaciones avanzadas de seguridad
- [x] Splash screen animado
- [x] Navegación completa con bottom nav
- [x] Modo offline con caché de películas

### 📋 Futuras Mejoras
- [ ] Notificaciones push
- [ ] Compartir reseñas en redes sociales
- [ ] Migrar a Riverpod (state management)
- [ ] Implementar Freezed para modelos
- [ ] Animaciones y transiciones mejoradas
- [ ] Soporte para iOS completo
- [ ] Tests de integración
- [ ] CI/CD pipeline

---

## 🧪 Testing

### Ejecutar tests
```bash
# Todos los tests
flutter test

# Tests específicos
flutter test test/validators_test.dart
flutter test test/validators_security_test.dart
```

### Tests Implementados
- ✅ Validaciones de email
- ✅ Validaciones de contraseña
- ✅ Validaciones de seguridad (XSS, SQL Injection)
- ⏳ Tests de widgets (pendiente)
- ⏳ Tests de integración (pendiente)

---

---

## 🛠️ Scripts Útiles

| Script | Descripción |
|--------|-------------|
| `obtener_sha1.ps1` | Obtiene SHA-1 para Firebase (Windows) |
| `obtener_sha1.bat` | Versión alternativa (Windows) |
| `extraer_bd.ps1` | Extrae base de datos del emulador |
| `verificar_firebase.dart` | Verifica configuración de Firebase |

---

---

## 👥 Contribución

¿Quieres contribuir? ¡Genial!

1. Fork el proyecto
2. Crea tu rama: `git checkout -b feature/nueva-caracteristica`
3. Commit tus cambios: `git commit -m 'Agregar nueva característica'`
4. Push a la rama: `git push origin feature/nueva-caracteristica`
5. Abre un Pull Request

**Guías de contribución:**
- Sigue las convenciones de código
- Agrega tests para nuevas funcionalidades
- Actualiza la documentación
- Verifica que no haya errores de lint

---

## 📄 Licencia y Uso de APIs

Este proyecto es privado y está desarrollado con fines educativos para la Universidad Antonio Nariño.

### Uso de TMDb API

Esta aplicación utiliza la API de **The Movie Database (TMDb)** para obtener información de películas. El uso de esta API está sujeto a los términos y condiciones de TMDb:

- **Términos de Uso de TMDb**: https://www.themoviedb.org/documentation/api/terms-of-use
- **Política de Privacidad de TMDb**: https://www.themoviedb.org/privacy-policy

**Aspectos importantes:**
- Los datos de películas son proporcionados por TMDb y están sujetos a sus términos de uso
- Esta aplicación no almacena ni redistribuye los datos de TMDb de manera no autorizada
- El uso de la API es únicamente para fines educativos y de desarrollo
- Se respetan los derechos de autor y propiedad intelectual de TMDb y sus colaboradores
- Los datos se utilizan únicamente para mostrar información a los usuarios dentro de la aplicación
- No se realiza scraping ni extracción masiva de datos
- Se cumple con las limitaciones de rate limiting establecidas por TMDb

**Atribución requerida:**
Esta aplicación utiliza datos de TMDb. Los datos de películas, imágenes y contenido relacionado son propiedad de TMDb y sus colaboradores.

### Cumplimiento Legal

Esta aplicación:
- ✅ No infringe derechos de autor
- ✅ Respeta los términos de servicio de TMDb
- ✅ Utiliza la API de manera responsable y dentro de los límites permitidos
- ✅ No almacena ni redistribuye contenido protegido por derechos de autor
- ✅ Está desarrollada exclusivamente para fines educativos

**Nota**: Los usuarios deben obtener su propia API Key de TMDb para uso personal. La aplicación no incluye una API Key preconfigurada por razones de seguridad.

---

## 📧 Contacto

Para preguntas, sugerencias o reportar bugs, contacta al equipo de desarrollo.

---

## 📌 Notas Importantes

- **Versión de la app**: 1.0.0+1
- **Versión de BD**: 7
- **SDK mínimo de Android**: 21 (Android 5.0 Lollipop)
- **Tema por defecto**: Dark Mode
- **API utilizada**: TMDb (The Movie Database)
- **Modo offline**: Caché automático de películas para uso sin conexión

---

**Desarrollado con ❤️ usando Flutter por el equipo de UanFilms**

*Última actualización: Noviembre 2025*
