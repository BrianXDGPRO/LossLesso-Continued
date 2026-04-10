# LOSSLESSO

LOSSLESSO es una app Flutter para analisis de audio offline enfocada en fidelidad, revision visual y comparacion rapida de archivos locales. Esta pensada para Android y trabaja sin depender de servicios en la nube.

## Caracteristicas

- Importacion local de audio con copia a la biblioteca interna.
- Analisis heuristico de fidelidad con clasificacion y score.
- Espectrograma vertical con zoom, escalado alto y diagnostico explicativo.
- Historial local de analisis y canciones escaneadas en el inicio.
- Reproduccion offline y comparticion de resultados.
- Soporte para formatos comunes y lectura extendida de archivos hi-res segun metadata disponible.
- Internacionalización (i18n) con soporte para idioma nativo (Español) e Inglés como fallback automático guiado por el OS.

## Capturas



## Requisitos

- Flutter 3.41 o superior.
- Android 8.0 o superior recomendado.
- Un dispositivo fisico o emulador Android para pruebas.

## Instalacion

```bash
flutter pub get
```

## Ejecucion

```bash
flutter run
```

Si quieres compilar el APK de produccion:

```bash
flutter build apk --release
```

El APK generado queda en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Estructura

- `lib/app`: entrada principal de la app.
- `lib/core`: routing, tema, DI, base de datos y utilidades compartidas.
- `lib/features`: features por dominio (biblioteca, historial, importacion, reproductor, ajustes y espectrograma).
- `lib/shared`: widgets reutilizables.

## Notas tecnicas

- Persistencia local con SQLite.
- Navegacion con `go_router`.
- Estado con `flutter_riverpod`.
- Reproduccion con `just_audio`.
- Internacionalización nativa con `flutter_localizations` vía diccionarios de texto (`.arb`).

## Estado del proyecto

El proyecto ya incluye una version publica funcional para Android. Si vas a publicar releases, usa el APK de produccion generado por Flutter y acompana cada release con una nota corta de cambios.
