# Recipe content sources and review status

The bundled `assets/data/dishes.json` contains the app's local recipe seed data.
The current dataset does not include per-recipe citations, source permissions,
or editorial review records. Do not describe the recipes as independently
verified or reuse their text outside Alacena until those records are completed.

Before publishing a recipe update, record for each dish:

- Stable dish ID and Spanish title.
- Original source title, author or publisher, and canonical URL.
- Source license or written permission, including attribution text and
  commercial-use conditions.
- Whether the recipe was adapted, independently authored, or drafted with AI
  assistance, and who reviewed it.
- Reviewer and review date for ingredients, Dominican terminology, food safety,
  and every translated step.
- Image source, image license, and required attribution, if an image is added.

Recipe translations must be reviewed by a fluent speaker. Missing translations
continue to fall back to Spanish; machine-translated steps are not presented as
reviewed translations.

## Imported dish images (December 2026)

The following dish photos were imported from the user's local folder
(`Desktop\Android\Alacena`). They are used as visual references inside
Alacena; check each original source's license before redistributing.

- Avena caliente: The Half Jalapeño.
- Mangú con huevo: Pinterest.
- Mangú de plátano maduro: Cookpad.
- Tortilla de plátano maduro: Bing image search result.
- Bollitos de yuca fritos rellenos de queso: Cocina Dominicana.
- Moro de guandules: PetitChef.
- Pescado guisado con coco: YouTube.
- Arroz con maíz: En mi cocina.
- Yuca con cebolla: Cookpad.
- Habichuelas negras guisadas: Bing image search result.
- Pollo al caldero: AI-generated image via ChatGPT (Wix static host).
- Pastelitos dominicanos: Pinterest.
- Habichuelas con dulce: Cocina Dominicana.
- Habas con dulce: Recetas Nestlé.
- Locrio Dominicano, Locrio de res, Locrio de bacalao y Locrio de vegetales: reuse existing Cocina Dominicana locrio photos as visual references (credited per dish in CREDITS.txt).
- Ensalada de aguacate: Recetas en Colombia (photo recovered from the browser cache; the original desktop copy was no longer on disk).

Exact URLs are recorded in `assets/dishes/catalog/CREDITS.txt` and the
original desktop manifest in `assets/dishes/catalog/_sources/credits_desktop.txt`.
