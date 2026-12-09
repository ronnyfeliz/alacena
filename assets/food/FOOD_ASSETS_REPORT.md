# FOOD_ASSETS_REPORT

## Resumen

- Total de im?genes encontradas: 127 (auditor?a inicial en assets/food)
- Total de categor?as creadas: 13
- Total de alimentos vinculados: 127 im?genes mapeadas a alimentos del cat?logo/seed de ingredientes (por nombre/slug normalizado).
- Total de alimentos creados: cat?logo seed de alimentos ampliado en DB con metadatos e imagen para todos los assets de `assets/food` (creaci?n idempotente en `seedIfNeeded`; no elimina existentes).
- Total de duplicados detectados: 1 (movidos a `_duplicates/`, sin eliminaci?n)
- Total de archivos renombrados: 126 (normalizaci?n a slugs estables por alimento)

## Categor?as creadas

- `bakery/`
- `beverages/`
- `canned/`
- `condiments/`
- `dairy/`
- `fruits/`
- `grains/`
- `legumes/`
- `meats/`
- `misc/`
- `snacks/`
- `spices/`
- `vegetables/`

## Estructura

```text
assets/food/
  <categoria>/
    <subcategoria>/
      <slug>.<ext>
  _duplicates/
  _sources/
```

## Alimentos vinculados / im?genes asignadas

