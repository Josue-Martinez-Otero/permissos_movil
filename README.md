# permissos_movil

Repositorio de la práctica 13 de móvil.

Aplicacion Flutter de la practica guiada sobre solicitudes de permisos en
tiempo de ejecucion. El inicio no solicita permisos de forma masiva: cada
solicitud se inicia desde su tarjeta y muestra una explicacion previa.

## Permisos implementados

| Permiso | Uso funcional | Configuracion Android | Configuracion iOS | Alternativa |
|---|---|---|---|---|
| Camara | Capturar imagenes o escanear codigos | `CAMERA` | `NSCameraUsageDescription` | Ingreso manual del dato |
| Ubicacion | Obtener coordenadas precisas | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | `NSLocationWhenInUseUsageDescription` | Direccion o ciudad |
| Fotos | Seleccionar o guardar imagenes | Permisos multimedia Android 13+ y almacenamiento maximo Android 12 | `NSPhotoLibraryUsageDescription`, `NSPhotoLibraryAddUsageDescription` | Continuar sin adjuntar |
| Microfono | Grabar observaciones por voz | `RECORD_AUDIO` | `NSMicrophoneUsageDescription` | Nota escrita |
| Internet | Sincronizacion o modo offline | `INTERNET` | No requiere descripcion | Trabajo local |

## Estados gestionados

- Concedido: confirma el permiso disponible.
- Denegado: conserva la funcion alternativa.
- Denegado permanentemente: muestra dialogo y abre Ajustes.
- Restringido o limitado: mantiene una respuesta segura y permite reintentar.
- La lista puede actualizarse con el boton de refresco o al volver a la app.

## Evidencia sugerida

Captura cada resultado en el dispositivo:

1. Estado inicial antes de aceptar.
2. Dialogo educativo antes de la solicitud nativa.
3. Resultado aprobado.
4. Resultado denegado.
5. Resultado permanente y boton para abrir Ajustes.
6. Retorno de Ajustes y estado actualizado.

## Ejecucion

```powershell
flutter pub get
flutter analyze
flutter test
flutter run
```
