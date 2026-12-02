# ANITEC Flutter

Aplicación móvil académica de NOVATICK. El cliente consume la API REST v1 de ANITEC mediante HTTPS.

## Android

| Modo | Nombre | Application ID | Firma |
| --- | --- | --- | --- |
| Debug y profile | ANITEC Dev | `pe.novatick.anitec.dev` | Debug y profile |
| Release | ANITEC | `pe.novatick.anitec` | Release configurada externamente o diagnóstico sin firma |

Los dos modos usan `https://anitec-staging.onrender.com/api/v1/` de forma predeterminada. Debug y profile aceptan `ANITEC_DEV_API_BASE_URL` como URL HTTPS de una API autorizada con ruta `/api/v1/`. Release conserva el host académico. Para desarrollo, sustituye `dev-api.example.invalid` por el host autorizado.

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d emulator-5554
flutter build apk --debug
flutter run --profile -d <dispositivo-fisico>
flutter run -d emulator-5554 --dart-define=ANITEC_DEV_API_BASE_URL=https://dev-api.example.invalid/api/v1/
flutter build apk --debug --dart-define=ANITEC_DEV_API_BASE_URL=https://dev-api.example.invalid/api/v1/
flutter build apk --release
```

La APK de diagnóstico release se genera sin firma y no es instalable. Para una build firmada, el entorno privado de compilación debe proporcionar `ANITEC_ANDROID_KEYSTORE` (ruta absoluta), `ANITEC_ANDROID_STORE_PASSWORD`, `ANITEC_ANDROID_KEY_ALIAS` y `ANITEC_ANDROID_KEY_PASSWORD`. Con las cuatro variables, el comando anterior produce una APK firmada con esa clave. Para ejecutarla en un dispositivo con instalación compatible, usa `flutter run --release -d <dispositivo>`. El emulador Pixel 4a se usa para ejecutar debug.

El identificador release coincide con la variante Kotlin base histórica. Kotlin v1.0.3 de entrega emplea `pe.novatick.anitec.tf`. Debug Flutter puede coexistir con ambas.
