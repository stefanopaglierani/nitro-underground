# Asset licence register

Every file in `assets/` must appear here, with source, author, licence at the date of download and changes made.

All the first assets came from [Poly Haven](https://polyhaven.com) and are **CC0 1.0** (public domain): free commercial use, free changes, attribution not required (we give it anyway, out of fairness). Licence checked at https://polyhaven.com/license on 2026-10-28.

## HDRI (removed from the repository on 08/11/2026)

The Poly Haven HDRI skies (CC0: Modern Evening Street, Cobblestone Street Night, Modern Buildings Night, Dresden Station Night, Kloofendal 48d Partly Cloudy Pure Sky) were no longer used by the game, which draws the sky with the `comic_sky` and `night_sky` shaders, and were already excluded from the APK. They were removed to lighten the repository; they can still be downloaded from Poly Haven if they are needed.

## PBR textures — `assets/materials/`

Each folder contains colour (`diff`), OpenGL normal (`nor_gl`) and ARM (occlusion, roughness, metal). The `.tres` files are Godot materials created by us that use these textures.

| Folder | Asset | Author | Link | Licence | Download | Used by |
|---|---|---|---|---|---|---|
| `asphalt_02/` | Asphalt 02 | Rob Tuytel | https://polyhaven.com/a/asphalt_02 | CC0 1.0 | 2026-10-28 | road_asphalt.tres, road_asphalt_wet.tres |
| `clean_asphalt/` | Clean Asphalt | Dimitrios Savva | https://polyhaven.com/a/clean_asphalt | CC0 1.0 | 2026-10-28 | road_asphalt_clean.tres |
| `asphalt_pit_lane/` | Asphalt Pit Lane | Dimitrios Savva | https://polyhaven.com/a/asphalt_pit_lane | CC0 1.0 | 2026-10-28 | pit_lane.tres |
| `brushed_concrete/` | Brushed Concrete | Dario Barresi, Dimitrios Savva | https://polyhaven.com/a/brushed_concrete | CC0 1.0 | 2026-10-28 | sidewalk_concrete.tres |
| `checkered_pavement_tiles/` | Checkered Pavement Tiles | Amal Kumar | https://polyhaven.com/a/checkered_pavement_tiles | CC0 1.0 | 2026-10-28 | sidewalk_tiles.tres |
| `brick_wall_10/` | Brick Wall 10 | Dimitrios Savva | https://polyhaven.com/a/brick_wall_10 | CC0 1.0 | 2026-10-28 | wall_brick.tres |
| `box_profile_metal_sheet/` | Box Profile Metal Sheet | Amal Kumar | https://polyhaven.com/a/box_profile_metal_sheet | CC0 1.0 | 2026-10-28 | wall_metal_sheet.tres |

Changes: none to the image files (1K resolution). `road_asphalt_wet.tres` darkens the colour and lowers the roughness to simulate wet asphalt.

## 3D models (street objects) — `assets/props/`

glTF 2.0 format (`.gltf` + `.bin` + 1K textures), imported directly by Godot.

| Folder | Asset | Author | Triangles | Link | Licence | Download | Changes |
|---|---|---|---|---|---|---|---|
| `street_lamp_02/` | Street Lamp 02 | Josh Dean | 20,338 | https://polyhaven.com/a/street_lamp_02 | CC0 1.0 | 2026-10-28 | None |
| `security_light/` | Security Light | Maximilian Schuster | 4,668 | https://polyhaven.com/a/security_light | CC0 1.0 | 2026-10-28 | None |
| `utility_box_01/` | Utility Box 01 | James Ray Cock | 4,404 | https://polyhaven.com/a/utility_box_01 | CC0 1.0 | 2026-10-28 | None |
| `utility_box_02/` | Utility Box 02 | James Ray Cock | 6,268 | https://polyhaven.com/a/utility_box_02 | CC0 1.0 | 2026-10-28 | None |
| `barrel_03/` | Barrel 03 | Serhii Khromov | 1,473 | https://polyhaven.com/a/barrel_03 | CC0 1.0 | 2026-10-28 | None |
| `concrete_road_barrier_02/` | Concrete Road Barrier 02 | Amal Kumar | 42,578 | https://polyhaven.com/a/concrete_road_barrier_02 | CC0 1.0 | 2026-10-28 | None |
| `covered_car/` | Covered Car | MP | 12,592 | https://polyhaven.com/a/covered_car | CC0 1.0 | 2026-10-28 | None |
| `wooden_crate_02/` | Wooden Crate 02 | James Ray Cock. Jurita Burger | 5,176 | https://polyhaven.com/a/wooden_crate_02 | CC0 1.0 | 2026-10-28 | None |
| `plastic_crate_02/` | Plastic Crate 02 | Fabi_G | 5,840 | https://polyhaven.com/a/plastic_crate_02 | CC0 1.0 | 2026-10-28 | None |

Note: `street_lamp_02` (20 thousand triangles) and `concrete_road_barrier_02` (42 thousand) are heavy for a phone if repeated many times; before mass use they will have to be simplified (LOD or polygon reduction) and the change noted here.

## KayKit City Builder Bits 1.0 (removed in v0.14)

The KayKit pack (CC0, Kay Lousberg) only provided the spare low-poly cars: it was removed from the repository on 05/11/2026 together with the other low-poly cars.

## Mountain road (Poly Haven)

| File and use | Type | Asset | Author | Link | Licence | Download | Changes |
|---|---|---|---|---|---|---|---|
| `assets/materials/aerial_grass_rock/`, terrain grass (tinted greener in the shader) | 1K texture | Aerial Grass Rock | Rob Tuytel | https://polyhaven.com/a/aerial_grass_rock | CC0 1.0 | 2026-10-29 | None |
| `assets/materials/aerial_beach_01/`, beach sand (Coast circuit) | 1K texture | Aerial Beach 01 | Rob Tuytel | https://polyhaven.com/a/aerial_beach_01 | CC0 1.0 | 2026-10-30 | None |
| `assets/materials/rocky_terrain_02/`, terrain near the road | 1K texture | Rocky Terrain 02 | Amal Kumar | https://polyhaven.com/a/rocky_terrain_02 | CC0 1.0 | 2026-10-29 | None |
| `assets/materials/rock_face/`, rock walls | 1K texture | Rock Face | Greg Zaal, Dario Barresi | https://polyhaven.com/a/rock_face | CC0 1.0 | 2026-10-29 | None |
| `assets/props/rock_09/`, roadside boulders | glTF model | Rock 09 | Jenelle van Heerden | https://polyhaven.com/a/rock_09 | CC0 1.0 | 2026-10-29 | None |
| `assets/props/moon_rock_02/`, roadside boulders | glTF model | Moon Rock 02 | Rico Cilliers, Greg Zaal, Jenelle van Heerden | https://polyhaven.com/a/moon_rock_02 | CC0 1.0 | 2026-10-29 | None |
| `assets/props/rock_face_01/`, roadside rock | glTF model | Rock Face 01 | Dario Barresi | https://polyhaven.com/a/rock_face_01 | CC0 1.0 | 2026-10-29 | None |

The mountain's pines, guardrails and road are generated by code (`scripts/mountain.gd`), they are not external assets. `clean_asphalt` (already recorded above) is also used for the verges.

## Model library from OpenGameArt (removed from the repository on 08/11/2026)

Downloaded on 2026-10-29 from https://opengameart.org (domain opened by Stefano). Every pack is marked **CC0** on its OpenGameArt page (checked page by page at download). Until 08/11/2026 they were in `assets/library/` (104 MB, with `.gdignore`, never in the APK). At Stefano's decision the folder was removed from the repository, as is already done with the library of new models, which lives outside the repository: the two models already taken (table below) stay in the game. The lists below remain as a record of provenance; the packs can be downloaded again from the pages given.

Changes common to all the packs: only the formats Godot reads were kept (glTF/GLB, FBX, OBJ). The `.blend` files, the `.url`/`.html` links and duplicates in other formats were removed. The preview images were reduced to 960 px JPG. The `.tga` textures were converted to PNG (the diffuse and specular maps of the Yughues barriers to JPG), and the `.mtl` files were updated accordingly.


| Folder | Contents | Author | Page | Licence |
|---|---|---|---|---|
| `kenney_racing_kit/` | 71 glTF track pieces (straights, bends, barriers, tyres, flags, grandstands, race cars) | Kenney | https://opengameart.org/content/racing-kit | CC0 (`License.txt`) |
| `kenney_city_kit_roads/` | 95 GLB pieces of roads, junctions, bridges, road signs, street lamps | Kenney | https://opengameart.org/content/city-kit-roads | CC0 (`License.txt`) |
| `kenney_nature_kit/` | 329 glTF nature models (trees, pines, rocks, bushes, grass, paths, fences) | Kenney | https://opengameart.org/content/nature-kit | CC0 (`License.txt`) |
| `quaternius_textured_trees/` | 45 textured FBX trees (pines, birches, maples, dead trees) | Quaternius | https://opengameart.org/content/lowpoly-textured-trees | CC0 (version published on OpenGameArt in 2020, before Quaternius changed licence) |
| `emaceart_meadows/` | 276 meadow GLBs: grass, flowers, bushes, stones, trees | EmacEArt | https://opengameart.org/content/free-remastered-free-mid-poly-meadows | CC0 |
| `yughues_grass/` | Realistic grass tufts with alpha textures, one subfolder per pack | Yughues (Nobiax) | https://opengameart.org/content/grass-pack-01 , -02 , -03 | CC0 (`readme.txt`; the author asks, without obligation, for a link to the result) |
| `yughues_concrete_barriers/` | 5 realistic textured FBX/OBJ concrete barriers | Yughues (Nobiax) | https://opengameart.org/content/concrete-barriers | CC0 (`readme.txt`) |
| `calinou_concrete_barrier/` | Textured OBJ concrete barrier | Calinou | https://opengameart.org/content/concrete-barrier | CC0 |
| `lucianpavel_concrete_barrier/` | FBX concrete barrier (no textures) | Lucian Pavel | https://opengameart.org/content/concrete-barrier-pbrunity-unreal | CC0 |
| `calinou_traffic_cone/` | Textured OBJ traffic cone | Calinou | https://opengameart.org/content/traffic-cone-0 | CC0 |
| `milkandbanana_traffic_road/` | 132 GLBs: cones, barricades, road blocks, manholes, street lamps, hydrants | MilkAndBanana | https://opengameart.org/content/traffic-road-assets | CC0 (`License.txt`) |
| `hernandack_steel_fence/` | Modular steel and concrete OBJ fence | hernandack | https://opengameart.org/content/low-poly-steel-fence-with-concrete-modular | CC0 |
| `eracoon_landscape_v1/`, `eracoon_landscape_v2/` | 86 landscape OBJs (rocks, trees, grass, bushes) | eracoon | https://opengameart.org/content/landscape-asset-v1 , https://opengameart.org/content/landscape-asset-v2 | CC0 (`license.txt`) |
| `elnineo_racing_circuit/` | A complete textured FBX circuit | elnineo | https://opengameart.org/content/racing-circuit | CC0 |
| `fsp_modular_racetrack/` | 20 OBJ track pieces | Keith at Fertile Soil Productions | https://opengameart.org/content/modular-racetrack-3d-models | CC0 |

On 05/11/2026 (v0.14) all the low-poly cars were removed from the library (Kenney Car Kit, rgsdev, Alexander123, mabaci, GGBotNet, byzmod3d, Lyricsz, all CC0): the game only uses detailed cars.

Notes: they are almost all low-poly or "mid-poly" models, not realistic. Not downloaded because too heavy for a phone: Yughues' photogrammetry rocks (120–165 MB each) and the Mossy Rock Environment Pack (237 MB); they are CC0 anyway and can be taken if needed. Not downloaded because it only exists in `.blend` format (there is no Blender here to convert it): Spruce Deforestation Models (firs, CC0).

### Library models used in the game (v0.4)

| File and use | Taken from | Changes |
|---|---|---|
| `assets/props/trees/*.fbx` and textures, the mountain's pines and birches | `library/quaternius_textured_trees/` (Quaternius, CC0 on OpenGameArt) | Only Pine_1, 2, 3, 5 and Birch_1, 3. In the game: enlarged 1.7 to 2.7 times and leaves darkened |
| `assets/props/grass/grass_01.png`, `grass_02.png`, `grass_04.png`, roadside grass tufts | `library/yughues_grass/` (Yughues, CC0) | Only the diffuse texture with alpha, renamed. In the game: two crossed quads, greener colour |

## Cars removed from the repository (06/11/2026)

At Stefano's request, with v0.15 the files of every car that could not be sold or that the game no longer uses were deleted from the repository: the whole `assets/cars_sketchfab/` folder (McLaren 600LT, Porsche 911 GT3, Skyline R34 "Brian", Ford F-150 Raptor R, RAM 1500 TRX, Charger 1970, Corvette Z06, BMW M3 GTR, Supra A80, Mercedes W203, Ford Mondeo Police, Mustang GT 2013 and the Sketchfab cars of v0.6) and, from traffic, Corvette 1969, Camaro 2012, Camaro ZL1, GMC Sierra and Mercedes 190E. They remain in the git history and in the folder on Stefano's PC. The rgsdev, Kenney and KayKit low-poly cars (CC0) had already been removed on 05/11/2026.

## Car audio — `assets/audio/`

Used by `scripts/car_audio.gd`. The same set of sounds for every car.

### Sounds generated by us (CC0)

Created from scratch with `tools/audio/make_engine_sounds.py` (no external samples), so released as CC0 like the rest of the audio code.

| File | What it is |
|---|---|
| `engine_on_*.wav`, `engine_off_*.wav` | V8 engine at 1000, 2000, 3200, 4500, 6000 and 7600 rpm, on throttle (on) and off throttle (off). Seamless loops. |
| `wind.wav` | Wind and rolling noise, rises with speed |
| `nitro_loop.wav` | Nitro hiss |
| `blowoff.wav` | The turbo valve's "pssh" when you lift off or change gear |
| `pop_0..2.wav` | Exhaust crackles on lift-off |
| `starter.wav` | Starter motor |

### Downloaded recordings

All **CC0 1.0**, licence checked on each sound's page on 2026-10-30. From Freesound we used the high-quality MP3 preview (same sound, same licence). Cuts made with `tools/audio/slice_recordings.py`: trimming, mono 32 kHz, normalisation, fades.

| File | Original sound | Author | Link | Licence | Changes |
|---|---|---|---|---|---|
| `crash_heavy.wav` | Car Crash | squareal | https://freesound.org/people/squareal/sounds/237375/ | CC0 1.0 | Cut 0.37–3.6 s |
| `crash_medium.wav` | Hood Impact | LPA134 | https://freesound.org/people/LPA134/sounds/329516/ | CC0 1.0 | Cut 0.13–2.0 s |
| `land_thud.wav` | Hood Impact | LPA134 | https://freesound.org/people/LPA134/sounds/329516/ | CC0 1.0 | 0.13–0.9 s, filtered below 700 Hz (landing thud) |
| `crash_metal.wav` | Metal Hit 2 | dslrguide | https://freesound.org/people/dslrguide/sounds/321482/ | CC0 1.0 | Cut 0.13–1.3 s |
| `crash_light.wav` | Fast Collision | qubodup | https://freesound.org/people/qubodup/sounds/332056/ | CC0 1.0 | Normalised |
| `gear_1.wav`, `gear_2.wav` | Elantra Gear Shift | mrmccormack | https://freesound.org/people/mrmccormack/sounds/116598/ | CC0 1.0 | Two gear changes cut out |
| `tyre_squeal.wav` | Chrysler LHS tire squeal 03 | audible-edge | https://freesound.org/people/audible-edge/sounds/71738/ | CC0 1.0 | 8.3–9.35 s, made into a loop |
| `handbrake.wav` | Car Parking Brake (Car Sound Effects Pack) | ggbotnet | https://opengameart.org/content/car-sound-effects-pack-low-quality | CC0 1.0 | Normalised |

### Traffic since v0.14 (05/11/2026) — `assets/cars_traffic/`

Downloaded by hand by Stefano from Sketchfab (the "Auto-scaricate" folder on his PC), all **CC BY 4.0**. Files not changed; in the game they are prepared by `tools/bake_cars.gd` into `assets/cars_baked/` and the textures are compressed to 512 px. They are real brands with invented names in the game (Cruiser '67, Kraft Berlina '98).

| File | Use | Model | Author | Licence | Page |
|---|---|---|---|---|---|
| `cars_traffic/impala_1967.glb` | traffic | Chevrolet Impala 1967 | Eques_inferno | CC BY 4.0 | https://sketchfab.com/3d-models/chevrolet-impala-1967-bce35ef0c10d41fdb3f7d8c4225144d2 |
| `cars_traffic/bmw_e46.glb` | traffic | Low Poly Car - BMW E46 1998 | ROH3D | CC BY 4.0 | https://sketchfab.com/3d-models/low-poly-car-bmw-e46-1998-d9bfd8126e754164b48ded833c017bbf |

Tropical Race, 04/12/2026 (Stefano: "remove everything to do with the police"): police chases and police cars removed from the game. The models (Police car by jeandiz, Illinois '90 and Negotiator '80 by DanielZhabotinsky, Crown Victoria by haoliu95), the prepared versions in `cars_baked/` and `audio/siren.wav` were moved to `NitroUnderground/DA-ELIMINARE/Tropical-Race-polizia-0412`.

### Sellable cars of v0.15 (06/11/2026) — `assets/cars_cc/`

At Stefano's request the game only uses cars that could be sold: all **CC BY 4.0**, downloaded from Sketchfab on 06/11/2026 (list in `/mnt/project-files/nitro-underground/assets-auto/vendibili/CREDITI.md` and in the "Auto-scaricate" folder on his PC). Commercial use allowed with credit to the author.
Real-brand cars have an **invented name** in the game and, where the logo is a separate piece of the model, the logo is hidden by the catalogue (`"hide"` in `scripts/car_catalog.gd`). Logos painted inside the textures and the recognisable shape of the bodies remain: they must be checked before any sale.
In the game every car is prepared by `tools/bake_cars.gd` into `assets/cars_baked/` (turned, scaled, welded, lightened). Compressed textures, 1024 px (512 for traffic).
Downloaded but not used: Muscle Car Concept (ViktorKom; the model has open doors and hood) and Mazda RX-7 FD (Lexyc16; the model has a wrong pose in the file): they are not in the repository.

| File | Name in the game | Original model | Author | Page | Brand and changes |
|---|---|---|---|---|---|
| `phoenix_455_71.glb` | Phoenix 455 | Phoenix 455 '71 - Low poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/phoenix-455-71-low-poly-model-955edc733c6d44fabc0ad7c246a15896 | invented |
| `tiara_gt_83_tuned.glb` | Tiara GT '83 Tuned | Tiara GT '83 Tuned - Low poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/tiara-gt-83-tuned-low-poly-model-59a0eaaa2af144b2956957e7032d0221 | invented |
| `saba_v12_95.glb` | Saba V12 '95 | Saba V12 '95 - Low poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/saba-v12-95-low-poly-model-3ab977050c334c13b6abb5de078b4957 | invented |
| `goblin_v12.glb` | Goblin V12 | Fictional supercar - V12 Goblin | ollitei | https://sketchfab.com/3d-models/fictional-supercar-v12-goblin-0a20e49ad5774d778567cb5c3f345786 | invented |
| `skyline_r34_gtr.glb` | Kaze R-34 | Nissan Skyline R34 GT-R | Lexyc16 | https://sketchfab.com/3d-models/nissan-skyline-r34-gt-r-ff8fb2251dfa4bb9979e7022c5a6666c | Nissan |
| `nsx_1990.glb` | Nova SX '90 | Honda NSX 1990 | Lexyc16 | https://sketchfab.com/3d-models/honda-nsx-1990-1cc15628a00a4739a6b6c01128927c8d | Honda; plates hidden |
| `silvia_s13.glb` | Shiro 13 | 1992 Nissan Silvia S13 | lstance | https://sketchfab.com/3d-models/1992-nissan-silvia-s13-6fa8f1948f954e3b980b5e96f203815a | Nissan; rear lettering and badge hidden |
| `silvia_s14.glb` | Shiro 14 | Nissan 200SX Silvia S14 | Lexyc16 | https://sketchfab.com/3d-models/nissan-200sx-silvia-s14-f2a917a924734a89a020e7f970e55e7c | Nissan |
| `miata_na.glb` | Petalo Roadster | Mazda Miata MX-5 NA | Lexyc16 | https://sketchfab.com/3d-models/mazda-miata-mx-5-na-d51fcd44b74f4daf8012c41e0400c041 | Mazda; the backdrop panel that lifted it hidden (v0.16) |
| `nissan_z_proto.glb` | Zenith Proto | Nissan Z Proto | Lexyc16 | https://sketchfab.com/3d-models/nissan-z-proto-db9a5f7ae9d84a0fb01cac96afe3e69c | Nissan; badges still painted in the texture |
| `porsche_930.glb` | Falco Turbo '75 | Porsche 911 (930) Turbo 1975 | Lexyc16 | https://sketchfab.com/3d-models/porsche-911-930-turbo-1975-de1ffd344c41481892511f7fd332c136 | Porsche |
| `bmw_m3_e30.glb` | Kraft Sport '87 | [FREE] BMW M3 E30 | TinoD2 | https://sketchfab.com/3d-models/free-bmw-m3-e30-ac3c7013434e403e8faff87948caf422 | BMW; badges and brake logos hidden |
| `datsun_280z.glb` | Sakura GT '78 | [FREE] Datsun 280Z | TinoD2 | https://sketchfab.com/3d-models/free-datsun-280z-0789ab2ece9442de94b3c41595e0ecbd | Datsun |
| `delta_integrale.glb` | Sterrato Evo | FREE Lancia Delta HF Integrale evo 2 | begemot.988888 | https://sketchfab.com/3d-models/free-lancia-delta-hf-integrale-evo-2-85614131e0dc4613a948472aaa935fc7 | Lancia; badge hidden, sponsor stickers still in the texture |
| `carter_98.glb` | Carter '98 (traffic) | Carter '98 - Low Poly Model | DanielZhabotinsky | https://sketchfab.com/3d-models/carter-98-low-poly-model-3af773617c7f481da2ba5d307412ce35 | invented |
| `conquer_89_pickup.glb` | Conquer '89 Pickup (traffic) | Conquer '89 Pickup - Low poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/conquer-89-pickup-low-poly-model-6c48c94be8974dc7a5932f697c0ba68f | invented |
| `cutlass_71.glb` | Monarch '71 (traffic) | Oldsmobile Cutlass Supreme Sedan '71 | barbo-autos | https://sketchfab.com/3d-models/oldsmobile-cutlass-supreme-sedan-71-78f76d386a4341b0b71745bdc50fd5ab | Oldsmobile; badges hidden |
| `ace_11.glb` | Ace '11 (traffic) | Ace '11 - Low Poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/ace-11-low-poly-model-055ff8a21b8d4d279debca089e2fafcd | invented |
| `sigil_07.glb` | Sigil '07 (traffic) | Sigil '07 - Low poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/sigil-07-low-poly-model-22abe5284d4c4b55920b8462eb24a8c1 | invented; badges hidden |
| `shvan_92.glb` | Shvan '92 ambulance (traffic) | Shvan '92 Ambulance - Low Poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/shvan-92-ambulance-low-poly-model-2856dd3c61f940909dced9a5c0379484 | invented |
| `lightbody_90_tow.glb` | Lightbody '90 tow truck (traffic) | Lightbody '90 MD Tow Truck - Low poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/lightbody-90-md-tow-truck-low-poly-model-5cba208001c64e8ea164f89e4dde91e7 | invented |
| `lct_3000_07.glb` | LCT 3000 '07 (traffic) | LCT 3000 '07- Low poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/lct-3000-07-low-poly-model-3be03b6a43aa41898c9ca806b8787052 | invented |
| `town_bus.glb` | City bus (traffic) | Generic Town Bus | own.guest | https://sketchfab.com/3d-models/generic-town-bus-14fe03d792914d51b6c6250b393c44fd | invented; lightened from 55 to 25 thousand triangles |

### Cars on trial at the Dealer in v0.28 (22/11/2026) — only `assets/cars_baked/`

Stefano: "in the Dealer let me find ALL the cars available for the project, so I can make a selection". They are the other
20 cars in the `Asset-3D\Auto` folder on his PC, all **CC BY 4.0** (author, licence and page read from the data inside each .glb).
Only the **prepared version** made by `tools/bake_cars.gd` (`assets/cars_baked/<id>.res`) is in the repository; the originals stay
in `Asset-3D\Auto` and, to prepare them again, they must be copied into `assets/cars_new/` (the .glb files are ignored by git and excluded from the build).
**Tropical Race, 04/12/2026:** the prepared versions read the textures extracted from the .glb files (`assets/cars_new/<file>_N.png`), which were not in the
repository before: that is why 10 cars did not load. Now those textures are in the repository and in the build (compressed, 1024 px).
Removed at Stefano's request ("to be deleted without mercy"): Muscle Concept, Rotore FD, Bokaroo '67, El Alamo '78, Rancher '50 Custom,
Lightbody Lifted '85, Land Explorer, Militare M10 '86, Steppa 4x4 and Trail 4x4 (traffic jeep): prepared files moved to
`NitroUnderground/DA-ELIMINARE/Tropical-Race-auto-0412`.
The paint masks `cars_traffic/bmw_e46_vernice.png` and `cars_traffic/impala_1967_vernice.png` (04/12/2026) were derived by Claude
from those models' textures (same CC BY 4.0 licence and same authors).

Shortly afterwards (Stefano: "delete without restraint") Pickup Hilo, Rancher '80 Lifted, Sakura 4x4, Stella G, Off-Road Racer,
Buggy Dune, Jump Buggy and Ranger 90 (traffic Defender) were removed too: files in `NitroUnderground/DA-ELIMINARE/Tropical-Race-auto-0412-bis`.
The real-brand cars have an **invented name**, but the model's logos and lettering **have not been removed yet**: before
keeping them (and in any case before a sale) they must be checked. Muscle Car Concept has open doors and hood in the file and the RX-7 a
wrong pose (see above): they are at the Dealer as they are, for the selection.

| Original file | Name in the game (id) | Original model | Author | Page | Brand |
|---|---|---|---|---|---|
| `2000_mercedes_c-class_w203.glb` | Stella C '00 (`stella_c00`) | 2000 Mercedes C-class W203 | RES1N | https://sketchfab.com/3d-models/2000-mercedes-c-class-w203-6cf3d6203793450ba9e6a572fc164c77 | Mercedes-Benz; no textures |
| `2012_chevrolet_camaro_zl1.glb` | Corsaro ZL '12 (`corsaro_zl`) | 2012 Chevrolet Camaro ZL1 | Ddiaz Design | https://sketchfab.com/3d-models/2012-chevrolet-camaro-zl1-cf2c1a032fa14828b94176ad526821f3 | Chevrolet |
| `chevrolet_c10_pickup_1963.glb` | Pickup C10 '63 (`pickup_63`) | Low Poly Car - Chevrolet C10 Pickup 1963 | tedpermana | https://sketchfab.com/3d-models/low-poly-car-chevrolet-c10-pickup-1963-679354c151984747bb74310ec5af8995 | Chevrolet; in centimetres, rescaled |
| `mercedes_190e_evo_1982_3d_model_free.glb` | Stella 190 Evo (`stella_190`) | Mercedes 190E EVO 1982 3D Model Free | Betier Models | https://sketchfab.com/3d-models/mercedes-190e-evo-1982-3d-model-free-15e5576f4b724f2db357165caed3492b | Mercedes-Benz |

## Realistic landscape (Sketchfab, CC-BY 4.0) — `assets/scenery/`

Models downloaded on 2026-10-30 in glTF format through the Sketchfab API. Licence **CC Attribution 4.0** (commercial use allowed, attribution required: the credits below must also appear in the game's end credits). Changes common to all: textures reduced to 1024 px; the game converts the leaves to alpha scissor and tints them (scripts/scenery.gd).

| Folder | Model | Author | Link | Changes |
|---|---|---|---|---|
| `pine/` | Pine Tree [Game-ready] | Wenedi | https://sketchfab.com/3d-models/pine-tree-game-ready-dc3fbd9205cf4027a4455d1f415e0478 | Transparent leaf edges filled with green (no white halo) |
| `spruce/` | Spruce tree | Georgeous (intice184) | https://sketchfab.com/3d-models/spruce-tree-7a5db417827244d98827459bce0cc944 | As above |
| `scots_pine/` | Pine Tree | evolveduk | https://sketchfab.com/3d-models/pine-tree-d45218a3fab349e5b1de040f29e7b6f9 | As above |
| `pine_scan/` | Pine tree 01 | POLYSCAN (POLYSCAN3D) | https://sketchfab.com/3d-models/pine-tree-01-ba7c8f8e1cb549b3a3a30f1221386c8c | As above |
| `alpine_chalet/` | Alpine Chalet house | Gerhald | https://sketchfab.com/3d-models/alpine-chalet-house-2ac40506a2d74e60be6e9df6657a6367 | None |
| `traffic_cone/` | Traffic cone (Game ready) | PT34 | https://sketchfab.com/3d-models/traffic-cone-game-ready-8cdac192abd044988c314eeb6377a3a0 | None (not used yet: the cones come from the barrier pack) |
| `street_signs/` | Worn street signs | Nicolai Kilstrup (nkilstrup) | https://sketchfab.com/3d-models/worn-street-signs-e8a1cfe8e0254e4e8b9edaf96c23e259 | None |
| `barriers/` | Barrier & Traffic Cone Pack | Sabri Ayeş (sabriayes) | https://sketchfab.com/3d-models/barrier-traffic-cone-pack-23c4dfca76a24bf0b21894847867af2a | None |

## v0.11 environments (Sketchfab, CC-BY 4.0) — `assets/scenery/*.glb`

Downloaded on 2026-10-31 in GLB format through the Sketchfab API, not changed. Licence **CC Attribution 4.0**: credits to be shown in the end credits too if the game is published. File prefix = the circuit that uses them (`city_` Night City, `coast_` Coast, `desert_` Desert). The city shows them at night with a material that lights the windows (`shaders/city_facade.gdshader`).

| File | Model | Author | Page |
|---|---|---|---|
| `city_downtown_set.glb` | Downtown Buildings Set - Low Poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/downtown-buildings-set-low-poly-model-7378e7fb9c914c39880d9913a6f4e1d6 |
| `city_midcity_set.glb` | Midcity Buildings Set - Low Poly model | DanielZhabotinsky | https://sketchfab.com/3d-models/midcity-buildings-set-low-poly-model-d5cbc471d20c4c9da31c3df656648916 |
| `city_nyc_homes.glb` | Low Poly classical New York City homes | 99.Miles | https://sketchfab.com/3d-models/low-poly-classical-new-york-city-homes-449d873dcca0409bb73b6b801ff36bed |
| `city_chicago_buildings.glb` | Realistic chicago buildings | 99.Miles | https://sketchfab.com/3d-models/realistic-chicago-buildings-c4a3993ef1e84e6d9d5a15c78da88aae |
| `city_singapore_skyscraper.glb` | Singapore Office Skyscraper [FREE] | 99.Miles | https://sketchfab.com/3d-models/singapore-office-skyscraper-free-2305f0fe03ba44229a1f768dcb48bd8f |
| `city_night_skyline.glb` | Low Poly Night City Building Skyline | 99.Miles | https://sketchfab.com/3d-models/low-poly-night-city-building-skyline-b0035b8713b048bb8ddf311ee67c28c8 |
| `city_street_lights.glb` | Various Low-Poly Street Lights | kmb_jr | https://sketchfab.com/3d-models/various-low-poly-street-lights-1173b0c4d9b0400bbeaafbee0e94ca59 |
| `city_street_props_traffic_light.glb` | Street and City Props Dumpster Traffic Light | spookyghostboo | https://sketchfab.com/3d-models/street-and-city-props-dumpster-traffic-light-27a6775c51e44bfda8e1ac8725eb3e9e |
| `coast_coconut_palm.glb` | Coconut Palm | evolveduk | https://sketchfab.com/3d-models/coconut-palm-26e787f2ff2e4c0fb004c3b0210805a3 |
| `coast_arabic_palm.glb` | Arabic Palmtree | rodrigogelmi | https://sketchfab.com/3d-models/arabic-palmtree-d76f0654b92d4cf994b528555525219b |
| `coast_lighthouse_2.glb` | lighthouse | Lora_o | https://sketchfab.com/3d-models/lighthouse-dab98033118949728804bfc5f4076b8f |
| `coast_old_pier.glb` | Old pier (Game ready) | PT34 | https://sketchfab.com/3d-models/old-pier-game-ready-3c21842960a74452a13609a584f38762 |
| `coast_rowboat.glb` | Old Rowboat | toomanydemons | https://sketchfab.com/3d-models/old-rowboat-9922d5678af84adeb1c9b479856446ca |
| `coast_wooden_boat.glb` | Wooden Boat | dadndan0091 | https://sketchfab.com/3d-models/wooden-boat-55118b23a5494e4b81eed831b9f8c871 |
| `coast_beach_umbrella.glb` | Beach Umbrella | stealth86 | https://sketchfab.com/3d-models/beach-umbrella-1014ad7c8a4c4aa8ba5e88fc6151aa4f |
| `desert_gas_station.glb` | Lowpoly Gas Station | AspectStudio | https://sketchfab.com/3d-models/lowpoly-gas-station-02a11319cb744999adddd7236a46bf8e |
| `desert_roadside_motel.glb` | Roadside Motel | novusod | https://sketchfab.com/3d-models/roadside-motel-f52cfdfa6711424289ecc9df463acede |
| `desert_mojave_motel_sign.glb` | Mojave Motel Sign | aocrisan | https://sketchfab.com/3d-models/mojave-motel-sign-c64f69ab7a6e4674826de6600f1a61d6 |
| `desert_western_bank.glb` | Old Western Bank With Interior Low Poly | elvair | https://sketchfab.com/3d-models/old-western-bank-with-interior-low-poly-e55eb272bc1440bf93e5dc10ccf73698 |
| `desert_western_watertower.glb` | Low Poly Western Watertower | staticcc | https://sketchfab.com/3d-models/low-poly-western-watertower-b62fd3f5aa4541b78065fe56565d88f8 |
| `desert_shanty.glb` | Shanty \| Mansion \| Wooden | yadrogames | https://sketchfab.com/3d-models/shanty-mansion-wooden-cf93dfd6da1640f08ebe051ba280426d |
| `desert_cactus_pack.glb` | Cactus \| Pack | yadrogames | https://sketchfab.com/3d-models/cactus-pack-588596f1601d48e6ad4cb24b31c3f33c |
| `desert_desert_rocks.glb` | Desert \| Rocks \| Stones \| Pack | yadrogames | https://sketchfab.com/3d-models/desert-rocks-stones-pack-c2208f5ccc004f1681d27de67fe75799 |
| `desert_desert_cliff.glb` | Desert Cliff 6 | WireframeArt | https://sketchfab.com/3d-models/desert-cliff-6-ed2e9c7e976e4768868481e4a5c63f6f |

The full downloaded library (58 models, including those not used yet) is in the project folder `nitro-underground/libreria-3d/`, with the credits in `CREDITI.md`.

## v0.21 environment (Sketchfab CC BY 4.0 and Poly Haven CC0) — `assets/scenery/env/`

Downloaded on 8/11/2026 (library in the project files: `libreria-3d/ambientazione-vendibile/`, numbers as on the proposal page). All with a commercial licence; the CC BY 4.0 ones must also be credited in the end credits. Common changes: textures reduced to 256-1024 px (JPEG where there is no transparency) and imported compressed at 512 px; the heaviest models were lightened (Triangles column: original → in the game). They are placed by `scripts/roadside.gd`. For duplicated types only one was taken (Stefano's choice of 8/11/2026).

| File | No. | Model | Author | Source | Licence | Triangles | Link |
|---|---|---|---|---|---|---|---|
| `bush.glb` | 1 | Real Bush | marblesstudio | Sketchfab | CC BY 4.0 | 472 | https://sketchfab.com/3d-models/none-62618c3260b142cfb7ef499d75a8d21a |
| `rock_scan.glb` | 2 | Stránská rock 1 | 3dhdscan | Sketchfab | CC BY 4.0 | 84283 → 16157 | https://sketchfab.com/3d-models/none-4118802ad14243d59f34c2be3fa77cd4 |
| `cliff_rock.glb` | 3 | Free_cliff_rock | kwinto | Sketchfab | CC BY 4.0 | 41112 → 3083 | https://sketchfab.com/3d-models/none-75fb6b34dc0d46259dedc8c7cd94e7b7 |
| `cliffs.glb` | 4 | Cliffs | bumstrum | Sketchfab | CC BY 4.0 | 2436 | https://sketchfab.com/3d-models/none-14fe5023840146179c8515093e88fae0 |
| `grass_patches.glb` | 5 | Grass patches | bumstrum | Sketchfab | CC BY 4.0 | 1910 | https://sketchfab.com/3d-models/none-6952780b80594a31aab2dedf7249a47a |
| `trees_collection.glb` | 6 | Realistic Trees Collection | jungle_jim | Sketchfab | CC BY 4.0 | 127660 → 21596 | https://sketchfab.com/3d-models/none-fe67c886eebf4bcb988d7c45e69995ad |
| `oak_set.glb` | 7 | 3 English Oak Set (Quercus Robur) *Updated | Yag1z | Sketchfab | CC BY 4.0 | 28379 → 9361 | https://sketchfab.com/3d-models/none-750fac732a8c453e9dd748f1396275fa |
| `oak.glb` | 8 | Oak tree | evolveduk | Sketchfab | CC BY 4.0 | 8364 → 4017 | https://sketchfab.com/3d-models/none-6468dd4d3eb240ef902b9057d9913606 |
| `palm.glb` | 9 | Realistic Palm Tree 2 Free | NextSpring | Sketchfab | CC BY 4.0 | 60764 → 31187 | https://sketchfab.com/3d-models/none-d05c8ffb6ec64a7184c4b673e21f7224 |
| `conifer_pack.glb` | 10 | Coniferous Forest Assets Pack | dariiiii | Sketchfab | CC BY 4.0 | 58390 → 10985 | https://sketchfab.com/3d-models/none-240ce9cf0ad3474f809a59f9446e63cd |
| `pine_tree.glb` | 11 | Pine Tree | evolveduk | Sketchfab | CC BY 4.0 | 5627 | https://sketchfab.com/3d-models/none-d45218a3fab349e5b1de040f29e7b6f9 |
| `vegetation_pack.glb` | 12 | Low poly vegetation for games | denoises | Sketchfab | CC BY 4.0 | 9008 | https://sketchfab.com/3d-models/none-cdac82eb61ab4d83bf162b4c44b44d6d |
| `stump.glb` | 13 | Boubín Stump | 3dhdscan | Sketchfab | CC BY 4.0 | 23581 → 1532 | https://sketchfab.com/3d-models/none-b968b5dc462148989cb87b072885da85 |
| `shrub.glb` | 14 | Shrub 04 | Rico Cilliers | Poly Haven | CC0 | 47813 → 1394 | https://polyhaven.com/a/shrub_04 |
| `rock_face.glb` | 15 | Rock Face 01 | Dario Barresi | Poly Haven | CC0 | 20174 → 3026 | https://polyhaven.com/a/rock_face_01 |
| `rock_moss.glb` | 16 | Rock Moss Set 01 | Kless Gyzen | Poly Haven | CC0 | 63127 → 4098 | https://polyhaven.com/a/rock_moss_set_01 |
| `boulders.glb` | 17 | Namaqualand Boulders 01 | Greg Zaal, Jenelle van Heerden | Poly Haven | CC0 | 76590 → 1632 | https://polyhaven.com/a/namaqualand_boulders_01 |
| `dumpster.glb` | 19 | dumpster | YJ_ | Sketchfab | CC BY 4.0 | 11193 → 3512 | https://sketchfab.com/3d-models/none-989ea7f01b924859b3484ee27103e8d9 |
| `mailbox.glb` | 23 | Home US Mailbox 📫 | glowbox3d | Sketchfab | CC BY 4.0 | 2074 | https://sketchfab.com/3d-models/none-132c790ac74c42a0bb1a5fc7e3d43d7e |
| `parking_meter.glb` | 25 | Parking Meter Scan LOWPOLY | evan4129 | Sketchfab | CC BY 4.0 | 3537 | https://sketchfab.com/3d-models/none-c0f5e3e1c8a64ab3b64d4b077bd09210 |
| `phone_booth.glb` | 27 | Phone booth | YJ_ | Sketchfab | CC BY 4.0 | 8963 | https://sketchfab.com/3d-models/none-f52615a329da4908a42f5fae1d0f37d1 |
| `chain_fence.glb` | 30 | Modular Chain Link Fence Set | FrodoUndead | Sketchfab | CC BY 4.0 | 3100 | https://sketchfab.com/3d-models/none-bd85a8005ff0403cab2f1e9845016b8f |
| `trashbag.glb` | 33 | Trashbag | Benny Weimer | Poly Haven | CC0 | 4482 | https://polyhaven.com/a/trashbag |
| `picnic_table.glb` | 37 | Wooden Picnic Table | Ulan Cabanilla | Poly Haven | CC0 | 10210 → 3062 | https://polyhaven.com/a/wooden_picnic_table |
| `road_signs.glb` | 39 | Road Signs | FrodoUndead | Sketchfab | CC BY 4.0 | 14252 | https://sketchfab.com/3d-models/none-c39bf97110494b5db3de84165211f592 |
| `street_light.glb` | 41 | Street light Lamp spotlight - 10MB | ahmagh2e | Sketchfab | CC BY 4.0 | 14120 → 2823 | https://sketchfab.com/3d-models/none-b3534b9033a24f0aad2e1f9527bd4ca8 |
| `concrete_fence.glb` | 54 | Concrete fence | BlackMike | Sketchfab | CC BY 4.0 | 442 | https://sketchfab.com/3d-models/none-1ca049b5951542f094ef409f74534ae3 |
| `nyc_dwellings.glb` | 60 | Modern NYC Dwellings | 99.Miles | Sketchfab | CC BY 4.0 | 7042 | https://sketchfab.com/3d-models/none-8ef9555171c44ba1872a17558f589630 |
| `brick_shop.glb` | 65 | Brick Shop Building / Lowpoly | Fridqeir | Sketchfab | CC BY 4.0 | 1868 | https://sketchfab.com/3d-models/none-548d4a0e62b54efcab4483fb6d0c3611 |
| `brooklyn_twin.glb` | 66 | Brooklyn Street Twin Buildings Low Poly | B0rn2D13 | Sketchfab | CC BY 4.0 | 6708 → 5404 | https://sketchfab.com/3d-models/none-4038dd25616d420989b11c65a57fd35b |
| `old_buildings.glb` | 67 | Old Building Pack / Lowpoly | Fridqeir | Sketchfab | CC BY 4.0 | 16824 → 4199 | https://sketchfab.com/3d-models/none-081eccb97be8429c83b2e9fb407727e7 |
| `downtown_02.glb` | 68 | City Building Downtown 02 | jimbogies | Sketchfab | CC BY 4.0 | 35180 | https://sketchfab.com/3d-models/none-7fbeffa5e541493ba65a0ec27dd295ef |
| `transformer.glb` | 71 | Transformer Booth / LowPoly | S7NDRIK | Sketchfab | CC BY 4.0 | 952 | https://sketchfab.com/3d-models/none-9d9a74a55f384b6cb80f7453e951f6c8 |
| `utility_box.glb` | 75 | Utility Box 01 | James Ray Cock | Poly Haven | CC0 | 4404 | https://polyhaven.com/a/utility_box_01 |
| `house_mobile.glb` | 78 | LP Americans House Mobile | spaceparmesan | Sketchfab | CC BY 4.0 | 6067 | https://sketchfab.com/3d-models/none-bdd2465e5ff54fe09701cd55b9543b25 |
| `rural_set.glb` | 79 | Rural Buildings Set - Low Poly models | DanielZhabotinsky | Sketchfab | CC BY 4.0 | 10306 | https://sketchfab.com/3d-models/none-51ab7e74bac347a89725f1d22b928edf |
| `shabby_house.glb` | 81 | Suburban shabby house low poly | simlion | Sketchfab | CC BY 4.0 | 9991 | https://sketchfab.com/3d-models/none-f4678340de204c829e79a01f216e1be0 |
| `suburban_house.glb` | 82 | Suburban House | mbuannoart | Sketchfab | CC BY 4.0 | 8568 | https://sketchfab.com/3d-models/none-b8375c5e5e6b40639fc06492fbd95fcb |
| `wooden_house.glb` | 83 | Old Wooden House | rescue3d | Sketchfab | CC BY 4.0 | 453 | https://sketchfab.com/3d-models/none-5dcfdaa520814efa931275563ffb7391 |
| `brick_house.glb` | 85 | Small Brick House | jimbogies | Sketchfab | CC BY 4.0 | 10272 | https://sketchfab.com/3d-models/none-c9ef0a360eff405682015c8813eee41d |
| `gas_sign.glb` | 90 | Gasstation Sign - 2048px² | mark-peters | Sketchfab | CC BY 4.0 | 1370 | https://sketchfab.com/3d-models/none-11416edc56e941b7b10bcc87a6dc0ee7 |
| `gas_pump.glb` | 91 | The gas pump | ivanjirons0708 | Sketchfab | CC BY 4.0 | 6350 | https://sketchfab.com/3d-models/none-47e11796eae3458e955c0809bfcf47cf |
| `container_building.glb` | 93 | Building / Container / Metal | yadrogames | Sketchfab | CC BY 4.0 | 920 | https://sketchfab.com/3d-models/none-36380c606bae46848237e9bbe073fa3b |
| `warehouse.glb` | 94 | Small Warehouse | WardsterSAW | Sketchfab | CC BY 4.0 | 1193 → 869 | https://sketchfab.com/3d-models/none-c7f4c017c20943cb9e9e559822a5c402 |
| `industrial.glb` | 95 | Old Industrial Building | gazdahrco | Sketchfab | CC BY 4.0 | 67127 → 60730 | https://sketchfab.com/3d-models/none-0dafa7aaadfd4666bb4a32776c84b14e |
| `bricks.glb` | 97 | Stack Of Bricks (Game Ready / 2K PBR) | meerschaumdigital | Sketchfab | CC BY 4.0 | 3348 | https://sketchfab.com/3d-models/none-1a9092ab6cb243d990fddad116f04825 |
| `container.glb` | 100 | BLUE Container | Kwon_Hyuk | Sketchfab | CC BY 4.0 | 6612 | https://sketchfab.com/3d-models/none-38b62c0ba06a4d38a40204f0bdeaaa2f |
| `barrels_pack.glb` | 102 | Modular containers and barrells pack game ready | abbasyounis214 | Sketchfab | CC BY 4.0 | 2808 | https://sketchfab.com/3d-models/none-542b68aa56ee44f49c8860fdf158f831 |
| `propane.glb` | 104 | Propane Tank | Slinc | Poly Haven | CC0 | 5238 | https://polyhaven.com/a/propane_tank |
| `tyre.glb` | 105 | Old Tyre | MP | Poly Haven | CC0 | 2880 | https://polyhaven.com/a/old_tyre |
| `power_pole.glb` | 109 | Electrical Powerline Pole (Free Asset) | tiedtke | Sketchfab | CC BY 4.0 | 40006 → 3971 | https://sketchfab.com/3d-models/none-001a960897dd46c9a6a439e5fb1167f8 |

## Interface — `assets/ui/`

| File | What it is | Source | Licence | Changes |
|---|---|---|---|---|
| `garage_bg.jpg` | Background of the starting garage | Derived from a picture supplied by Stefano Paglierani on 07/11/2026 (the old loading screen, removed on 11/12/2026) | As above | Cropped without the hood |
| `start_bg.jpg` | Background of the START page (NITRO RACERS lettering, a car drifting at sunset) | Picture supplied by Stefano Paglierani on 11/12/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Converted to a 1672×941 JPG |
| `dealer_bg_1112.jpg` | Dealer background since 11/12 (futuristic showroom with a platform) | Picture supplied by Stefano Paglierani on 11/12/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Converted to JPG |
| `workshop_bg.jpg` | Background of the new WORKSHOP page (tuning and paint) | Picture supplied by Stefano Paglierani on 11/12/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Converted to JPG |
| `circuits_bg.jpg` | Background of the circuit choice (neon world map), provisional | Picture supplied by Stefano Paglierani on 11/12/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Converted to JPG |
| `loading/<circuit>.jpg` | The 14 race loading pages, one per circuit. They contain signs in Greek, Japanese, Hindi and Arabic as well (with English next to them), national flags, the Route 66 shield and the NR logo | Picture supplied by Stefano Paglierani on 11/12/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Converted to JPG |
| `loading/<circuit>_front.png` | The beam at the top and the car boot on the right of each loading page, placed over the roller door so that it slides behind them | Derived from Stefano's pictures of 11/12/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Cut out, transparent outside the cut-out |
| `loading_door_1112.png` | The roller door of the new loading pages | Derived from Stefano's pictures of 11/12/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | From `workshop_bg.jpg`: repeated slats, bottom edge with the handle |
| `banners/<circuit>.jpg` | The 14 panoramic 3:1 banners of the circuit preview under the world map (one per circuit, matched to the internal identifier). They contain signs in Hindi and Japanese as well (with English next to them), national flags, the Route 66 shield | Pictures supplied by Stefano Paglierani on 11/12/2026 (folder Nuovi Background/Banners) | Works supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Converted from PNG to JPG (quality 92), same size 2172×724, no retouching |

## Fonts — `assets/fonts/`

| File | What it is | Source | Licence | Changes |
|---|---|---|---|---|
| `PermanentMarker-Regular.ttf` | The "marker pen" font of the dealer's neon lettering (v0.20) | [Permanent Marker](https://fonts.google.com/specimen/Permanent+Marker) by Font Diner, from [google/fonts](https://github.com/google/fonts/tree/main/apache/permanentmarker) (08/11/2026) | Apache 2.0 (commercial use allowed; text in `PermanentMarker-LICENSE.txt`) | — |
| `ChakraPetch-Bold.ttf`, `ChakraPetch-SemiBold.ttf` | Font of the race interface and of the Tropical Race menu (04/12/2026) | [Chakra Petch](https://fonts.google.com/specimen/Chakra+Petch) by Cadson Demak, from google/fonts | SIL Open Font License 1.1 (commercial use allowed; text in `ChakraPetch-OFL.txt`) | — |

The neon icons of v0.20 (garage, spray can, spanner and screwdriver, tuning parts) are
drawn in the code (`scripts/neon.gd`): our own, no files.

## Interface icons — `assets/ui/icons/`

| File | What it is | Source | Licence | Changes |
|---|---|---|---|---|
| 18 `*.png` files (garage, dealer, race_start, map, my_cars, for_sale, tuning, paint, shop, switch_car, wallet, confirm, reset, garage_upgrade, previous, next, currency, star_currency) | Garage and dealer icons (v0.22.2; they replace the SVGs of v0.22.1, withdrawn) | The "Glossy Racing Garage UI Icon Sheet" (50 icons), supplied by Stefano Paglierani on 08/11/2026 | Supplied by Stefano for the game (origin and rights to be confirmed before publishing) | Cut out of the sheet, background made transparent, 256×256; `wallet.png` is a copy of `currency.png` |

## Generated worlds — `assets/worlds/`

`isola_gara.scn` was created with the private tools UPTG and UPRG and contains inside it the
models below, downloaded in 2026 from Sketchfab with the licences shown. Changes: models merged
into a single object, brought back to a realistic scale, textures reduced to 512 pixels at most,
normal maps removed. Terrain, roads and villages are generated.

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

`isola_x5/` is the big tiled island, made with the same tools and with models from the same
library. The list of the models it uses, with authors and licences, is in
[`assets/worlds/isola_x5/credits.md`](worlds/isola_x5/credits.md).

`isola_tropicale/` (v0.30) is the tropical island from the Unreal period: terrain, roads and vegetation
positions are **generated by our generator** (Isola-Tropicale folder on Stefano's PC, seed
1977), so without third-party licences. `tools/import_isola_tropicale.gd` brings them into the tiles. The
plants and rocks are models **already in the repository** and already recorded above, lightened: palm
`assets/scenery/coast_arabic_palm.glb` (Arabic Palmtree, rodrigogelmi), tree `env/oak.glb`, pine
`env/pine_tree.glb`, grass `env/grass_patches.glb`, rocks `env/boulders.glb`. The Fab models in the
Asset-3D\Fab folder are **not** used (their licence does not allow putting them in the repository).

## Circuit roads and minimaps (Tropical Race, 04/12/2026)

| What | Where from | Licence |
|---|---|---|
| `addons/road-generator/` | The [Godot Road Generator](https://github.com/TheDuckCow/godot-road-generator) plugin v0.9.5 by Moo-Ack! Productions (TheDuckCow) | MIT (text in `addons/road-generator/LICENSE`) |
| `assets/strade/<circuit>.scn` | Roads of the 8 circuits (the Interstate with two carriageways) generated with the plugin from our own track (`tools/cuoci_strada.tscn`) and saved as meshes, with our own material `arte/stile/asfalto_manga.tres` | our own |
| `assets/minimappe/<circuit>.png/.json` | Top-down photos of the circuits taken by the game itself (`tools/fotografa_circuito.tscn`) | our own |

## Circuit environment kits (Nitro-Races, 04/12/2026)

Made from scratch by us, no downloaded models or photos: our own licence, no third-party credits.

| What | How it is made | Licence |
|---|---|---|
| `assets/edifici_nostri/casa_finlandese_*.glb`, `sauna_*.glb`, `capanno_*.glb` | Rally Finland kit: houses from our modular library (Blender + Python, Kit-Tropical-Race/builder-edifici, new types in `regole_edifici.json`), walls with the board texture drawn by us (`texture_kit/disegna_texture_kit.py`) inside the .glb | our own |
| `arte/piante_nostre/abete_neve.tscn`, `betulla_neve.tscn`, `catasta.tscn` (+ `_mesh.res`) | Rally Finland kit: geometry from `arte/piante_nostre/costruisci_piante.gd` (`--solo=...`) | our own |
| `arte/piante_nostre/texture/abete_neve.png`, `corteccia_betulla.png`, `rametti_betulla.png`, `catasta_testate.png`, `catasta_lato.png` | Drawn in Python by `arte/piante_nostre/disegna_texture_piante.py` | our own |
| `assets/edifici_nostri/casa_indiana_*.glb`, `negozio_indiano_*.glb` | New Delhi kit: modular library, walls with faded plaster and roller shutters drawn by us (`texture_kit/disegna_texture_kit.py`) | our own |
| `assets/edifici_nostri/palazzina_mattoni_*.glb`, `magazzino_mattoni_*.glb`, `diner_*.glb` | Chicago Night kit: modular library, bricks drawn by us | our own |
| `arte/piante_nostre/neem.tscn`, `banyan.tscn`, `tempietto.tscn`, `serbatoio.tscn` (+ `_mesh.res`), `texture/chioma_neem.png`, `chioma_banyan.png` | New Delhi kit: `costruisci_piante.gd` and `disegna_texture_piante.py` | our own |
| `assets/western/planks.png`, `shingles.png` | Road 66 western town (`scripts/western_town.gd`): wooden planks and shingles drawn by us in Python (PIL), 8/12/2026; the desert's buildings and rocks (`Desert.roccia`) made in code, no files | our own |
| `assets/edifici_nostri/chalet_*.glb`, `fienile_*.glb`, `chiesetta_*.glb`, `campanile_*.glb` | Alpine Circuit kit: modular library, stone ground floor, larch boards and stone-slab roofs drawn by us (`pietra`, `assi`, `lose`, `intonaco_lago`) | our own |
| `assets/edifici_nostri/villa_lago_*.glb`, `casa_lago_*.glb`, `campanile_lago_*.glb` | Italian Lakes kit: modular library, lime plaster and clay tiles drawn by us (`intonaco_lago`, `coppi`, `pietra`) | our own |
| `arte/piante_nostre/abete_alpino`, `larice`, `fiori`, `fontana`, `staccionata`, `cipresso`, `ulivo`, `oleandro`, `limone_vaso`, `barca`, `pontile`, `lampione` (`.tscn` + `_mesh.res`) and `texture/abete_alpino.png`, `larice.png`, `fiori.png`, `chioma_cipresso.png`, `chioma_ulivo.png`, `chioma_oleandro.png`, `chioma_limone.png` | Alpine and Italian Lakes kits: `costruisci_piante.gd` and `disegna_texture_piante.py` | our own |
| `arte/piante_nostre/abete_nero`, `faggio`, `felce`, `frassino`, `cartello_autobahn`, `barriera_antirumore`, `cespuglio`, `siepe`, `paletto`, `balla_fieno` (`.tscn` + `_mesh.res`) and `texture/abete_nero.png`, `chioma_faggio.png`, `chioma_frassino.png`, `felce.png`, `cartello_autobahn.png`, `barriera_antirumore.png`, `cespuglio.png`, `siepe.png` | Autobahn Black Forest kit and countryside props (6/12/2026): `costruisci_piante.gd` and `disegna_texture_piante.py` | our own |
| `arte/piante_nostre/pino_domestico`, `lavanda`, `muretto`, `muretto_grigio`, `ginestrone`, `pecora` (`.tscn` + `_mesh.res`) and `texture/chioma_pino_domestico.png`, `lavanda.png`, `chioma_ginestrone.png` | French Riviera and Isle of Man kits (6/12/2026): `costruisci_piante.gd` and `disegna_texture_piante.py` | our own |
| `arte/piante_nostre/partenone`, `colonna_rovina` (`.tscn` + `_mesh.res`) and `texture/marmo.png` | Greece kit (6/12/2026): a columned temple drawn by us, inspired by the Parthenon (an ancient monument, no trademark) | our own |
| `arte/piante_nostre/ciliegio`, `torii`, `lanterna_pietra`, `pagoda` (`.tscn` + `_mesh.res`) and `texture/chioma_ciliegio.png` | Tokyo kit (6/12/2026): `costruisci_piante.gd` and `disegna_texture_piante.py` | our own |
| `arte/piante_nostre/eucalipto`, `opera_house` (`.tscn` + `_mesh.res`) and `texture/chioma_eucalipto.png` | Sydney kit (6/12/2026): eucalyptus (the ash tree's crown recoloured) and a sail theatre drawn by us, inspired by the Sydney Opera House (a real building: no logo or trademark, our own simplified shape) | our own |
| `arte/piante_nostre/torre_dubai` (`.tscn` + `_mesh.res`) | Dubai kit (6/12/2026): a 300 m stepped three-winged tower drawn by us, inspired by the Burj Khalifa (a real building: no logo or trademark, our own simplified shape) | our own |
| `assets/edifici_nostri/fattoria_foresta_nera_*`, `casa_graticcio_*`, `area_servizio_*`, `villa_riviera_*`, `casa_villaggio_provenza_*`, `mas_provenzale_*`, `casa_pietra_manx_*`, `cottage_irlandese_*`, `pub_irlandese_*`, `casa_pescatori_*`, `casa_cicladica_*`, `casa_neoclassica_*`, `taverna_greca_*`, `machiya_*`, `casa_giapponese_*`, `negozio_tokyo_*`, `palazzo_tokyo_*`, `palazzo_tokyo_sushi_*`, `torre_tokyo_*`, `hotel_torre_*`, `palazzo_residenziale_*`, `bungalow_*`, `banca_*`, `casino_*`, `magazzino_portuale_*`, `ristorante_hotel_*`, `supermercato_*` (`.glb` and `_*.png` textures next to them) | Kits of the new circuits (6/12/2026) and of the harbours: modular library (`assembla_casa.py` + `regole_edifici.json`), plasters, woods, stones and glazing drawn by us (`texture_kit/disegna_texture_kit.py`). The lettering of the Tokyo signs (RAMEN, KARAOKE, SUSHI) is Label3D with the ChakraPetch font (OFL) | our own |

- 2026-12-06 (night): `arte/shader/neon.gdshader`, `arte/shader/schermo.gdshader`, `arte/shader/contorno_monumento.gdshader`, `tools/controlla_terreno.*` and `assets/schermi/schermo_1..6.png` (downscaled from our own circuit cards) are original work of this project. Japanese shop signs in Tokyo use the operating system's Japanese font through Godot `SystemFont` (Yu Gothic / Meiryo on Windows): no font file is shipped with the game.
- 2026-12-06 (night): `assets/ore/ora_*.png` (screenshots of our own Greece track), `assets/audio/ruota_tick.wav` and `assets/audio/ruota_fine.wav` (synthesised by our own script) are original work of this project.
- 2026-12-08: `scripts/paesino.gd` (villages inside a boundary: streets, access roads, gardens) is original work of this project; it only uses models already listed here (our own building and plant libraries).
- 2026-12-08 (evening): the city parks in `scripts/night_city.gd` (lawn, iron railings, paths) are procedural geometry made in this project; trees, lamps and fountain are our own models already listed.
- 2026-12-10: `assets/audio/conto_3.wav`, `conto_2.wav`, `conto_1.wav` and `conto_via.wav` (countdown bells) are synthesised by our own script `tools/suoni/campanelle_partenza.py`: original work of this project. The rival driver names in `scripts/main.gd` (RIVAL_NAMES) are invented, common first and last names, not real racing drivers.
- 2026-12-11: the countdown sounds (`conto_*.wav`) are now stadium air horns, still synthesised by our own `tools/suoni/campanelle_partenza.py` (brass-like harmonics, no samples): original work of this project. The new UI pictures in `assets/ui/` (start, dealer, workshop, world map, 14 loading pages) were supplied by Stefano Paglierani; origin and rights to be confirmed before publishing.

- 2026-12-11 (evening): the countdown sounds are now `assets/audio/countdown_tick.wav` (on 3, 2 and 1) and `countdown_go.wav` (at GO), Stefano Paglierani's own audio (NR_Tick_V2.wav and NR_Go_V2.wav from NR_Countdown_V2.zip, copied unchanged); origin and rights to be confirmed before publishing. The old horns (`conto_*.wav`) were removed from the game.
- 2026-12-11 (night): NR-UI-002 restyling. `assets/ui/navigation/nr_btn_001_exit.png` … `nr_btn_016_driver.png` (16 buttons), `assets/ui/tuning/nr_tun_001_engine.png`, `002_ecu`, `003_exhaust`, `004_nitro`, `006_suspension` and `assets/ui/backgrounds/nr_personal_garage.png` are cut, unchanged in their drawing, from Stefano Paglierani's own images (folder "Nuovi Background/Graphics"); origin and rights to be confirmed before publishing. `scripts/cruscotto_v3.gd` (digital dashboard V3) is vector drawing written in this project from Stefano's design NR-HUD-001 V3; it uses the Chakra Petch font already listed here.
- 2026-12-11 (night): `assets/ui/tuning/nr_tun_005_brakes.png` (brakes, NR-TUN-005) is cut, unchanged in its drawing, from Stefano Paglierani's own image "Gruppo Freno Sportivo Rosso e Oro.png"; origin and rights to be confirmed before publishing.
- 2026-12-11 (night): NR-TOD. `assets/ui/time_of_day/NR-TOD-001_Day.png` … `NR-TOD-006_Header.png` are cut, unchanged in their drawing, from Stefano Paglierani's own image NR-TOD_Source.png (NR-TOD_Claude_Pack.zip) by our script `tools/taglia_tod.py`; origin and rights to be confirmed before publishing.
- 2026-12-12: the whole register was translated into English; nothing about the assets changed.