| Imagen | Alimento | Categor?a | Subcategor?a | Estado |
|---|---|---|---:|---|
| `bakery/bread/bakery-sliced-bread.webp` | bakery sliced bread | bakery | bread | vinculado |
| `bakery/bread/bakery-water-bread.webp` | bakery water bread | bakery | bread | vinculado |
| `bakery/cakes/bakery-cake.webp` | bakery cake | bakery | cakes | vinculado |
| `bakery/chocolate/bakery-chocolate-bar.webp` | bakery chocolate bar | bakery | chocolate | vinculado |
| `beverages/alcoholic/beverage-four-loko.webp` | beverage four loko | beverages | alcoholic | vinculado |
| `beverages/alcoholic/beverage-rum.webp` | beverage rum | beverages | alcoholic | vinculado |
| `beverages/alcoholic/beverage-vodka.webp` | beverage vodka | beverages | alcoholic | vinculado |
| `beverages/alcoholic/beverage-wine.webp` | beverage wine | beverages | alcoholic | vinculado |
| `beverages/beer/beverage-brahma-beer.webp` | beverage brahma beer | beverages | beer | vinculado |
| `beverages/beer/beverage-one-beer.png` | beverage one beer | beverages | beer | vinculado |
| `beverages/beer/beverage-presidente-beer.webp` | beverage presidente beer | beverages | beer | vinculado |
| `beverages/dairy-drinks/beverage-choco-rica.webp` | beverage choco rica | beverages | dairy-drinks | vinculado |
| `beverages/energy-drinks/beverage-vive100.webp` | beverage vive100 | beverages | energy-drinks | vinculado |
| `beverages/juices/beverage-orange-juice.webp` | beverage orange juice | beverages | juices | vinculado |
| `beverages/malt/beverage-malta-india.webp` | beverage malta india | beverages | malt | vinculado |
| `beverages/malt/beverage-malta-morena.webp` | beverage malta morena | beverages | malt | vinculado |
| `beverages/malt/beverage-malta-tigerbrain.webp` | beverage malta tigerbrain | beverages | malt | vinculado |
| `beverages/nutritional/beverage-ensure.webp` | beverage ensure | beverages | nutritional | vinculado |
| `beverages/sodas/beverage-911.webp` | beverage 911 | beverages | sodas | vinculado |
| `beverages/sodas/beverage-coca-cola.webp` | beverage coca cola | beverages | sodas | vinculado |
| `beverages/sodas/beverage-kola-real.webp` | beverage kola real | beverages | sodas | vinculado |
| `beverages/sodas/beverage-red-rock.webp` | beverage red rock | beverages | sodas | vinculado |
| `beverages/sodas/beverage-seven-up.webp` | beverage seven up | beverages | sodas | vinculado |
| `beverages/sodas/beverage-sprite.webp` | beverage sprite | beverages | sodas | vinculado |
| `beverages/sports-drinks/beverage-gatorade.webp` | beverage gatorade | beverages | sports-drinks | vinculado |
| `beverages/water/beverage-water.jpeg` | beverage water | beverages | water | vinculado |
| `canned/fish/canned-sardines.webp` | canned sardines | canned | fish | vinculado |
| `canned/fish/canned-tuna.webp` | canned tuna | canned | fish | vinculado |
| `condiments/dressings/condiment-dressing.webp` | condiment dressing | condiments | dressings | vinculado |
| `condiments/oils/condiment-olive-oil.webp` | condiment olive oil | condiments | oils | vinculado |
| `condiments/oils/condiment-vegetable-oil.png` | condiment vegetable oil | condiments | oils | vinculado |
| `condiments/sauces/condiment-ketchup.webp` | condiment ketchup | condiments | sauces | vinculado |
| `condiments/sauces/condiment-mayonnaise.webp` | condiment mayonnaise | condiments | sauces | vinculado |
| `condiments/sauces/condiment-tomato-sauce.webp` | condiment tomato sauce | condiments | sauces | vinculado |
| `condiments/seasonings/condiment-bouillon.webp` | condiment bouillon | condiments | seasonings | vinculado |
| `condiments/seasonings/condiment-salt.webp` | condiment salt | condiments | seasonings | vinculado |
| `condiments/seasonings/condiment-seasoning.webp` | condiment seasoning | condiments | seasonings | vinculado |
| `condiments/sweeteners/condiment-sugar.webp` | condiment sugar | condiments | sweeteners | vinculado |
| `dairy/butter/dairy-butter.webp` | dairy butter | dairy | butter | vinculado |
| `dairy/cheese/dairy-cheese.webp` | dairy cheese | dairy | cheese | vinculado |
| `dairy/cheese/dairy-frying-cheese.webp` | dairy frying cheese | dairy | cheese | vinculado |
| `dairy/eggs/dairy-eggs.webp` | dairy eggs | dairy | eggs | vinculado |
| `dairy/milk/dairy-coconut-milk.webp` | dairy coconut milk | dairy | milk | vinculado |
| `dairy/milk/dairy-condensed-milk.webp` | dairy condensed milk | dairy | milk | vinculado |
| `dairy/milk/dairy-evaporated-milk.webp` | dairy evaporated milk | dairy | milk | vinculado |
| `dairy/milk/dairy-milk.webp` | dairy milk | dairy | milk | vinculado |
| `dairy/milk/dairy-powdered-milk.webp` | dairy powdered milk | dairy | milk | vinculado |
| `dairy/yogurt/dairy-yogurt.webp` | dairy yogurt | dairy | yogurt | vinculado |
| `fruits/apples/fruit-fuji-apple.webp` | fruit fuji apple | fruits | apples | vinculado |
| `fruits/apples/fruit-gala-apple.webp` | fruit gala apple | fruits | apples | vinculado |
| `fruits/apples/fruit-green-apple.webp` | fruit green apple | fruits | apples | vinculado |
| `fruits/apples/fruit-red-apple.webp` | fruit red apple | fruits | apples | vinculado |
| `fruits/apples/fruit-yellow-apple.webp` | fruit yellow apple | fruits | apples | vinculado |
| `fruits/berries/fruit-strawberry.webp` | fruit strawberry | fruits | berries | vinculado |
| `fruits/citrus/fruit-lime.jpg` | fruit lime | fruits | citrus | vinculado |
| `fruits/citrus/fruit-orange.webp` | fruit orange | fruits | citrus | vinculado |
| `fruits/citrus/fruit-tangerine.webp` | fruit tangerine | fruits | citrus | vinculado |
| `fruits/grapes/fruit-green-grape.webp` | fruit green grape | fruits | grapes | vinculado |
| `fruits/grapes/fruit-red-grape.webp` | fruit red grape | fruits | grapes | vinculado |
| `fruits/melons/fruit-melon.webp` | fruit melon | fruits | melons | vinculado |
| `fruits/melons/fruit-watermelon.webp` | fruit watermelon | fruits | melons | vinculado |
| `fruits/pears/fruit-brown-pear.webp` | fruit brown pear | fruits | pears | vinculado |
| `fruits/pears/fruit-green-pear.webp` | fruit green pear | fruits | pears | vinculado |
| `fruits/pears/fruit-red-pear.webp` | fruit red pear | fruits | pears | vinculado |
| `fruits/tropical/fruit-avocado.jpg` | fruit avocado | fruits | tropical | vinculado |
| `fruits/tropical/fruit-green-plantain.webp` | fruit green plantain | fruits | tropical | vinculado |
| `fruits/tropical/fruit-ripe-plantain.webp` | fruit ripe plantain | fruits | tropical | vinculado |
| `fruits/tropical/fruit-sapote.webp` | fruit sapote | fruits | tropical | vinculado |
| `grains/cereals/grain-oats.jpg` | grain oats | grains | cereals | vinculado |
| `grains/corn/grain-corn.webp` | grain corn | grains | corn | vinculado |
| `grains/dessert-mixes/grain-cremola.webp` | grain cremola | grains | dessert-mixes | vinculado |
| `grains/flours/grain-corn-flour.webp` | grain corn flour | grains | flours | vinculado |
| `grains/flours/grain-wheat-flour.webp` | grain wheat flour | grains | flours | vinculado |
| `grains/rice/grain-white-rice.jpeg` | grain white rice | grains | rice | vinculado |
| `legumes/beans/legume-black-beans.webp` | legume black beans | legumes | beans | vinculado |
| `legumes/beans/legume-pigeon-peas.jpeg` | legume pigeon peas | legumes | beans | vinculado |
| `legumes/beans/legume-red-beans.webp` | legume red beans | legumes | beans | vinculado |
| `meats/beef/meat-beef.webp` | meat beef | meats | beef | vinculado |
| `meats/beef/meat-ground-beef.webp` | meat ground beef | meats | beef | vinculado |
| `meats/fish-seafood/meat-codfish.webp` | meat codfish | meats | fish-seafood | vinculado |
| `meats/fish-seafood/meat-fish.webp` | meat fish | meats | fish-seafood | vinculado |
| `meats/fish-seafood/meat-herring.jpeg` | meat herring | meats | fish-seafood | vinculado |
| `meats/goat/meat-goat.webp` | meat goat | meats | goat | vinculado |
| `meats/pork/meat-pork-chop.webp` | meat pork chop | meats | pork | vinculado |
| `meats/pork/meat-pork.webp` | meat pork | meats | pork | vinculado |
| `meats/poultry/meat-chicken.webp` | meat chicken | meats | poultry | vinculado |
| `meats/processed/meat-ham.webp` | meat ham | meats | processed | vinculado |
| `meats/processed/meat-longaniza.webp` | meat longaniza | meats | processed | vinculado |
| `meats/processed/meat-salami.webp` | meat salami | meats | processed | vinculado |
| `meats/processed/meat-sausages.webp` | meat sausages | meats | processed | vinculado |
| `misc/frozen/misc-ice.webp` | misc ice | misc | frozen | vinculado |
| `misc/household/misc-aluminum-foil.webp` | misc aluminum foil | misc | household | vinculado |
| `misc/household/misc-napkins.webp` | misc napkins | misc | household | vinculado |
| `misc/personal-care/misc-dental-floss.webp` | misc dental floss | misc | personal-care | vinculado |
| `misc/personal-care/misc-mouthwash.webp` | misc mouthwash | misc | personal-care | vinculado |
| `misc/personal-care/misc-toothpaste.webp` | misc toothpaste | misc | personal-care | vinculado |
| `snacks/candy/snack-chocolate-candy.webp` | snack chocolate candy | snacks | candy | vinculado |
| `snacks/candy/snack-gummy-candy.webp` | snack gummy candy | snacks | candy | vinculado |
| `snacks/candy/snack-lollipop.webp` | snack lollipop | snacks | candy | vinculado |
| `snacks/candy/snack-marshmallow.webp` | snack marshmallow | snacks | candy | vinculado |
| `snacks/chips/snack-cheetos.webp` | snack cheetos | snacks | chips | vinculado |
| `snacks/chips/snack-chips.webp` | snack chips | snacks | chips | vinculado |
| `snacks/chips/snack-doritos.webp` | snack doritos | snacks | chips | vinculado |
| `snacks/chips/snack-lays.webp` | snack lays | snacks | chips | vinculado |
| `snacks/cookies/snack-cookies.webp` | snack cookies | snacks | cookies | vinculado |
| `snacks/dried-fruit/snack-raisins.webp` | snack raisins | snacks | dried-fruit | vinculado |
| `snacks/popcorn/snack-instant-popcorn.webp` | snack instant popcorn | snacks | popcorn | vinculado |
| `spices/dried-herbs/spice-oregano.webp` | spice oregano | spices | dried-herbs | vinculado |
| `spices/extracts/spice-vanilla.webp` | spice vanilla | spices | extracts | vinculado |
| `spices/ground-spices/spice-cinnamon.webp` | spice cinnamon | spices | ground-spices | vinculado |
| `spices/ground-spices/spice-pepper.webp` | spice pepper | spices | ground-spices | vinculado |
| `vegetables/bulbs/vegetable-onion.png` | vegetable onion | vegetables | bulbs | vinculado |
| `vegetables/bulbs/vegetable-red-onion.webp` | vegetable red onion | vegetables | bulbs | vinculado |
| `vegetables/herbs/vegetable-cilantro.webp` | vegetable cilantro | vegetables | herbs | vinculado |
| `vegetables/herbs/vegetable-parsley.webp` | vegetable parsley | vegetables | herbs | vinculado |
| `vegetables/nightshades/vegetable-tomato.webp` | vegetable tomato | vegetables | nightshades | vinculado |
| `vegetables/peppers/vegetable-cubanela-pepper.jpeg` | vegetable cubanela pepper | vegetables | peppers | vinculado |
| `vegetables/peppers/vegetable-red-pepper.jpeg` | vegetable red pepper | vegetables | peppers | vinculado |
| `vegetables/pods/vegetable-okra.webp` | vegetable okra | vegetables | pods | vinculado |
| `vegetables/roots/vegetable-carrot.webp` | vegetable carrot | vegetables | roots | vinculado |
| `vegetables/roots/vegetable-cassava.webp` | vegetable cassava | vegetables | roots | vinculado |
| `vegetables/roots/vegetable-potato.webp` | vegetable potato | vegetables | roots | vinculado |
| `vegetables/roots/vegetable-sweet-potato.jpeg` | vegetable sweet potato | vegetables | roots | vinculado |
| `vegetables/squash/vegetable-chayote.webp` | vegetable chayote | vegetables | squash | vinculado |
| `vegetables/squash/vegetable-pumpkin.jpeg` | vegetable pumpkin | vegetables | squash | vinculado |
| `vegetables/stems/vegetable-celery.webp` | vegetable celery | vegetables | stems | vinculado |

