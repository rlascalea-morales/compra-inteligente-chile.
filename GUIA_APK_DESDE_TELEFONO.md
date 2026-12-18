# Cómo obtener el APK desde un teléfono Android

Esta carpeta contiene el código Flutter. El APK no se compila en el teléfono; se compila en un servicio de integración continua.

## Opción guiada con GitHub Actions

1. En el navegador del teléfono, entra a https://github.com y crea una cuenta o inicia sesión.
2. Crea un repositorio nuevo, por ejemplo `compra-inteligente-chile`. Puedes dejarlo privado.
3. Descomprime este ZIP usando el administrador de archivos del teléfono.
4. Sube al repositorio el contenido de esta carpeta (no solamente el ZIP), conservando la carpeta `.github/workflows`.
   - Si la aplicación web móvil no permite cargar carpetas, activa "Sitio para computadora" en el navegador.
   - Comprueba que `pubspec.yaml`, `lib/` y `.github/workflows/build-apk.yml` queden en la raíz del repositorio.
5. Abre la pestaña Actions del repositorio, selecciona "Build Android APK" y pulsa "Run workflow".
6. Cuando termine correctamente, abre la ejecución y descarga el artefacto `compra-inteligente-chile-apk`.
7. Descomprime el artefacto descargado: contiene `app-release.apk`. Ábrelo para instalarlo. Android podría pedir autorización para instalar aplicaciones desde ese navegador/gestor de archivos.

## Seguridad
No publiques claves, contraseñas, archivos `.env` ni datos personales en el repositorio. El repositorio privado es preferible para este proyecto.

## Limitaciones actuales del producto
El APK que resulte de esta versión será una primera compilación de prueba. Incluye listas y almacenamiento local. Aún no incluye cuentas reales, sincronización en nube, comparación automática de supermercados, reconocimiento IA ni AdMob. La cámara puede requerir revisar permisos y probarse en un teléfono físico.
