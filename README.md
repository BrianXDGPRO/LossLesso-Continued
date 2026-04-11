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
- Iconos adaptativos con soporte Material You (Android 13+).

## Capturas
### 📸 Capturas de Pantalla

<p align="center">
  <img src="screenshots/home.png" width="250" />
  <img src="screenshots/espectrograma.png" width="250" />
  <img src="screenshots/espectrograma2.png" width="250" />
</p>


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
flutter build apk --release --split-per-abi
```

Los APKs generados quedan en:

```text
build/app/outputs/flutter-apk/
├── app-armeabi-v7a-release.apk
├── app-arm64-v8a-release.apk     ← (la mayoría de teléfonos modernos)
└── app-x86_64-release.apk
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

---

## ⚠️ NOTAS CRÍTICAS PARA DESARROLLADORES ⚠️

### 1. FidelityLabel es un Enhanced Enum — NO USAR `.name`

**NUNCA accedas a `.name` en `FidelityLabel`.** El getter `.name` de los enums de Dart puede ser eliminado por el compilador AOT de Flutter y el tree-shaker en builds de Release, provocando `NoSuchMethodError` en runtime.

`FidelityLabel` está definido como un **enhanced enum** con propiedades directas:

```dart
enum FidelityLabel {
  losslessOriginal('Lossless Original', 'losslessOriginal'),
  // ...
  const FidelityLabel(this.displayName, this.key);
  final String displayName;  // Para mostrar en la UI
  final String key;           // Para guardar/leer de la base de datos
}
```

**Reglas:**
- En UI: usa `.displayName` → `analysis.fidelityLabel.displayName`
- En SQLite (serializar): usa `.key` → `fidelityLabel.key`
- En SQLite (deserializar): usa `FidelityLabel.fromKey(string)`
- **NUNCA** usar `.name`, `.toString()`, ni `describeEnum()` sobre este enum.

### 2. ProGuard / R8 — Reglas de protección obligatorias

El archivo `android/app/proguard-rules.pro` contiene reglas `-keep` que protegen los plugins nativos de Flutter (file_picker, path_provider, just_audio, etc.) de ser eliminados por R8 durante la minificación.

**⚠️ ATENCIÓN CON FFmpegKit:** El paquete `ffmpeg_kit_flutter_new` usa el namespace Java `com.antonkarpenko.ffmpegkit`, **NO** `com.arthenica.ffmpegkit`. Si las reglas ProGuard referencian el paquete equivocado, FFmpeg dejará de funcionar silenciosamente en Release builds y cualquier conversión DSF crasheará.

**No borrar ni modificar este archivo** o los plugins nativos dejarán de funcionar en Release (MissingPluginException).

### 3. MainActivity.kt — Registro explícito de plugins

`MainActivity.kt` incluye la línea:
```kotlin
GeneratedPluginRegistrant.registerWith(flutterEngine)
```
Esta línea es **obligatoria** porque `configureFlutterEngine` está sobreescrito para el canal de decodificación nativo. Sin ella, los plugins de Flutter no se registran en modo Release.

### 4. Archivos DSF (DSD) — Manejo especial

- La copia de DSF usa **stream pipe** (`openRead().pipe(openWrite())`) en vez de `File.copy()` para evitar OOM.
- Los metadatos se leen con solo **512 bytes** del header (no el archivo completo).
- El parser usa `ByteData.getUint64()` para valores de 64 bits en vez de shifts manuales.
- La reproducción de DSF **no es posible** en Android (limitación de ExoPlayer). Se muestra un mensaje informativo.
- Todo el flujo de importación DSF está envuelto en `try-catch` para garantizar que nunca crashee la app.

---

## Estado del proyecto

El proyecto ya incluye una version publica funcional para Android. Si vas a publicar releases, usa el APK de produccion generado por Flutter y acompana cada release con una nota corta de cambios.