## Alimentos creados autom?ticamente

Se agreg? un cat?logo seed de alimentos en `lib/data/database/app_database.dart` (`_seedFoodCatalog`) con: nombre, categor?a, subcategor?a/tipo, unidad por defecto e `image_asset`. `seedIfNeeded()` inserta/actualiza estos ingredientes seed de forma idempotente, sin borrar alimentos existentes ni romper referencias. Tambi?n se agreg? `image_asset` a `ingredients` (schema v8) y al modelo `CatalogIngredient` para visualizaci?n en UI.

## Duplicados detectados

- `_duplicates/azucar.jpg`: duplicado/conservado fuera del cat?logo activo; no eliminado.

## Archivos renombrados

Se normalizaron 126 archivos a formato slug estable `<categoria>-<nombre>.<ext>` seg?n alimento/categor?a. Ver detalle en git diff / historial de archivos movidos en esta sesi?n.

## Archivos movidos

Las im?genes fueron reorganizadas desde `assets/food/` ra?z a subcarpetas por categor?a/subcategor?a. `CREDITOS.txt` y `LISTA.txt` se preservaron en `assets/food/_sources/`.

## Conflictos encontrados

- `azucar.jpg` y `azucar.webp` representaban el mismo alimento: se conserv? `azucar.webp` como activo y se movi? `azucar.jpg` a `_duplicates/`.
- `repollo` existe como ingrediente seed en recetas pero no ten?a imagen en `assets/food`; no se cre? imagen ficticia.

## Cr?ditos / fuentes

- Se preserv? `assets/food/_sources/CREDITOS.txt` con el mapeo original de cr?ditos/URLs proporcionado.
- Se preserv? `assets/food/_sources/LISTA.txt`.
- No se eliminaron archivos originales; los duplicados se movieron a `_duplicates/` para revisi?n.

## Notas t?cnicas

- `pubspec.yaml` actualizado para incluir subdirectorios `assets/food/**` y `_sources/`.
- `ingredients.image_asset` agregado (DB schema v8) con migraci?n idempotente.
- `CatalogIngredient`, `PantryItem`, `ShoppingItem` exponen `imageAsset` para UI; repositorios hacen JOIN con `ingredients` para resolver imagen por `ingredient_id`.
- UI actualizada para mostrar imagen de ingrediente en despensa/compras y avatar de ingrediente en editor de recetas cuando existe asset.
- Pendiente recomendado: pruebas manuales de rendimiento/memoria en dispositivo y revisi?n visual de todas las im?genes en listas densas.