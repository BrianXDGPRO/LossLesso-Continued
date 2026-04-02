# LOSSLESSO

Aplicacion Flutter para importar audio local, analizar fidelidad y guardar historico offline.

## Crear proyecto base

Si el workspace esta vacio, ejecutar:

```bash
flutter create . --org com.losslesso.app --platforms android
```

Luego mantener los archivos de `lib/`, `pubspec.yaml`, `.vscode/launch.json` y `analysis_options.yaml` de este repositorio.

## Correr en VS Code

1. Abrir carpeta del proyecto.
2. Ejecutar `flutter pub get`.
3. Seleccionar dispositivo Android (emulador o fisico).
4. Ejecutar la configuracion `LOSSLESSO (Flutter)` desde Run and Debug.

## Notas MVP

- El espectrograma actual usa una representacion estimada desde bytes del archivo (rapida y offline).
- La arquitectura deja preparado el reemplazo por FFT real o TensorFlow Lite.
