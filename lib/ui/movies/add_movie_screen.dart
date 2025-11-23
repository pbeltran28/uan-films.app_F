import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../data/local/model/genre_model.dart';
import '../../data/local/model/user_movie_model.dart';
import '../../data/repository/movie_repository.dart';
import '../../services/auth_service.dart';
import '../../services/movie_api_service.dart';
import '../../services/image_service.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';
import '../components/genre_chip.dart';

/// Pantalla para agregar nueva película
class AddMovieScreen extends StatefulWidget {
  const AddMovieScreen({super.key});

  @override
  State<AddMovieScreen> createState() => _AddMovieScreenState();
}

class _AddMovieScreenState extends State<AddMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _synopsisController = TextEditingController();
  final _yearController = TextEditingController();
  final _movieApiService = MovieApiService();
  final _movieRepository = MovieRepository();
  final _authService = AuthService.instance;
  final _imageService = ImageService.instance;

  bool _isLoading = false;
  bool _isLoadingGenres = true;
  final List<String> _selectedGenres = [];
  List<GenreModel> _genres = [];
  String? _errorMessage;
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    _loadGenres();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _synopsisController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  /// Cargar géneros desde la API de TMDb
  Future<void> _loadGenres() async {
    setState(() {
      _isLoadingGenres = true;
      _errorMessage = null;
    });

    try {
      final allGenres = await _movieApiService.fetchGenres();
      
      // Filtrar los géneros más relevantes (máximo 10)
      // Priorizar géneros populares
      final priorityGenreIds = [
        28,  // Acción
        12,  // Aventura
        16,  // Animación
        35,  // Comedia
        80,  // Crimen
        18,  // Drama
        14,  // Fantasía
        27,  // Terror
        878, // Ciencia Ficción
        53,  // Thriller
      ];

      // Ordenar géneros poniendo los prioritarios primero
      allGenres.sort((a, b) {
        final aIndex = priorityGenreIds.indexOf(a.id);
        final bIndex = priorityGenreIds.indexOf(b.id);
        
        if (aIndex == -1 && bIndex == -1) return 0;
        if (aIndex == -1) return 1;
        if (bIndex == -1) return -1;
        
        return aIndex.compareTo(bIndex);
      });

      setState(() {
        _genres = allGenres.take(10).toList();
        _isLoadingGenres = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar géneros: ${e.toString()}';
        _isLoadingGenres = false;
      });
    }
  }

  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else {
        _selectedGenres.add(genre);
      }
    });
  }

  /// Mostrar opciones para seleccionar imagen
  Future<void> _showImageSourceOptions() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Título
              const Text(
                'Agregar Póster',
                style: AppTypography.h5,
              ),
              const SizedBox(height: 16),
              
              // Opción: Cámara
              ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: AppColors.primary,
                  ),
                ),
                title: const Text(
                  'Tomar Foto',
                  style: AppTypography.bodyMedium,
                ),
                subtitle: Text(
                  'Usa la cámara para tomar una foto',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
              
              const Divider(color: AppColors.border),
              
              // Opción: Galería
              ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_library,
                    color: AppColors.primary,
                  ),
                ),
                title: const Text(
                  'Galería',
                  style: AppTypography.bodyMedium,
                ),
                subtitle: Text(
                  'Selecciona una imagen de tu galería',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
              
              // Opción: Eliminar (solo si hay imagen)
              if (_selectedImagePath != null) ...[
                const Divider(color: AppColors.border),
                ListTile(
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: AppColors.error,
                    ),
                  ),
                  title: Text(
                    'Eliminar Foto',
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  subtitle: Text(
                    'Quitar la imagen seleccionada',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _selectedImagePath = null;
                    });
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Seleccionar imagen desde cámara
  Future<void> _pickImageFromCamera() async {
    final result = await _imageService.pickFromCamera();
    
    if (result.success && result.imagePath != null) {
      setState(() {
        _selectedImagePath = result.imagePath;
      });
    } else {
      _showError(result.message);
    }
  }

  /// Seleccionar imagen desde galería
  Future<void> _pickImageFromGallery() async {
    final result = await _imageService.pickFromGallery();
    
    if (result.success && result.imagePath != null) {
      setState(() {
        _selectedImagePath = result.imagePath;
      });
    } else {
      _showError(result.message);
    }
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedGenres.isEmpty) {
        _showError('Por favor selecciona al menos un género');
        return;
      }

      final currentUser = _authService.currentUser;
      if (currentUser == null) {
        _showError('No hay usuario autenticado');
        return;
      }

      setState(() => _isLoading = true);

      try {
        // Sanitizar inputs para prevenir inyección SQL
        final sanitizedTitle = Validators.sanitizeInput(_titleController.text);
        final sanitizedSynopsis = Validators.sanitizeInput(_synopsisController.text);
        final year = int.parse(_yearController.text);

        // Crear película
        final movie = UserMovieModel(
          userId: currentUser.id!,
          title: sanitizedTitle,
          synopsis: sanitizedSynopsis,
          year: year,
          genres: _selectedGenres.join(', '),
          posterUrl: _selectedImagePath,
        );

        // Guardar en base de datos
        final result = await _movieRepository.addMovie(movie);

        setState(() => _isLoading = false);

        if (result.success) {
          if (mounted) {
            Navigator.pop(context, true); // Retornar true para indicar éxito
            
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(result.message),
                backgroundColor: AppColors.success,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        } else {
          _showError(result.message);
        }
      } catch (e) {
        setState(() => _isLoading = false);
        _showError('Error al guardar película: ${e.toString()}');
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Agregar Película',
        showBackButton: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: AppColors.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Póster de la película
                Center(
                  child: GestureDetector(
                    onTap: _showImageSourceOptions,
                    child: Container(
                      width: 200,
                      height: 280,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _selectedImagePath != null 
                              ? AppColors.primary 
                              : AppColors.border,
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: _selectedImagePath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(
                                    File(_selectedImagePath!),
                                    fit: BoxFit.cover,
                                  ),
                                  // Overlay de editar
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [
                                            Colors.black.withOpacity(0.7),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.edit,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Toca para cambiar',
                                            style: AppTypography.caption.copyWith(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.add_photo_alternate,
                                    color: AppColors.background,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'Agregar Póster',
                                  style: AppTypography.bodyMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Toca para agregar imagen',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Título
                CustomInputField(
                  label: 'Título',
                  hint: 'Ej: Inception',
                  controller: _titleController,
                  validator: Validators.movieTitle,
                ),
                
                const SizedBox(height: 24),
                
                // Sinopsis
                CustomInputField(
                  label: 'Sinopsis',
                  hint: 'Escribe una breve sinopsis...',
                  controller: _synopsisController,
                  maxLines: 5,
                  validator: Validators.movieSynopsis,
                ),
                
                const SizedBox(height: 24),
                
                // Género(s)
                Row(
                  children: [
                    const Text(
                      'Género(s)',
                      style: AppTypography.h5,
                    ),
                    const SizedBox(width: 8),
                    if (_isLoadingGenres)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: AppColors.error,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.refresh,
                            color: AppColors.error,
                            size: 20,
                          ),
                          onPressed: _loadGenres,
                        ),
                      ],
                    ),
                  )
                else if (_genres.isEmpty && !_isLoadingGenres)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'No se pudieron cargar los géneros',
                      style: AppTypography.bodySmall,
                    ),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _genres.map((genre) {
                      return GenreChip(
                        label: genre.name,
                        isSelected: _selectedGenres.contains(genre.name),
                        onTap: () => _toggleGenre(genre.name),
                      );
                    }).toList(),
                  ),
                
                const SizedBox(height: 24),
                
                // Año de lanzamiento
                CustomInputField(
                  label: 'Año de Lanzamiento',
                  hint: 'Ej: 2010',
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  validator: Validators.year,
                ),
                
                const SizedBox(height: 32),
                
                // Botón de guardar
                CustomButton(
                  text: 'Guardar Película',
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _handleSave,
                ),
                
                const SizedBox(height: 16),
                
                // Información de seguridad
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.security,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Todos los campos son validados para garantizar la seguridad de tus datos',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
