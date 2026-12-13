# Credits and licences

Nitro-Racers (formerly Nitro Underground) was made at zero cost, using free assets and the pictures and sounds prepared by Stefano. Here is the summary;
the full list, file by file, with author, link, licence and changes, is in
[`assets/LICENSES.md`](assets/LICENSES.md).

## Who made it

- **Idea, direction, game choices and testing:** Stefano Paglierani
- **Code, shaders, tools and builds:** written by Claude (Anthropic) at Stefano's request
- **Engine sounds:** synthesized from scratch with `tools/audio/make_engine_sounds.py` (CC0)
- **Illustration of the old Route 66 menu:** original, drawn in SVG (`tools/art/route66.svg`), used in the menu until v0.16 (removed from the game on 11/12/2026)
- **Pictures of the START page, garage, loading and dealer, garage and dealer icons (v0.17-v0.22.2):** supplied by Stefano Paglierani (see below)
- **Interface pictures and sounds since December 2026:** supplied by Stefano Paglierani: backgrounds for START, garage, dealer,
  workshop and world map, the 14 loading pages, the 14 circuit banners, the NR buttons (`assets/ui/navigation`),
  the tuning icons, the time-of-day choice (`assets/ui/time_of_day`) and the countdown sounds (see below)
- **V3 digital dashboard, "modern American comic" style, visible damage:** drawn in code and shaders within the project

## Asset sources

