# Historial de cambios — Alacena

Todos los cambios documentados corresponden a implementaciones y verificaciones reales en el código del proyecto.

## [1.0.0+1] - 2026-12-08

### Características principales
* Lanzamiento inicial completo de **Alacena** para Android desarrollado por **Innovatech** (`net.innovatech.alacena`).
* **Gestión de despensa:** CRUD completo, validación de unidades/cantidades, fechas de vencimiento, ubicación, notas, marcado de artículos como agotados (`quantity = 0`) con filtro dedicado e historial de movimientos.
* **Registro rápido optimizado:** pantalla compartida `QuickCatalogScreen` con cambio fluido entre **Despensa** y **Compras**, filtros por estado/categoría/fotografía y búsqueda por nombre o alias.
* **Lista de compras e historial:** marcado transaccional de artículos comprados hacia la despensa, reversión segura de compras y exportación de historial en formatos **JSON** y **TXT**.
* **Básicos asumidos:** clasificación determinista de ingredientes por categorías de cocina (`FoodCategorizer`).
* **Catálogo de platillos y recetas:** base local con 326 platillos, sugerencias por ingredientes disponibles (*Ideal* y *Aleatorio*), variantes agrupadas y editor de recetas personalizadas.
* **Catálogo de alimentos ampliado:** 235 alimentos localizados en 22 idiomas incluyendo la incorporación de **Jalea** (`condimentos`), su fotografía con atribución abierta en `CREDITOS.txt` y sus traducciones completas.
* **Electrodomésticos de cocina:** gestión en *Completa Tu Cocina* y *Mis equipos* para 19 electrodomésticos con campos opcionales de marca, precio y tiempo de uso.
* **Centro de notificaciones inteligentes y alertas Android:** avisos locales de vencimiento, agotados, stock bajo, hábitos y backups; marcado individual (`Marcar como leída`) y masivo (`Marcar todas como leídas`) con persistencia local y contador de no leídas sincronizado.
* **Respaldos locales `.alacena`:** exportación e importación ZIP con verificación SHA-256, validación de esquema (`PRAGMA integrity_check`) y programación automática con `WorkManager`.
* **Sonidos globales e identidad visual:** 7 efectos de audio configurables, tema Material 3 claro/oscuro, pantallas legales y de créditos de **Innovatech**, tarjeta de versión/compilación en *Acerca de Alacena* e internacionalización completa en **22 idiomas**.
