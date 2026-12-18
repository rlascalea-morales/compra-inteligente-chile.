# Compra Inteligente Chile — versión inicial

Aplicación Flutter Android para listas de compras, control básico de precios y uso sin conexión.

## Incluido en esta entrega
- Interfaz Material 3 en español.
- Inicio con totales y productos pendientes.
- Listas agrupadas por categoría.
- Alta manual de productos con cantidad, precio, categoría y supermercado.
- Captura de fotografía desde la cámara para asociarla al producto.
- Marcar productos como comprados.
- Resumen de gasto registrado por supermercado.
- Persistencia local SQLite: los datos permanecen en el dispositivo sin internet.

## Aún no incluido
Esta entrega es una base funcional inicial, no una aplicación lista para publicar:
- Registro/inicio de sesión y sincronización multi-dispositivo.
- Historial mensual permanente y comparación de precios por mes.
- Reconocimiento de productos por IA y lectura de códigos de barras.
- Conectores automáticos de precios de supermercados.
- Publicidad AdMob.
- Pruebas completas, iconos, política de privacidad y configuración final de publicación.

## Requisitos
- Flutter SDK estable.
- Android Studio y Android SDK.
- Un dispositivo Android o emulador.

## Ejecutar
Desde esta carpeta:

```bash
flutter pub get
flutter run
```

## Generar paquete Android
```bash
flutter build appbundle --release
```

El archivo AAB se genera normalmente en:
`build/app/outputs/bundle/release/app-release.aab`

## Permisos
Para la captura de imágenes, revisar la configuración de permisos de cámara en AndroidManifest.xml según las versiones Android objetivo y los requisitos de Google Play.

## Próximos pasos técnicos
1. Añadir autenticación y backend Supabase.
2. Implementar cola de sincronización y resolución de conflictos.
3. Separar precio observado, precio promocional y precio efectivamente pagado.
4. Incorporar catálogo normalizado por código de barras, marca y contenido neto.
5. Añadir integraciones de precios con fuentes autorizadas.