| Source | What | Licence |
|---|---|---|
| [Poly Haven](https://polyhaven.com) | HDRI skies, asphalt, rock, grass and sand textures; street lamps, rocks, bushes, bags, tables, gas bottles, tyres | CC0 |
| [OpenGameArt](https://opengameart.org) | Kenney (tracks, nature, roads), Quaternius (trees, 2020 version), Yughues (grass, barriers) and others | CC0 |
| [Freesound](https://freesound.org), OpenGameArt | Recordings of crashes, gear changes, tyres, handbrake | CC0 |
| [Sketchfab](https://sketchfab.com) | Trees, chalets, signs, barriers, buildings, palm trees, lighthouse, motel, cacti, rocks; since v0.21 American houses, street furniture, petrol stations, warehouses, light poles | **CC BY 4.0** (attribution required) |
| Sketchfab | All the cars: garage and rivals, police, traffic and, since v0.28, 20 more on trial at the Dealer (DanielZhabotinsky, Lexyc16, TinoD2, ollitei and others) | CC BY 4.0 in the game; no NC car (see below) |
| [Google Fonts](https://fonts.google.com) | Permanent Marker font (Font Diner) for the dealer lettering | Apache 2.0 |
| [Google Fonts](https://fonts.google.com) | Chakra Petch font (Cadson Demak) for the race interface, the dashboard and the menus | SIL OFL 1.1 |

All the Sketchfab authors are credited by name in `assets/LICENSES.md`.

## ⚠️ What could not be used in a game for sale

Today the game is a **prototype and a portfolio piece, with no commercial purpose**. Some assets were
chosen knowingly only for this phase and will have to be **replaced before any
release on the stores**. Stefano decided this on 29 October 2026.

1. **Non-commercial (NC) licences.** Since v0.15 (06/11/2026) **no NC car is in the game**:
   every race car is CC BY 4.0, and on 06/11/2026 the files of the NC cars from earlier versions
   (Charger 1970, Corvette Z06 and 1969, BMW M3 GTR, Supra A80, Camaro ZL1, GMC Sierra, Ford Mondeo
   Police, McLaren 600LT, Porsche 911 GT3, Raptor, RAM, Mustang) were deleted from the repository.
2. **Registered trademarks.** Since v0.15 real-brand cars have invented names and, where
   possible, hidden logos; however recognisable shapes remain, and some logos painted in the textures
   (for example the Zenith Proto). The names, shapes and logos of Nissan, Honda, Mazda, Porsche, BMW, Datsun,
   Lancia, Ford, Oldsmobile, Chevrolet, Land Rover, Jeep, Mercedes-Benz, Toyota and the other manufacturers belong to their respective owners. Using them in a game for sale requires licences
   from the manufacturers, even when the 3D model is CC BY. The 20 cars added to the Dealer in v0.28
   for Stefano's selection have invented names but **logos and lettering still in the models**.
3. **Film references.** The Skyline R34 "Brian" and the Charger "Fast And Furious Edition", inspired
   by famous film cars, were removed from the game and the repository on 06/11/2026.
4. **Uncertain origin.** Judging by the internal file names, some car models seem to have been extracted from
   other video games by whoever uploaded them to Sketchfab. One more reason not to use them beyond the prototype.
5. **Quaternius.** The Quaternius trees in the repository are the version published on OpenGameArt
   in 2020 under CC0. Since 28 August 2026 the new Quaternius packs are no longer CC0:
   they must not be added to the repository without checking the licence again.
6. **Pictures and sounds supplied by Stefano (December 2026).** Backgrounds, banners, loading pages, buttons,
   icons and start sounds were prepared by Stefano: **their origin and rights must be confirmed** before a
   commercial release (if they were generated with artificial intelligence tools, the terms
   of the tool used apply). The loading pages contain signs in Greek, Japanese,
   Hindi and Arabic as well: for Stefano they are environment illustrations, not real directions.
   The same applies to the earlier pictures supplied by Stefano (v0.17-v0.22.2): the waiting page
   (`assets/ui/title.jpg`), the garage seen from the bonnet (`loading_garage.jpg`, from which `loading_door.png`
   and `garage_bg.jpg` were made), the dealer showroom (`dealer_bg.jpg`) and the 18 icons in `assets/ui/icons/`
   (from the "Glossy Racing Garage UI Icon Sheet").

Everything else (CC0 and CC BY) can be used in a game for sale too. For CC BY assets the credits
will also have to appear **in the game's end credits**, which do not exist yet.

## Models of the generated world

`assets/worlds/isola_gara.scn` uses the models listed in [`assets/LICENSES.md`](assets/LICENSES.md),
CC BY 4.0 and CC0: the CC BY ones will have to appear in the end credits like the others.

| Model | Author | Source | Licence | Link |
|---|---|---|---|---|
| Real Bush | marblesstudio | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-62618c3260b142cfb7ef499d75a8d21a |
| Cliffs | bumstrum | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-14fe5023840146179c8515093e88fae0 |
| Oak tree | evolveduk | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-6468dd4d3eb240ef902b9057d9913606 |
| Coniferous Forest Assets Pack | dariiiii | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-240ce9cf0ad3474f809a59f9446e63cd |
| Pine Tree | evolveduk | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-d45218a3fab349e5b1de040f29e7b6f9 |
| Low poly vegetation for games | denoises | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-cdac82eb61ab4d83bf162b4c44b44d6d |
| Trash can | bazz4r | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-3836ff67877248c2a820e6a969984aac |
| Wooden Picnic Table | Ulan Cabanilla | Poly Haven | CC0 | https://polyhaven.com/a/wooden_picnic_table |
| Street light Lamp spotlight - 10MB | ahmagh2e | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-b3534b9033a24f0aad2e1f9527bd4ca8 |
| Jersey Barrier | emran.bayati | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-b52246c9611a42a99a03b425535a0237 |
| Road Barrier | sousinho | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-85b489ac36344ca9af98a78ecffa186f |
| Concrete fence | BlackMike | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-1ca049b5951542f094ef409f74534ae3 |
| Brick Shop Building / Lowpoly | Fridqeir | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-548d4a0e62b54efcab4483fb6d0c3611 |
| LP Americans House Mobile | spaceparmesan | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-bdd2465e5ff54fe09701cd55b9543b25 |
| Suburban shabby house low poly | simlion | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-f4678340de204c829e79a01f216e1be0 |
| Old Wooden House | rescue3d | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-5dcfdaa520814efa931275563ffb7391 |
| Barn with mini-shop (old age) | Dorin.Stoica | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-5e59322d38d445ada354967ef5932abf |
| Small Brick House | jimbogies | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-c9ef0a360eff405682015c8813eee41d |
| The gas pump | ivanjirons0708 | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-47e11796eae3458e955c0809bfcf47cf |
| Building / Container / Metal | yadrogames | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-36380c606bae46848237e9bbe073fa3b |
| Small Warehouse | WardsterSAW | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-c7f4c017c20943cb9e9e559822a5c402 |
| Stack Of Bricks (Game Ready / 2K PBR) | meerschaumdigital | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-1a9092ab6cb243d990fddad116f04825 |
| Old rubbish Skip | sousinho | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-2f9aa03ede3a46a0888e76fed382667f |
| Modular containers and barrells pack game ready | abbasyounis214 | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-542b68aa56ee44f49c8860fdf158f831 |
| Post Apocalytpic style Container | sousinho | Sketchfab | CC BY 4.0 | https://sketchfab.com/3d-models/none-363b36fdbae940a7bee619e17da4803a |
| Propane Tank | Slinc | Poly Haven | CC0 | https://polyhaven.com/a/propane_tank |
| Old Tyre | MP | Poly Haven | CC0 | https://polyhaven.com/a/old_tyre |

The big island (`assets/worlds/isola_x5/`) has its own list in
[`assets/worlds/isola_x5/credits.md`](assets/worlds/isola_x5/credits.md).

## Rules for new assets

- Every new file in `assets/` must be recorded in `assets/LICENSES.md` in the same commit:
  source, author, link, licence at the date of download, changes.
- Prefer CC0 and CC BY. An NC or real-brand asset is added only if Stefano asks for it,
  and must be flagged here in the section "What could not be used".
- The big files of the working library (models not yet used, original zips) stay
  in the project folder, outside the repository.

## The code

The code does not have an open-source licence yet: all rights are reserved to the author.
It can be read and studied here on GitHub, but not reused without permission.
