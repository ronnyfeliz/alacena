# Política de Seguridad — Alacena (Innovatech)

## Principio de funcionamiento local y privacidad

**Alacena** está diseñada para operar **100 % offline**. No envía inventario, fotografías, historial de compras, ubicaciones ni registros de diagnóstico a servidores externos ni a terceros.

* Los respaldos `.alacena` generados por el usuario contienen la base de datos local y las fotografías seleccionadas; el usuario decide cuándo exportarlos y dónde guardarlos.
* El manifiesto principal de Android (`release`) no solicita permiso de conexión a internet (`INTERNET`).

## Protección de credenciales de compilación

* El repositorio público/privado de código **no contiene** certificados `.jks`, contraseñas de firma (`android/key.properties`), claves API ni archivos `.env` con credenciales reales.
* Las plantillas [android/key.properties.example](android/key.properties.example) y [android/local.properties.example](android/local.properties.example) existen únicamente como guía de configuración local.

## Reporte de vulnerabilidades

Si detectas una vulnerabilidad de seguridad, un fallo de validación de respaldos o una posible exposición de datos en Alacena:

1. **No publiques detalles explotables ni credenciales** en incidencias públicas o commits.
2. Envía un informe privado a **innovatech.1801@gmail.com** con:
   * Descripción clara del problema y su impacto potencial.
   * Pasos para reproducirlo y versión afectada (por ejemplo `1.0.0+1`).
   * Registros o capturas saneadas (sin información personal o contraseñas).
3. El equipo de **Innovatech** acusará recibo y coordinará la verificación y corrección antes de publicar cualquier aviso o actualización.
