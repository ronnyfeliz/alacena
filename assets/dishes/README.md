# Platillos: imágenes

Las imágenes se empaquetan localmente como WebP y no se descargan en runtime.
Use un archivo por receta con el UUID estable del JSON:

```text
assets/dishes/10000000-0000-4000-8000-000000000001.webp
```

Edite el campo `image` de esa receta en `assets/data/dishes.json` para que apunte
a `assets/dishes/<id>.webp`. La imagen debe estar recortada para una tarjeta
vertical/horizontal adaptable, con un ancho recomendado de 1200 px y tamaño
comprimido ideal menor de 250 KB. Mantenga una foto propia o con licencia
compatible y documente su procedencia. Si `image` es `null` o el archivo falta,
la pantalla de detalle muestra un marcador de posición.

La versión inicial trae los 40 platillos con `image: null`: todavía no hay fotos
de recetas distribuidas con la app.
