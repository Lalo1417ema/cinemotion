import 'package:dio/dio.dart';

String mediaErrorMessage(Object error) {
  if (error is DioException) {
    if (error.response?.statusCode == 401) {
      return 'TMDB rechazó la solicitud. Verifica la clave de API.';
    }
    return 'No se pudo conectar con TMDB. Revisa tu conexión e inténtalo de nuevo.';
  }
  return 'No se pudo cargar el contenido (${error.runtimeType}).';
}
