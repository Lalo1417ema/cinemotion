# CineMotion

Aplicación Flutter para explorar películas y series, buscar títulos y actores,
consultar tráileres y guardar favoritos y comentarios con Firebase.

## Ejecutar

1. Copia `.env.template` a `.env`.
2. Completa `THE_MOVIEDB_KEY` con tu clave de TMDB.
3. Ejecuta `flutter pub get` y `flutter run`.

## Configuración Firebase

La configuración de Android y Web se genera en `lib/firebase_options.dart` con
FlutterFire. Para registrar otra plataforma, inicia sesión con Firebase CLI y
ejecuta `flutterfire configure --project=<project-id> --platforms=android,ios,web`.

En Firebase, activa **Authentication → Sign-in method → Email/Password** y
**Google**, crea una base de datos de **Cloud Firestore** y publica las reglas
de `firestore.rules`. Para Android, registra la huella SHA-1 de cada certificado
de firma en la configuración de la app Firebase y vuelve a descargar
`google-services.json`. En Web, agrega el dominio de publicación a los dominios
autorizados de Firebase Authentication.

`.env` contiene la clave de TMDB y está excluido de Git. Los valores de
`firebase_options.dart` son configuración de cliente generada por FlutterFire;
la seguridad de los datos se controla con las reglas de Firestore.

## Preparar el lanzamiento Android

La app usa el identificador Android `cdhidalgo.tecnm.mx.cinemotion` y firma
las compilaciones de producción con `android/key.properties` y una clave de
carga local. Nunca subas ese archivo ni el keystore al repositorio. Conserva
una copia de seguridad segura de ambos y registra en Firebase las huellas SHA
de la clave de carga y del certificado de firma de Play App Signing para
habilitar Google Sign-In.

Para generar el paquete de publicación:

```shell
flutter build appbundle --release
```

El archivo resultante se crea en `build/app/outputs/bundle/release/app-release.aab`.

## Funcionalidades

- Inicio con cartelera, populares, próximos estrenos y series de TV.
- Categorías para películas y series: populares, mejor valoradas, cartelera,
  próximos estrenos y programación de TV.
- Búsqueda global o filtrada por película, serie y actor; filmografía de actores.
- Detalle de película/serie con reparto, tráiler, favoritos y comentarios.
- Registro e inicio de sesión con correo/contraseña o Google mediante Firebase.
- Favoritos privados por usuario y comentarios almacenados en Firestore.

## Fuentes

Los datos de películas, series, reparto y tráileres provienen de TMDB. CineMotion
no está avalada ni certificada por TMDB.
