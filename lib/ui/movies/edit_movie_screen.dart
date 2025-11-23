import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/validators.dart';
import '../../data/local/model/genre_model.dart';
import '../../data/local/model/user_movie_model.dart';
import '../../data/repository/movie_repository.dart';
import '../../services/movie_api_service.dart';
import '../../services/image_service.dart';
import '../components/custom_app_bar.dart';
import '../components/custom_button.dart';
import '../components/custom_input_field.dart';
import '../components/genre_chip.dart';

/// Pantalla para editar película existente
class EditMovieScreen extends StatefulWidget {
  const EditMovieScreen({super.key});

  @override
  State<EditMovieScreen> createState() => _EditMovieScreenState();
}

class _EditMovieScreenState extends State<EditMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _synopsisController = TextEditingController();
  final _yearController = TextEditingController();
  final _movieApiService = MovieApiService();
  final _movieRepository = MovieRepository();
  final _imageService = ImageService.instance;

  bool _isLoading = false;
  bool _isLoadingGenres = true;
  final List<String> _selectedGenres = [];
  List<GenreModel> _genres = [];
  String? _errorMessage;
  String? _selectedImagePath;
  UserMovieModel? _movie;
  bool _imageChanged = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Obtener la película a editar
    if (_movie == null) {
      final movie = ModalRoute.of(context)!.settings.arguments as UserMovieModel?;
      if (movie != null) {
        _movie = movie;
        _loadMovieData();
        _loadGenres();
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _synopsisController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  /// Cargar datos de la película en los campos
  void _loadMovieData() {
    if (_movie == null) return;
    
    _titleController.text = _movie!.title;
    _synopsisController.text = _movie!.synopsis;
    _yearController.text = _movie!.year.toString();
    _selectedGenres.addAll(_movie!.genresList);
    _selectedImagePath = _movie!.posterUrl;
  }

  /// Cargar géneros desde la API de TMDb
  Future<void> _loadGenres() async {
    setState(() {
      _isLoadingGenres = true;
      _errorMessage = null;
    });

    try {
      final allGenres = await _movieApiService.fetchGenres();
      
      final priorityGenreIds = [
        28, 12, 16, 35, 80, 18, 14, 27, 878, 53,
      ];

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
              const Text(
                'Cambiar Póster',
                style: AppTypography.h5,
              ),
              const SizedBox(height: 16),
              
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
                title: const Text('Tomar Foto', style: AppTypography.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromCamera();
                },
              ),
              
              const Divider(color: AppColors.border),
              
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
                title: const Text('Galería', style: AppTypography.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  _pickImageFromGallery();
                },
              ),
              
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
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _selectedImagePath = null;
                      _imageChanged = true;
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

  Future<void> _pickImageFromCamera() async {
    final result = await _imageService.pickFromCamera();
    
    if (result.success && result.imagePath != null) {
      setState(() {
        _selectedImagePath = result.imagePath;
        _imageChanged = true;
      });
    } else {
      _showError(result.message);
    }
  }

  Future<void> _pickImageFromGallery() async {
    final result = await _imageService.pickFromGallery();
    
    if (result.success && result.imagePath != null) {
      setState(() {
        _selectedImagePath = result.imagePath;
        _imageChanged = true;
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

      if (_movie == null) {
        _showError('Error: no se encontró la película');
        return;
      }

      setState(() => _isLoading = true);

      try {
        final sanitizedTitle = Validators.sanitizeInput(_titleController.text);
        final sanitizedSynopsis = Validators.sanitizeInput(_synopsisController.text);
        final year = int.parse(_yearController.text);

        final updatedMovie = _movie!.copyWith(
          title: sanitizedTitle,
          synopsis: sanitizedSynopsis,
          year: year,
          genres: _selectedGenres.join(', '),
          posterUrl: _selectedImagePath,
        );

        final result = await _movieRepository.updateMovie(updatedMovie);

        setState(() => _isLoading = false);

        if (result.success) {
          if (mounted) {
            Navigator.pop(context, true);
            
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
        _showError('Error al actualizar película: ${e.toString()}');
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
    if (_movie == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Text('Error: No se encontró la película'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: 'Editar Película',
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
                // Póster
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
                        ),
                      ),
                      child: _buildPosterWidget(),
                    ),
                  ),
                ),
                
                const SizedBox(height: 32),
                
                CustomInputField(
                  label: 'Título',
                  hint: 'Ej: Inception',
                  controller: _titleController,
                  validator: Validators.movieTitle,
                ),
                
                const SizedBox(height: 24),
                
                CustomInputField(
                  label: 'Sinopsis',
                  hint: 'Escribe una breve sinopsis...',
                  controller: _synopsisController,
                  maxLines: 5,
                  validator: Validators.movieSynopsis,
                ),
                
                const SizedBox(height: 24),
                
                Row(
                  children: [
                    const Text('Género(s)', style: AppTypography.h5),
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
                
                if (_genres.isEmpty && !_isLoadingGenres)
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
                
                CustomInputField(
                  label: 'Año de Lanzamiento',
                  hint: 'Ej: 2010',
                  controller: _yearController,
                  keyboardType: TextInputType.number,
                  validator: Validators.year,
                ),
                
                const SizedBox(height: 32),
                
                CustomButton(
                  text: 'Guardar Cambios',
                  isLoading: _isLoading,
                  onPressed: _isLoading ? null : _handleSave,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPosterWidget() {
    if (_selectedImagePath != null && _selectedImagePath!.isNotEmpty) {
      // Verificar si es URL o archivo local
      if (_selectedImagePath!.startsWith('http://') || _selectedImagePath!.startsWith('https://')) {
        // Es URL de la API
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                _selectedImagePath!,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      strokeWidth: 2,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return _buildPlaceholder();
                },
              ),
              _buildEditOverlay(),
            ],
          ),
        );
      } else {
        // Es archivo local
        final imageFile = _imageService.getImageFile(_selectedImagePath!);
        if (imageFile != null) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  imageFile,
                  fit: BoxFit.cover,
                ),
                _buildEditOverlay(),
              ],
            ),
          );
        }
      }
    }
    
    return _buildPlaceholder();
  }

  Widget _buildEditOverlay() {
    return Positioned(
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
            const Icon(Icons.edit, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              'Toca para cambiar',
              style: AppTypography.caption.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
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
        const Text('Cambiar Póster', style: AppTypography.bodyMedium),
        const SizedBox(height: 4),
        Text(
          'Toca para agregar imagen',
          style: AppTypography.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

