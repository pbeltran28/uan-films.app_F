import 'dart:io';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

/// Servicio para manejo de imágenes
class ImageService {
  static final ImageService instance = ImageService._internal();
  
  ImageService._internal();

  final ImagePicker _picker = ImagePicker();

  /// Seleccionar imagen desde la galería
  Future<ImageResult> pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) {
        return ImageResult(
          success: false,
          message: 'No se seleccionó ninguna imagen',
        );
      }

      return await _processImage(image);
    } catch (e) {
      return ImageResult(
        success: false,
        message: 'Error al seleccionar imagen: ${e.toString()}',
      );
    }
  }

  /// Tomar foto con la cámara
  Future<ImageResult> pickFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image == null) {
        return ImageResult(
          success: false,
          message: 'No se tomó ninguna foto',
        );
      }

      return await _processImage(image);
    } catch (e) {
      return ImageResult(
        success: false,
        message: 'Error al tomar foto: ${e.toString()}',
      );
    }
  }

  /// Seleccionar foto de perfil (galería o cámara)
  Future<ImageResult> pickProfileImage({required bool isGallery}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: isGallery ? ImageSource.gallery : ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 90,
      );

      if (image == null) {
        return ImageResult(
          success: false,
          message: isGallery 
              ? 'No se seleccionó ninguna imagen' 
              : 'No se tomó ninguna foto',
        );
      }

      return await _processProfileImage(image);
    } catch (e) {
      return ImageResult(
        success: false,
        message: 'Error al seleccionar imagen: ${e.toString()}',
      );
    }
  }

  /// Procesar imagen de perfil y guardarla localmente
  Future<ImageResult> _processProfileImage(XFile image) async {
    try {
      final File imageFile = File(image.path);
      
      // Obtener directorio de documentos de la app
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String profileImagesDir = path.join(appDir.path, 'profile_images');
      
      // Crear directorio si no existe
      final Directory imagesDirectory = Directory(profileImagesDir);
      if (!await imagesDirectory.exists()) {
        await imagesDirectory.create(recursive: true);
      }

      // Generar nombre único para la imagen
      final String fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String savedPath = path.join(profileImagesDir, fileName);

      // Copiar imagen al directorio de la app
      final File savedImage = await imageFile.copy(savedPath);

      // Convertir a base64 para almacenamiento en BD (opcional)
      final bytes = await savedImage.readAsBytes();
      final base64Image = base64Encode(bytes);

      return ImageResult(
        success: true,
        message: 'Imagen guardada exitosamente',
        imagePath: savedPath,
        base64Image: base64Image,
      );
    } catch (e) {
      return ImageResult(
        success: false,
        message: 'Error al procesar imagen: ${e.toString()}',
      );
    }
  }

  /// Procesar imagen de película y guardarla localmente
  Future<ImageResult> _processImage(XFile image) async {
    try {
      final File imageFile = File(image.path);
      
      // Obtener directorio de documentos de la app
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String movieImagesDir = path.join(appDir.path, 'movie_images');
      
      // Crear directorio si no existe
      final Directory imagesDirectory = Directory(movieImagesDir);
      if (!await imagesDirectory.exists()) {
        await imagesDirectory.create(recursive: true);
      }

      // Generar nombre único para la imagen
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String savedPath = path.join(movieImagesDir, fileName);

      // Copiar imagen al directorio de la app
      final File savedImage = await imageFile.copy(savedPath);

      // Convertir a base64 para almacenamiento en BD (opcional)
      final bytes = await savedImage.readAsBytes();
      final base64Image = base64Encode(bytes);

      return ImageResult(
        success: true,
        message: 'Imagen guardada exitosamente',
        imagePath: savedPath,
        base64Image: base64Image,
      );
    } catch (e) {
      return ImageResult(
        success: false,
        message: 'Error al procesar imagen: ${e.toString()}',
      );
    }
  }

  /// Eliminar imagen del almacenamiento
  Future<bool> deleteImage(String imagePath) async {
    try {
      final File imageFile = File(imagePath);
      if (await imageFile.exists()) {
        await imageFile.delete();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error al eliminar imagen: $e');
      return false;
    }
  }

  /// Obtener File desde ruta
  File? getImageFile(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return null;
    
    final file = File(imagePath);
    return file.existsSync() ? file : null;
  }

  /// Convertir base64 a File temporal
  Future<File?> base64ToFile(String base64String) async {
    try {
      final bytes = base64Decode(base64String);
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/temp_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await tempFile.writeAsBytes(bytes);
      return tempFile;
    } catch (e) {
      debugPrint('Error al convertir base64 a archivo: $e');
      return null;
    }
  }
}

/// Resultado de operación de imagen
class ImageResult {
  final bool success;
  final String message;
  final String? imagePath;
  final String? base64Image;

  ImageResult({
    required this.success,
    required this.message,
    this.imagePath,
    this.base64Image,
  });
}

