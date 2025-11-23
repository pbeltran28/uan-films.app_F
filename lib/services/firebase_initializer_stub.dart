/// Stub para inicialización de Firebase (usado cuando Firebase no está disponible, como en web)
Future<void> initializeFirebase() async {
  // No hacer nada - Firebase no está disponible en esta plataforma
  // La app continuará funcionando sin Firebase
  return;
}
