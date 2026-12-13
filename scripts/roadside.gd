class_name Roadside
## Dressing of the circuits with the "sellable setting" models of v0.20 (assets/scenery/env,
## all CC BY 4.0 or CC0, credits in assets/LICENSES.md): plenty of vegetation and rocks, plus a
## measured amount of houses, street furniture, industrial bits and power lines, one model per
## kind of object (Stefano, 2026-11-08: "where we have duplicate things, we take only one").
##
## Each circuit has a kit: a list of entries
##   [model, pieces, min height, max height, count, min distance, max distance, flags]
## - model: file in assets/scenery/env (without .glb);
## - pieces: indexes of the pieces of a pack (see tools/piece_grid.gd), [] = the whole file;
## - heights in metres (each copy gets a random one), count = copies wanted;
## - distances from the road centre, in metres;
## - flags: "face" turns the model's front (+z) to the road, "solid" gives it a collision box,
##   "plant" asks the level whether plants may grow there (sea, beach), "flat" wants level ground,
##   "loose" makes it a light body that cars knock over, "noshadow" skips shadows (small things).
## Copies are drawn as MultiMeshes grouped in squares of CHUNK metres, so far groups are culled
## and hidden past their visibility distance, which keeps the phone's draw calls in check.

const CHUNK := 128.0
const DIR := "env/"

## Mountain pass: forest, scrub and rocks; a farm, a cabin and picnic spots.
const MOUNTAIN := [
	# Nitro-Races 4/12/2026 evening: ALPINE CIRCUIT KIT all our own (before: downloaded models and the chalet of assets/scenery).
	# Spruces and larches, flowering meadow, stone and larch chalets, barns, little church and bell tower, fountains, woodpiles and
	# fences (arte/piante_nostre, assets/edifici_nostri). The houses have their real height (measured). Two copies
	# asked for each house: on the slopes about half of them fit (they want flat ground).
	["nostro_abete_alpino", [], 10.0, 17.0, 110, 14.0, 110.0, ["plant", "solid"]],
	["nostro_larice", [], 9.0, 14.0, 60, 14.0, 100.0, ["plant", "solid"]],
	["nostro_abete_alpino", [], 1.2, 3.0, 90, 10.0, 60.0, ["plant", "noshadow"]],
	["nostro_fiori", [], 0.5, 0.6, 260, 9.5, 45.0, ["plant", "noshadow"]],
	["bush", [], 0.8, 1.4, 100, 9.5, 40.0, ["plant", "noshadow"]],
	["grass_patches", [0, 1], 0.5, 0.9, 160, 9.0, 35.0, ["plant", "noshadow"]],
	["stump", [], 0.5, 0.8, 30, 10.0, 40.0, ["plant", "noshadow"]],
	["rock_moss", [0, 1, 2, 3, 4, 5], 0.6, 1.6, 100, 9.5, 50.0, ["noshadow"]],
	["boulders", [0, 1], 0.7, 1.4, 60, 9.5, 40.0, ["noshadow"]],
	["rock_face", [], 4.0, 7.0, 16, 13.0, 50.0, ["solid", "sink", "noshadow"]],
	["rock_scan", [], 5.0, 9.0, 5, 18.0, 70.0, ["solid", "sink", "noshadow"]],
	["cliff_rock", [], 7.0, 12.0, 10, 18.0, 80.0, ["solid", "sink", "noshadow"]],
	["cliffs", [], 6.0, 10.0, 10, 20.0, 90.0, ["solid", "sink", "noshadow"]],
	["nostro_chiesetta_001", [], 7.84, 7.84, 3, 24.0, 45.0, ["face", "solid", "flat"]],
	["nostro_chiesetta_002", [], 8.34, 8.34, 3, 24.0, 45.0, ["face", "solid", "flat"]],
	["nostro_campanile_001", [], 19.34, 19.34, 2, 24.0, 45.0, ["face", "solid", "flat"]],
	["nostro_chalet_001", [], 8.34, 8.34, 2, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_chalet_002", [], 7.84, 7.84, 2, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_chalet_003", [], 8.34, 8.34, 2, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_chalet_004", [], 11.34, 11.34, 2, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_chalet_005", [], 11.34, 11.34, 2, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_chalet_006", [], 10.84, 10.84, 2, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_fienile_001", [], 8.34, 8.34, 2, 24.0, 50.0, ["face", "solid", "flat"]],
	["nostro_fienile_002", [], 8.34, 8.34, 2, 24.0, 50.0, ["face", "solid", "flat"]],
	["nostro_fienile_003", [], 7.84, 7.84, 2, 24.0, 50.0, ["face", "solid", "flat"]],
	["nostro_fontana", [], 1.6, 1.6, 4, 11.0, 18.0, ["face", "solid", "flat", "noshadow"]],
	["nostro_catasta", [], 1.3, 1.3, 10, 11.0, 30.0, ["face", "solid", "flat", "noshadow"]],
	["nostro_staccionata", [], 1.1, 1.1, 40, 11.0, 14.0, ["face", "noshadow"]],
	["picnic_table", [], 0.75, 0.75, 6, 11.0, 15.0, ["flat", "noshadow"]],
]

## Riviera: palms and Mediterranean-looking scrub along the sea, American seaside houses with
## their mailboxes, a couple of phone booths and picnic tables.
const COAST := [
	["palm", [0, 1, 3, 5, 10, 11, 13, 14, 15, 16, 17], 9.0, 15.0, 90, 10.0, 45.0, ["plant", "solid"]],
	["trees_collection", [0, 2, 3], 7.0, 11.0, 50, 14.0, 80.0, ["plant", "solid"]],
	["trees_collection", [4], 2.0, 3.5, 50, 10.0, 50.0, ["plant", "noshadow"]],
	["oak", [], 7.0, 10.0, 20, 15.0, 70.0, ["plant", "solid"]],
	["vegetation_pack", [2, 6, 7], 0.6, 1.4, 120, 9.5, 40.0, ["plant", "noshadow"]],
	["bush", [], 0.8, 1.3, 140, 9.5, 35.0, ["plant", "noshadow"]],
	["grass_patches", [0, 1], 0.5, 0.9, 180, 9.0, 30.0, ["plant", "noshadow"]],
	["shrub", [], 0.5, 0.8, 80, 9.0, 30.0, ["plant", "noshadow"]],
	["rock_moss", [0, 1, 2, 3, 4, 5], 0.6, 1.5, 60, 9.5, 40.0, ["noshadow"]],
	["boulders", [0, 1], 0.7, 1.3, 50, 9.5, 35.0, ["noshadow"]],
	["suburban_house", [], 8.0, 8.5, 6, 20.0, 34.0, ["face", "solid", "flat", "plant"]],
	["shabby_house", [], 8.0, 8.5, 4, 20.0, 34.0, ["face", "solid", "flat", "plant"]],
	["house_mobile", [], 6.5, 7.0, 6, 19.0, 32.0, ["face", "solid", "flat", "plant"]],
	["brick_house", [], 7.0, 7.5, 4, 20.0, 34.0, ["face", "solid", "flat", "plant"]],
	["mailbox", [], 1.25, 1.25, 10, 9.6, 10.2, ["face", "loose", "noshadow"]],
	["phone_booth", [], 2.4, 2.4, 2, 10.5, 12.0, ["face", "solid", "flat", "noshadow"]],
	["picnic_table", [], 0.75, 0.75, 12, 11.0, 15.0, ["flat", "noshadow", "plant"]],
	["street_light", [], 6.0, 6.0, 12, 9.4, 9.6, ["face", "solid", "noshadow"]],
]

## Route 66 desert: rocks and dry grass, a gas stop and small-town buildings by the road, junk
## around the yards. The old town of the circuit stays as it is.
const DESERT := [
	# 8/12 night (Stefano): petrol stations removed ("like this they are ridiculous") and the kit's houses: the houses along the
	# route are the western ones made by WesternTown.sparse
	["grass_patches", [0, 1], 0.5, 1.0, 180, 9.0, 60.0, ["noshadow"]],
	["shrub", [], 0.5, 0.9, 90, 9.0, 40.0, ["noshadow"]],
	["bush", [], 0.6, 1.0, 60, 9.5, 40.0, ["noshadow"]],
	# 8/12 (Stefano, Road 66): the scanned walls and cliffs removed (flat slabs); the rocks are our own 3D ones (Desert.roccia)
	["tyre", [], 0.7, 0.7, 14, 10.5, 25.0, ["noshadow"]],
	["propane", [], 1.1, 1.1, 8, 12.0, 25.0, ["noshadow", "loose"]],
	["barrels_pack", [5, 6, 8, 9], 1.0, 1.0, 14, 11.0, 25.0, ["noshadow", "loose"]],
	["container", [], 2.6, 2.6, 3, 20.0, 40.0, ["solid", "flat"]],
	["chain_fence", [0], 2.4, 2.4, 10, 13.0, 30.0, ["face", "noshadow"]],
	["mailbox", [], 1.25, 1.25, 5, 9.6, 10.2, ["face", "loose", "noshadow"]],
]

## Night downtown: street furniture on the sidewalks (the circuit already has lamps, traffic
## lights, hydrants and bins) and an industrial yard here and there in the gaps behind.
const NIGHT_SIDEWALK := [
	["dumpster", [0], 1.4, 1.4, 30, 0.0, 0.0, ["face", "solid", "noshadow"]],
	["trashbag", [], 0.6, 0.8, 60, 0.0, 0.0, ["noshadow"]],
	["phone_booth", [], 2.4, 2.4, 10, 0.0, 0.0, ["face", "solid", "noshadow"]],
	["parking_meter", [], 1.4, 1.4, 50, 0.0, 0.0, ["face", "loose", "noshadow"]],
	["mailbox", [], 1.25, 1.25, 0, 0.0, 0.0, ["face", "loose", "noshadow"]],
	["utility_box", [], 1.2, 1.2, 25, 0.0, 0.0, ["face", "solid", "noshadow"]],
]
## 8/12 evening: the isolated trees on the concrete removed (Stefano); the city trees are in the parks (NightCity._build_parks)
const NIGHT_YARDS := [
	["container", [], 2.6, 2.6, 8, 18.0, 70.0, ["solid", "flat"]],
	["transformer", [], 4.0, 4.0, 3, 18.0, 70.0, ["face", "solid", "flat"]],
	["warehouse", [], 6.0, 6.0, 3, 18.0, 80.0, ["face", "solid", "flat"]],
	["industrial", [], 16.0, 18.0, 2, 25.0, 100.0, ["face", "solid", "flat"]],
	["bricks", [], 1.2, 1.2, 6, 16.0, 60.0, ["noshadow"]],
	["barrels_pack", [5, 6, 8, 9, 10, 12], 1.0, 1.0, 20, 16.0, 60.0, ["noshadow"]],
	["chain_fence", [0], 2.4, 2.4, 12, 16.0, 60.0, ["noshadow"]],
	["concrete_fence", [], 2.5, 2.5, 8, 16.0, 60.0, ["noshadow"]],
]

## 6/12/2026: AUTOBAHN BLACK FOREST (before Interstate 80, Midwest plain). Kit all our own: dense forest of black
## firs with a few beeches, half-timbered houses, dark farms, service areas (REST AREA), blue direction signs,
## black and white delineator posts just outside the guardrail, noise barriers near the villages. Dense forest within 70 m of the road
## (on routes Roadside multiplies the numbers by 4).
## House heights = real height measured in the .glb files (assets/edifici_nostri).
const HIGHWAY := [
	["nostro_abete_nero", [], 14.0, 22.0, 800, 14.0, 70.0, ["plant", "solid"]],
	["nostro_abete_nero", [], 7.0, 12.0, 500, 12.0, 60.0, ["plant", "noshadow"]],
	["nostro_faggio", [], 10.0, 14.0, 140, 14.0, 90.0, ["plant", "solid"]],
	["nostro_abete_nero", [], 1.2, 3.0, 80, 11.0, 60.0, ["plant", "noshadow"]],
	["nostro_paletto", [], 1.0, 1.0, 150, 9.4, 9.8, ["face", "noshadow"]],
	["nostro_cartello_autobahn", [], 5.1, 5.1, 6, 11.5, 13.0, ["face", "solid", "noshadow"]],
	["nostro_casa_graticcio_001", [], 8.34, 8.34, 2, 24.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_graticcio_002", [], 8.34, 8.34, 2, 24.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_graticcio_003", [], 10.84, 10.84, 2, 24.0, 50.0, ["face", "solid", "flat"]],
	["nostro_fattoria_foresta_nera_001", [], 11.34, 11.34, 2, 28.0, 60.0, ["face", "solid", "flat"]],
	["nostro_fattoria_foresta_nera_002", [], 11.34, 11.34, 2, 28.0, 60.0, ["face", "solid", "flat"]],
	["nostro_fattoria_foresta_nera_003", [], 8.34, 8.34, 2, 28.0, 60.0, ["face", "solid", "flat"]],
	["nostro_area_servizio_001", [], 6.0, 6.0, 1, 26.0, 34.0, ["face", "solid", "flat"]],
	["nostro_area_servizio_002", [], 6.0, 6.0, 1, 26.0, 34.0, ["face", "solid", "flat"]],
	["nostro_area_servizio_003", [], 6.0, 6.0, 1, 26.0, 34.0, ["face", "solid", "flat"]],
	["boulders", [0, 1], 0.7, 1.4, 30, 11.0, 40.0, ["noshadow"]],
]
## 6/12/2026: FRENCH RIVIERA (Côte d'Azur and Provence, route). Kit all our own: umbrella pines, cypresses and olive trees,
## rows of lavender and dry-stone walls along the road, Riviera villas, Provençal village houses and stone mas
## (assets/edifici_nostri, real measured heights). Oleanders and potted lemon trees in front of the houses.
const RIVIERA := [
	["nostro_pino_domestico", [], 12.0, 16.0, 160, 12.0, 90.0, ["plant", "solid"]],
	["nostro_cipresso", [], 9.0, 14.0, 90, 11.0, 70.0, ["plant", "solid"]],
	["nostro_ulivo", [], 5.0, 7.0, 120, 11.0, 80.0, ["plant", "solid"]],
	["nostro_oleandro", [], 2.2, 3.0, 80, 9.5, 30.0, ["plant", "noshadow"]],
	["nostro_lavanda", [], 0.7, 0.7, 160, 10.0, 40.0, ["face", "plant", "noshadow", "flat"]],
	["nostro_muretto", [], 0.8, 0.8, 120, 9.2, 9.8, ["face", "noshadow"]],
	["nostro_limone_vaso", [], 1.6, 1.8, 16, 10.0, 13.0, ["plant", "noshadow", "loose"]],
	["nostro_villa_riviera_001", [], 10.84, 10.84, 2, 22.0, 50.0, ["face", "solid", "flat"]],
	["nostro_villa_riviera_002", [], 11.34, 11.34, 2, 22.0, 50.0, ["face", "solid", "flat"]],
	["nostro_villa_riviera_003", [], 7.84, 7.84, 2, 22.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_villaggio_provenza_001", [], 10.84, 10.84, 2, 20.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_villaggio_provenza_002", [], 10.84, 10.84, 2, 20.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_villaggio_provenza_003", [], 10.84, 10.84, 2, 20.0, 45.0, ["face", "solid", "flat"]],
	["nostro_mas_provenzale_001", [], 8.34, 8.34, 2, 24.0, 60.0, ["face", "solid", "flat"]],
	["nostro_mas_provenzale_002", [], 8.34, 8.34, 2, 24.0, 60.0, ["face", "solid", "flat"]],
	["nostro_mas_provenzale_003", [], 8.34, 8.34, 2, 24.0, 60.0, ["face", "solid", "flat"]],
]
## Isle of Man / Ireland (6/12/2026): a country road between grey dry-stone walls and hedges, ash trees and gorse on the
## hills, sheep and hay bales in the meadows, white cottages, stone houses and colourful pubs.
const ISLE_OF_MAN := [
	["nostro_frassino", [], 10.0, 13.0, 140, 12.0, 90.0, ["plant", "solid"]],
	["nostro_ginestrone", [], 1.5, 2.0, 180, 10.0, 50.0, ["plant", "noshadow"]],
	["nostro_siepe", [], 1.7, 1.7, 220, 9.2, 9.8, ["face", "noshadow"]],
	["nostro_muretto_grigio", [], 1.0, 1.0, 320, 9.2, 9.8, ["face", "noshadow"]],
	["nostro_pecora", [], 1.0, 1.0, 70, 14.0, 60.0, ["noshadow"]],
	["nostro_balla_fieno", [], 1.5, 1.5, 40, 14.0, 50.0, ["noshadow"]],
	["nostro_cottage_irlandese_001", [], 4.84, 4.84, 2, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_cottage_irlandese_002", [], 4.84, 4.84, 2, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_cottage_irlandese_003", [], 4.84, 4.84, 2, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_pietra_manx_001", [], 7.84, 7.84, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_pietra_manx_002", [], 7.84, 7.84, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_pietra_manx_003", [], 7.84, 7.84, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_pub_irlandese_001", [], 8.34, 8.34, 1, 18.0, 35.0, ["face", "solid", "flat"]],
	["nostro_pub_irlandese_002", [], 8.34, 8.34, 1, 18.0, 35.0, ["face", "solid", "flat"]],
	["nostro_pub_irlandese_003", [], 8.34, 8.34, 1, 18.0, 35.0, ["face", "solid", "flat"]],
]
## Greece (6/12/2026): olive trees, cypresses and pines on the dry hills, oleanders and low walls at the roadside, column
## ruins; whitewashed houses with blue doors, Athenian neoclassical houses and tavernas. The Parthenon is placed by Greece.
## Sydney (6/12 evening): eucalyptus and dry bushes, sandstone boulders, on the harbour apartment blocks and hotel towers, inland
## low houses and bungalows. All our own (eucalyptus in arte/piante_nostre, houses from the modular library).
const SYDNEY := [
	["nostro_eucalipto", [], 15.0, 21.0, 170, 12.0, 90.0, ["plant", "solid"]],
	["bush", [], 0.8, 1.4, 120, 9.5, 40.0, ["plant", "noshadow"]],
	["boulders", [0, 1], 0.9, 2.2, 90, 9.5, 45.0, ["noshadow"]],
	["rock_moss", [0, 1, 2, 3, 4, 5], 0.6, 1.8, 90, 9.5, 50.0, ["noshadow"]],
	["nostro_hotel_torre_001", [], 33.0, 33.0, 3, 24.0, 60.0, ["face", "solid", "flat"]],
	["nostro_hotel_torre_002", [], 42.0, 42.0, 3, 24.0, 60.0, ["face", "solid", "flat"]],
	["nostro_palazzo_residenziale_001", [], 18.0, 18.0, 5, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_palazzo_residenziale_002", [], 15.0, 15.0, 5, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_bungalow_001", [], 6.04, 6.04, 4, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_bungalow_002", [], 6.04, 6.04, 4, 18.0, 45.0, ["face", "solid", "flat"]],
]
## 6/12 evening (Stefano: "Dubai and desert"): glass skyscrapers and hotel towers only in the city (Dubai._zona_ok), in the
## desert dry shrubs, tufts and low boulders on the sand.
const DUBAI := [
	["nostro_torre_tokyo_001", [], 51.0, 51.0, 5, 40.0, 90.0, ["face", "solid", "flat", "citta"]],
	["nostro_torre_tokyo_002", [], 63.0, 63.0, 5, 40.0, 90.0, ["face", "solid", "flat", "citta"]],
	["nostro_torre_tokyo_003", [], 66.0, 66.0, 5, 40.0, 90.0, ["face", "solid", "flat", "citta"]],
	["nostro_hotel_torre_001", [], 33.0, 33.0, 8, 24.0, 60.0, ["face", "solid", "flat", "citta"]],
	["nostro_hotel_torre_002", [], 42.0, 42.0, 8, 24.0, 60.0, ["face", "solid", "flat", "citta"]],
	["nostro_palazzo_residenziale_001", [], 18.0, 18.0, 10, 18.0, 40.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["nostro_palazzo_residenziale_002", [], 15.0, 15.0, 10, 18.0, 40.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["grass_patches", [0, 1], 0.5, 1.0, 160, 9.0, 60.0, ["noshadow"]],
	["shrub", [], 0.5, 0.9, 90, 9.0, 40.0, ["noshadow"]],
	["bush", [], 0.6, 1.0, 60, 9.5, 40.0, ["noshadow"]],
	["boulders", [0, 1], 0.6, 1.4, 40, 9.5, 60.0, ["noshadow"]],
]
const GREECE := [
	["nostro_ulivo", [], 5.0, 7.0, 150, 11.0, 80.0, ["plant", "solid"]],
	["nostro_cipresso", [], 9.0, 14.0, 80, 11.0, 70.0, ["plant", "solid"]],
	["nostro_pino_domestico", [], 11.0, 15.0, 70, 12.0, 90.0, ["plant", "solid"]],
	["nostro_oleandro", [], 2.2, 3.0, 120, 9.5, 30.0, ["plant", "noshadow"]],
	["nostro_muretto", [], 0.8, 0.8, 200, 9.2, 9.8, ["face", "noshadow"]],
	["nostro_colonna_rovina", [], 2.9, 2.9, 8, 14.0, 40.0, ["solid"]],
	["nostro_casa_cicladica_001", [], 6.56, 6.56, 3, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_cicladica_002", [], 6.56, 6.56, 3, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_cicladica_003", [], 3.56, 3.56, 3, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_neoclassica_001", [], 11.34, 11.34, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_neoclassica_002", [], 8.34, 8.34, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_neoclassica_003", [], 11.34, 11.34, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_taverna_greca_001", [], 3.56, 3.56, 1, 18.0, 35.0, ["face", "solid", "flat"]],
	["nostro_taverna_greca_002", [], 3.56, 3.56, 1, 18.0, 35.0, ["face", "solid", "flat"]],
	["nostro_taverna_greca_003", [], 3.56, 3.56, 1, 18.0, 35.0, ["face", "solid", "flat"]],
]
## Tokyo / ancient Japan (6/12/2026): cherry trees in blossom, pines and cypresses, stone lanterns at the roadside, a few
## torii; dark wooden machiya, traditional houses and Tokyo apartment blocks with their signs. The pagoda is placed by JapanTokyo.
const TOKYO := [
	["nostro_ciliegio", [], 7.0, 9.0, 160, 11.0, 70.0, ["plant", "solid"]],
	["nostro_pino_domestico", [], 9.0, 13.0, 60, 12.0, 90.0, ["plant", "solid"]],
	["nostro_cipresso", [], 9.0, 13.0, 40, 12.0, 70.0, ["plant", "solid"]],
	["nostro_lanterna_pietra", [], 2.0, 2.0, 120, 9.4, 9.8, ["face", "noshadow"]],
	["nostro_torii", [], 6.6, 6.6, 6, 14.0, 30.0, ["face", "solid"]],
	["nostro_machiya_001", [], 8.34, 8.34, 2, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_machiya_002", [], 8.34, 8.34, 2, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_machiya_003", [], 8.34, 8.34, 2, 18.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_giapponese_001", [], 7.84, 7.84, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_giapponese_002", [], 5.34, 5.34, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	["nostro_casa_giapponese_003", [], 8.34, 8.34, 2, 20.0, 50.0, ["face", "solid", "flat"]],
	# 6/12 evening (Stefano: "I would start Tokyo from the modern city, and run 70% of the lap through it"): the modern
	# city (JapanTokyo._zona_ok keeps it in the 70% of the lap around the start): RAMEN apartment blocks in the front row, KARAOKE
	# and SUSHI buildings, glass skyscrapers in the second row. Machiya, houses, torii and lanterns only in the rest of the lap.
	["nostro_negozio_tokyo_001", [], 9.56, 9.56, 34, 15.0, 26.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["nostro_negozio_tokyo_002", [], 9.56, 9.56, 34, 15.0, 26.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["nostro_negozio_tokyo_003", [], 9.56, 9.56, 34, 15.0, 26.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["nostro_palazzo_tokyo_sushi_001", [], 15.56, 15.56, 20, 15.0, 30.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["nostro_palazzo_tokyo_sushi_002", [], 15.56, 15.56, 20, 15.0, 30.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["nostro_palazzo_tokyo_sushi_003", [], 18.0, 18.0, 20, 15.0, 30.0, ["face", "solid", "flat", "citta", "noshadow"]],
	["nostro_palazzo_tokyo_001", [], 33.0, 33.0, 14, 18.0, 45.0, ["face", "solid", "flat", "citta"]],
	["nostro_palazzo_tokyo_002", [], 33.0, 33.0, 14, 18.0, 45.0, ["face", "solid", "flat", "citta"]],
	["nostro_palazzo_tokyo_003", [], 24.56, 24.56, 14, 18.0, 45.0, ["face", "solid", "flat", "citta"]],
	["nostro_torre_tokyo_001", [], 51.0, 51.0, 3, 40.0, 90.0, ["face", "solid", "flat", "citta"]],
	["nostro_torre_tokyo_002", [], 63.0, 63.0, 3, 40.0, 90.0, ["face", "solid", "flat", "citta"]],
	["nostro_torre_tokyo_003", [], 66.0, 66.0, 3, 40.0, 90.0, ["face", "solid", "flat", "citta"]],
]
## Lakes: broadleaf and conifer woods on the hills, bushes and rocks on the shore.
## Nitro-Races 4/12/2026 evening: ITALIAN LAKES KIT all our own: cypresses, olive trees, oleanders and potted lemon trees, cast-iron
## lakefront street lamps and the bell tower (the villas and village houses are placed by ItalianLakes._paese, boats and jetties by _porticciolo).
const LAKES := [
	["nostro_cipresso", [], 9.0, 14.0, 70, 12.0, 90.0, ["plant", "solid"]],
	["nostro_ulivo", [], 5.0, 7.0, 70, 12.0, 80.0, ["plant", "solid"]],
	["nostro_albero", [], 8.0, 12.0, 50, 15.0, 110.0, ["plant", "solid"]],
	["nostro_oleandro", [], 2.2, 3.0, 70, 10.0, 30.0, ["plant", "noshadow"]],
	["nostro_limone_vaso", [], 1.6, 1.8, 16, 10.0, 13.0, ["plant", "noshadow", "loose"]],
	["nostro_lampione", [], 4.2, 4.2, 50, 9.6, 10.2, ["face", "noshadow"]],
	["nostro_campanile_lago_001", [], 19.34, 19.34, 1, 24.0, 40.0, ["face", "solid", "flat"]],
	["nostro_campanile_lago_005", [], 22.34, 22.34, 1, 24.0, 40.0, ["face", "solid", "flat"]],
	["bush", [], 0.8, 1.4, 120, 9.5, 40.0, ["plant", "noshadow"]],
	["grass_patches", [0, 1], 0.5, 0.9, 200, 9.0, 35.0, ["plant", "noshadow"]],
	["rock_moss", [0, 1, 2, 3, 4, 5], 0.6, 1.6, 70, 9.5, 50.0, ["noshadow"]],
	["boulders", [0, 1], 0.7, 1.4, 40, 9.5, 40.0, ["noshadow"]],
	["picnic_table", [], 0.75, 0.75, 8, 11.0, 15.0, ["flat", "noshadow", "plant"]],
]
## Finland: dense conifer forest, logs, rocks, a few wooden houses (all snowy, no green grass).
## Nitro-Races 4/12/2026: RALLY FINLAND KIT all our own: snowy firs and birches, woodpiles (arte/piante_nostre),
## Finnish houses of red or yellow wood, saunas and sheds with snowy roofs (modular library, assets/edifici_nostri).
## The houses have their real height (measured), so as not to stretch them.
const FINLAND := [
	["nostro_abete_neve", [], 10.0, 18.0, 160, 12.0, 120.0, ["plant", "solid"]],
	["nostro_abete_neve", [], 6.0, 11.0, 140, 12.0, 120.0, ["plant"]],
	["nostro_betulla_neve", [], 8.0, 12.0, 60, 11.0, 90.0, ["plant", "solid"]],
	["nostro_abete_neve", [], 1.2, 3.0, 120, 10.0, 60.0, ["plant", "noshadow"]],
	["stump", [], 0.5, 0.8, 40, 10.0, 40.0, ["plant", "noshadow"]],
	["rock_moss", [0, 1, 2, 3, 4, 5], 0.6, 1.6, 60, 9.5, 50.0, ["noshadow"]],
	["boulders", [0, 1], 0.7, 1.4, 40, 9.5, 40.0, ["noshadow"]],
	["nostro_casa_finlandese_001", [], 7.84, 7.84, 1, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_finlandese_002", [], 7.84, 7.84, 1, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_finlandese_003", [], 7.84, 7.84, 1, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_finlandese_004", [], 7.34, 7.34, 1, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_finlandese_007", [], 4.84, 4.84, 1, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_casa_finlandese_008", [], 4.34, 4.34, 1, 22.0, 45.0, ["face", "solid", "flat"]],
	["nostro_sauna_001", [], 4.34, 4.34, 1, 20.0, 40.0, ["face", "solid", "flat"]],
	["nostro_sauna_002", [], 4.34, 4.34, 1, 20.0, 40.0, ["face", "solid", "flat"]],
	["nostro_capanno_001", [], 4.34, 4.34, 1, 20.0, 40.0, ["face", "solid", "flat"]],
	["nostro_capanno_002", [], 4.34, 4.34, 1, 20.0, 40.0, ["face", "solid", "flat"]],
	["nostro_catasta", [], 1.3, 1.3, 14, 11.0, 30.0, ["face", "solid", "flat", "noshadow"]],
	["mailbox", [], 1.25, 1.25, 8, 9.6, 10.2, ["face", "loose", "noshadow"]],
]
## New Delhi: clutter between the houses, bins, tyres, containers; on the hills bushes and rocks.
const DELHI := [
	["trashbag", [], 0.6, 0.8, 80, 9.2, 11.0, ["noshadow"]],
	["tyre", [], 0.7, 0.7, 30, 9.2, 12.0, ["noshadow"]],
	["barrels_pack", [5, 6, 8, 9], 1.0, 1.0, 30, 9.2, 12.0, ["noshadow", "loose"]],
	["propane", [], 1.1, 1.1, 14, 9.2, 12.0, ["noshadow", "loose"]],
	["dumpster", [0], 1.4, 1.4, 16, 9.4, 11.0, ["face", "solid", "noshadow"]],
	["container", [], 2.6, 2.6, 6, 20.0, 50.0, ["solid", "flat"]],
	["bush", [], 0.7, 1.2, 140, 10.0, 50.0, ["plant", "noshadow"]],
	["grass_patches", [0, 1], 0.5, 0.9, 160, 9.0, 40.0, ["plant", "noshadow"]],
	["boulders", [0, 1], 0.8, 1.8, 60, 9.5, 50.0, ["noshadow"]],
	["rock_face", [], 4.0, 7.0, 12, 14.0, 60.0, ["solid", "sink", "noshadow"]],
	# Nitro-Races 4/12/2026 (New Delhi kit): neighbourhood shrines and neem trees along the road
	["nostro_tempietto", [], 7.9, 7.9, 4, 14.0, 30.0, ["face", "solid", "flat"]],
	["nostro_neem", [], 7.0, 10.0, 30, 12.0, 60.0, ["plant", "solid"]],
]

## Power line on one side of the road: pole every SPAN metres or so, cables between them.
const POLE := "power_pole"
const POLE_HEIGHT := 11.5


## level id -> kit and power line.
static func dress(t: Mountain, level: String) -> void:
	if OS.has_environment("NO_ROADSIDE"):
		return  # for before/after measurements
	var r := Roadside.new()
	r._t = t
	r._rng.seed = t.rng_seed + 2026
	r._collect_occupied()
	match level:
		"mountain":
			r._kit(_nostri(MOUNTAIN))
			r._power_line(1.0, 10.5)
		"coast":
			r._kit(_nostri(COAST))
			r._power_line(-1.0, 10.5)
		"desert":
			r._kit(_nostri(DESERT))
			r._power_line(1.0, 12.0)
			r._power_line(-1.0, 16.0)
		"highway":   # 6/12: Autobahn Black Forest (second carriageway on the left), no more power line
			r._kit(_nostri(HIGHWAY))
		"lakes":
			r._kit(_nostri(LAKES))
		"finland":
			r._kit(_nostri(FINLAND))
		"riviera":
			r._kit(_nostri(RIVIERA))
		"isleofman":
			r._kit(_nostri(ISLE_OF_MAN))
		"greece":
			r._kit(_nostri(GREECE))
		"tokyo":
			r._kit(_nostri(TOKYO))
		"sydney":
			r._kit(_nostri(SYDNEY))
		"dubai":
			r._kit(_nostri(DUBAI))
		"delhi":
			r._kit(_nostri(DELHI))
			# 10/12: poles on the pavement, in front of the houses that are now flush with the road (facade at 9 m)
			r._power_line(1.0, 7.6)
			r._power_line(-1.0, 7.6)
		"night":
			r._sidewalks(NIGHT_SIDEWALK)
			r._kit(_nostri(NIGHT_YARDS))
	r._flush()


var _t: Mountain
var _rng := RandomNumberGenerator.new()
var _occ := {}  # Vector2i cell (8 m) -> [[Vector2 centre, radius], ...]
var _batches := {}  # [model, piece, chunk, shadow] -> transforms
var _body: StaticBody3D
var _rocce := {}      # our own rocks collected from the kits (Rocce.aggiungi), drawn in _flush


# ---------- Free space ----------

static func _cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))


func _occupy(p: Vector2, r: float) -> void:
	var c := _cell(p)
	if not _occ.has(c):
		_occ[c] = []
	_occ[c].append([p, r])


func _clear(p: Vector2, r: float) -> bool:
	var c := _cell(p)
	var reach := ceili((r + 20.0) / 8.0)
	for dx in range(-reach, reach + 1):
		for dz in range(-reach, reach + 1):
			for o in _occ.get(c + Vector2i(dx, dz), []):
				if (o[0] as Vector2).distance_to(p) < r + float(o[1]):
					return false
	return true


## Everything the level already placed with a collision (houses, trunks, ramps, signs...).
func _collect_occupied() -> void:
	for col in _t.find_children("*", "CollisionShape3D", true, false):
		var cs := col as CollisionShape3D
		var xf := cs.global_transform if cs.is_inside_tree() else cs.transform
		var p := xf.origin
		var r := 1.0
		if cs.shape is BoxShape3D:
			# A row of circles along the long side: a single circle round a long building
			# would also cover the sidewalk in front of it.
			var s := (cs.shape as BoxShape3D).size
			var ax := xf.basis.x.normalized()
			var az := xf.basis.z.normalized()
			var long_x := s.x >= s.z
			var long := s.x if long_x else s.z
			var short := s.z if long_x else s.x
			if long > 120.0:
				continue
			var dir := ax if long_x else az
			var count := maxi(1, ceili(long / maxf(short, 0.5)))
			for i in count:
				var c := p + dir * ((i + 0.5) / count - 0.5) * long
				_occupy(Vector2(c.x, c.z), maxf(short, long / count) * 0.55)
			continue
		elif cs.shape is CylinderShape3D:
			r = (cs.shape as CylinderShape3D).radius
		elif cs.shape is SphereShape3D:
			r = (cs.shape as SphereShape3D).radius
		else:
			continue  # terrain and road meshes
		if r > 60.0:
			continue
		_occupy(Vector2(p.x, p.z), r)


# ---------- Placing ----------

func _kit(kit: Array) -> void:
	for e in kit:
		_entry(e)


## Size of a piece (or of the whole model) in its own units.
static func _box(model: String, piece: int) -> AABB:
	if piece < 0:
		Scenery.parts(DIR + model, 1.0)
		return Scenery._bounds[DIR + model]
	return Scenery.pieces(DIR + model)[piece]["box"]


func _entry(e: Array) -> void:
	var model: String = e[0]
	var roccia: bool = Rocce.KIT.has(model)      # 8/12: our own 3D rocks instead of the downloaded models
	if not roccia and not Scenery.exists(DIR + model):
		return
	var pieces: Array = e[1]
	var flags: Array = e[7]
	var want: int = maxi(1, roundi(int(e[4]) * Perf.density()))
	# 6/12/2026: the routes are 13-15 km long (the circuits 2-4): the kit grows with the road (up to 4 times),
	# otherwise the same objects scattered on a road 5 times longer would seem to have disappeared. Unique houses stay 1.
	if _t.aperta and int(e[4]) > 1:
		want = roundi(want * clampf(_t.pts.size() * Mountain.SAMPLE_STEP / 3000.0, 1.0, 4.0))
	var n := _t.pts.size()
	var placed := 0
	var tries := 0
	while placed < want and tries < want * 40:
		tries += 1
		var piece: int = pieces[_rng.randi() % pieces.size()] if not pieces.is_empty() else -1
		if roccia: piece = Rocce.scegli(_rng, Rocce.KIT[model])
		var box := Rocce.forma(piece).get_aabb() if roccia else _box(model, piece)
		var s := _rng.randf_range(e[2], e[3]) / maxf(box.size.y, 0.001)
		var half := Vector2(box.size.x, box.size.z) * s / 2.0
		var radius := half.length() * (0.8 if "solid" in flags else 0.6)
		var k := _rng.randi() % n
		# 6/12 evening: a level can say in which part of the lap a model goes (Tokyo: modern / traditional city)
		if _t.has_method("_zona_ok") and not _t._zona_ok(model, k):
			continue
		var side := 1.0 if _rng.randf() < 0.5 else -1.0
		var dist := _rng.randf_range(e[5], e[6])
		var right := _t._right(k) * side
		# Big models keep their whole footprint off the asphalt.
		var centre := _t.pts[k] + right * (dist + (half.y if "face" in flags else 0.0))
		var p2 := Vector2(centre.x, centre.z)
		if _t._road_dist_at(centre.x, centre.z) < minf(e[5], dist) - 0.5:
			continue  # another stretch of road is closer
		if not _clear(p2, radius):
			continue
		var h := _t.ground_height(centre.x, centre.z)
		var lo := h
		var hi := h
		for o in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
			var g := _t.ground_height(centre.x + o.x * half.x, centre.z + o.y * half.y)
			lo = minf(lo, g)
			hi = maxf(hi, g)
		if hi - lo > (1.2 if "flat" in flags else 3.0):
			continue
		# 6/12: a level can keep an area free (Greece: the view from the straight to the Parthenon)
		if _t.has_method("_kit_ok") and not _t._kit_ok(centre.x, centre.z):
			continue
		if "plant" in flags and not _t._plant_ok(centre.x, centre.z, h):
			continue
		var basis: Basis
		if "face" in flags:
			basis = Basis.looking_at(right, Vector3.UP)  # model front (+z) towards the road
		else:
			basis = Basis(Vector3.UP, _rng.randf() * TAU)
		var ground := lo if ("solid" in flags or "flat" in flags) else h
		if "sink" in flags:
			ground = lo - box.size.y * s * 0.2
		var xf := Transform3D(basis.scaled(Vector3.ONE * s), Vector3(centre.x, ground - 0.05, centre.z))
		_occupy(p2, radius)
		if roccia:
			Rocce.aggiungi(_rocce, piece, xf)
			if "solid" in flags or box.size.y * s > 1.4:
				if _body == null:
					_body = StaticBody3D.new()
					_t.add_child(_body)
				var cil := CylinderShape3D.new()
				cil.radius = half.length() * 0.6
				cil.height = minf(box.size.y * s, 10.0)
				var col := CollisionShape3D.new()
				col.shape = cil
				col.position = xf.origin + Vector3(0, cil.height / 2.0, 0)
				_body.add_child(col)
			placed += 1
			continue
		_add(model, piece, xf, box, s, flags)
		placed += 1
	if OS.has_environment("ROADSIDE_DEBUG"):
		print("roadside %s: %d/%d" % [model, placed, want])


## Sidewalk furniture of the night city: between the kerb and the building fronts.
func _sidewalks(kit: Array) -> void:
	var front := Mountain.RAIL_OFFSET + NightCity.SIDEWALK
	for e in kit:
		var list: Array = (e as Array).duplicate()
		list[5] = Mountain.RAIL_OFFSET + 0.8   # Tropical Race (4/12): outside the shoulder (before at 7.2 m: on the asphalt of the corners)
		list[6] = front - 1.0
		_entry(list)


func _add(model: String, piece: int, xf: Transform3D, box: AABB, s: float, flags: Array) -> void:
	if "loose" in flags:
		_loose(model, piece, xf, box, s)
		return
	var key := [model, piece, Vector2i(floori(xf.origin.x / CHUNK), floori(xf.origin.z / CHUNK)), not ("noshadow" in flags), flags]
	if not _batches.has(key):
		_batches[key] = []
	_batches[key].append(xf)
	_scritta_insegna(model, xf, box, s)
	if "solid" in flags and "flat" in flags and "face" in flags:
		_piazzola(model, xf, box, s, "citta" in flags)
	if "solid" in flags:
		if _body == null:
			_body = StaticBody3D.new()
			_t.add_child(_body)
		var col := CollisionShape3D.new()
		var size := box.size * s
		# Tropical Race (4/12): trees have collision only on the trunk. Before they had a box as big as
		# the whole crown (up to 9 x 12 x 9 m): an invisible wall around the leaves, even at the roadside.
		var albero := not ("face" in flags) and not ("sink" in flags) and ("plant" in flags or model in ["oak", "trees_collection", "oak_set"])
		if albero:
			var tr := CylinderShape3D.new()
			tr.radius = clampf(minf(size.x, size.z) * 0.05, 0.25, 0.45)
			tr.height = minf(size.y, 4.0)
			col.shape = tr
			col.position = xf.origin + Vector3(0, tr.height / 2.0, 0)
		elif size.y > 3.0 * maxf(size.x, size.z):  # poles and trunks
			var c := CylinderShape3D.new()
			c.radius = clampf(minf(size.x, size.z) * 0.15, 0.25, 0.6)
			c.height = minf(size.y, 4.0)
			col.shape = c
			col.position = xf.origin + Vector3(0, c.height / 2.0, 0)
		else:
			var b := BoxShape3D.new()
			b.size = Vector3(size.x * 0.9, minf(size.y, 12.0), size.z * 0.9)
			col.shape = b
			col.transform = Transform3D(xf.basis.orthonormalized(), xf.origin + Vector3(0, b.size.y / 2.0, 0))
		_body.add_child(col)


## 6/12 evening: the lettering of the big signs (house library: "insegna_testo", which the glb does not contain) as Label3D
## in the middle of the top floor, as in libreria_modulare/godot/prova_casa.gd. Floor plans of the models: case/<model>.json.
const SCRITTE := [["palazzo_tokyo_sushi", "SUSHI"], ["palazzo_tokyo", "KARAOKE"], ["negozio_tokyo", "RAMEN"]]
const PIANI := {"palazzo_tokyo_001": 10, "palazzo_tokyo_002": 10, "palazzo_tokyo_003": 8, "palazzo_tokyo_sushi_001": 5,
	"palazzo_tokyo_sushi_002": 5, "palazzo_tokyo_sushi_003": 5, "negozio_tokyo_001": 3, "negozio_tokyo_002": 3,
	"negozio_tokyo_003": 3}

## 6/12 night (Stefano: "all those ramen and sushi signs are definitely too many, let's keep only 4/5, for the rest
## random words but written in Japanese ideograms, and maybe neon lights and screens that project images").
## Only the first INGLESI stay in English; the other signs are real Japanese words (shops, districts, things).
## Under each lettering a neon tube; apartment blocks and low buildings also have a vertical sign with two neon tubes at the sides;
## the tall buildings have a giant screen and neon on the corners.
const INGLESI := {"RAMEN": 2, "SUSHI": 2, "KARAOKE": 1}
const PAROLE := ["東京", "新宿", "渋谷", "銀座", "居酒屋", "薬局", "書店", "銀行", "花屋", "温泉", "映画", "写真", "喫茶", "珈琲",
	"百貨店", "焼肉", "天ぷら", "ホテル", "カメラ", "ゲーム", "時計", "音楽", "電気", "酒", "茶", "本", "夢", "光", "星", "桜",
	"カラオケ", "ラーメン", "パチンコ", "タクシー", "コンビニ", "不動産", "歯科", "美容室", "焼鳥", "うどん", "そば", "弁当"]
const NEON := [Color(1.0, 0.2, 0.5), Color(0.2, 0.9, 1.0), Color(1.0, 0.85, 0.2), Color(0.5, 1.0, 0.4),
	Color(1.0, 0.45, 0.15), Color(0.78, 0.5, 1.0), Color(1.0, 1.0, 1.0)]
const SCHERMI := [[1, 2, 3], [4, 5, 6], [2, 5, 1]]   # assets/schermi/schermo_N.png
var _inglesi_messe := {}
var _rng_insegne := RandomNumberGenerator.new()   # separate: it does not shift the placement of the houses
var _neon: Array = []            # [Transform3D of the box (already scaled), Color]
var _mat_schermi: Array = []
static var _font_jp: Font

static func font_giapponese() -> Font:
	if _font_jp == null:
		# System font (on Windows Yu Gothic / Meiryo): no font file is shipped with the game.
		var f := SystemFont.new()
		f.font_names = PackedStringArray(["Yu Gothic UI", "Yu Gothic", "Meiryo", "MS Gothic", "Noto Sans CJK JP", "Noto Sans JP", "Hiragino Sans"])
		f.font_weight = 700
		_font_jp = f
	return _font_jp


func _barra(base: Transform3D, centro: Vector3, misura: Vector3, col: Color) -> void:
	_neon.append([base * Transform3D(Basis.from_scale(misura), centro), col])


func _etichetta(base: Transform3D, pos: Vector3, testo: String, grande: int, col: Color) -> void:
	var t := Label3D.new()
	t.text = testo
	if testo.unicode_at(0) > 255:
		t.font = font_giapponese()
	t.font_size = grande
	t.pixel_size = 0.0125
	t.outline_size = 24
	t.modulate = col
	t.outline_modulate = Color(0.07, 0.05, 0.08)
	t.shaded = false
	t.double_sided = false
	t.visibility_range_end = 220.0
	t.transform = base * Transform3D(Basis.IDENTITY, pos)
	_t.add_child(t)


func _scritta_insegna(model: String, xf: Transform3D, box: AABB, s: float) -> void:
	var nome := model.trim_prefix("nostro_")
	if not PIANI.has(nome):
		return
	if _neon.is_empty():
		_rng_insegne.seed = _t.rng_seed + 77
	var r := _rng_insegne
	var testo := ""
	for c in SCRITTE:
		if String(c[0]) in nome:
			testo = c[1]
			break
	var messe: int = _inglesi_messe.get(testo, 0)
	if messe < int(INGLESI.get(testo, 0)):
		_inglesi_messe[testo] = messe + 1
	else:
		testo = PAROLE[r.randi() % PAROLE.size()]
	var col: Color = NEON[r.randi() % NEON.size()]
	var base := Transform3D(xf.basis.orthonormalized(), xf.origin)
	var largo := box.size.x * s
	var alto := int(PIANI[nome]) * 3.0 + 0.56                # zoccolo 0,56 m
	var y := alto - 1.5                                      # middle of the top floor
	var z := box.size.z * s / 2.0 - 0.41                     # in front of the front wall (the canopy sticks out 0.79)
	_etichetta(base, Vector3(0, y, z), testo, 128, col)
	_barra(base, Vector3(0, y - 1.15, z), Vector3(minf(largo * 0.7, 9.0), 0.12, 0.1), col)
	var scuro := Color(0.06, 0.05, 0.09)
	if "palazzo_tokyo" in nome and not ("sushi" in nome):
		# giant screen in the middle of the facade, dark frame, neon on the corners
		if _mat_schermi.is_empty():
			for k in SCHERMI.size():
				var m := ShaderMaterial.new()
				m.shader = load("res://arte/shader/schermo.gdshader")
				for q in 3:
					m.set_shader_parameter(["img_a", "img_b", "img_c"][q], load("res://assets/schermi/schermo_%d.png" % SCHERMI[k][q]))
				m.set_shader_parameter("sfasa", k * 0.37)
				_mat_schermi.append(m)
		var w := minf(largo * 0.55, 16.0)
		var h := w * 9.0 / 16.0
		var ys := alto * 0.52
		var quad := QuadMesh.new()
		quad.size = Vector2(w, h)
		var mi := MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = _mat_schermi[r.randi() % _mat_schermi.size()]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 260.0
		mi.transform = base * Transform3D(Basis.IDENTITY, Vector3(0, ys, z + 0.12))
		_t.add_child(mi)
		_barra(base, Vector3(0, ys, z - 0.05), Vector3(w + 0.7, h + 0.7, 0.3), scuro)
		var col2: Color = NEON[r.randi() % NEON.size()]
		for lato: float in [-1.0, 1.0]:
			_barra(base, Vector3(lato * (largo / 2.0 - 0.25), alto / 2.0 + 2.0, z), Vector3(0.14, alto - 5.0, 0.12), col2)
	else:
		# vertical sign: a dark board with the ideograms one under the other and a neon tube on each side
		var parola: String = PAROLE[r.randi() % PAROLE.size()]
		var spazio := y - 1.6 - 3.9                          # from the canopy roof to under the big lettering
		var quante := clampi(int(spazio / 1.2), 2, parola.length())
		parola = parola.substr(0, quante)
		var colonne := PackedStringArray()
		for i in parola.length():
			colonne.append(parola.substr(i, 1))
		var lato := 1.0 if r.randf() < 0.5 else -1.0
		var x := lato * (largo / 2.0 - 1.15)
		var hv := quante * 1.2 + 0.5
		var yv := 3.9 + spazio / 2.0
		var col3: Color = NEON[r.randi() % NEON.size()]
		_barra(base, Vector3(x, yv, z - 0.02), Vector3(1.5, hv, 0.14), scuro)
		for b: float in [-1.0, 1.0]:
			_barra(base, Vector3(x + b * 0.82, yv, z), Vector3(0.09, hv, 0.12), col3)
		_etichetta(base, Vector3(x, yv, z + 0.08), "\n".join(colonne), 80, Color(1, 1, 1).lerp(col3, 0.35))


## 6/12 night (Stefano: "the houses sit on the lawn instead of on concrete", on all the tracks): under every
## kit building a concrete pad, a little wider than the footprint, with sides that go down into the terrain.
const SENZA_PIAZZOLA := ["barriera_antirumore", "catasta"]
var _piazzole: SurfaceTool

func _piazzola(model: String, xf: Transform3D, box: AABB, s: float, citta: bool) -> void:
	for no in SENZA_PIAZZOLA:
		if no in model:
			return
	if _piazzole == null:
		_piazzole = SurfaceTool.new()
		_piazzole.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base := Transform3D(xf.basis.orthonormalized(), xf.origin)
	var margine := 2.4 if citta else 1.5
	var c := (box.position + box.size / 2.0) * s
	var mx := box.size.x * s / 2.0 + margine
	var mz := box.size.z * s / 2.0 + margine
	var ang: Array[Vector3] = []
	var piu_alto := -INF
	for o in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p: Vector3 = base * Vector3(c.x + o.x * mx, 0, c.z + o.y * mz)
		piu_alto = maxf(piu_alto, _t.ground_height(p.x, p.z))
		ang.append(p)
	var top := minf(piu_alto, xf.origin.y + 0.45) + 0.05
	for i in 4:
		ang[i].y = top
	var st := _piazzole
	st.set_normal(Vector3.UP)
	for i in [0, 2, 1, 0, 3, 2]:
		st.set_uv(Vector2(ang[i].x, ang[i].z) * 0.25)
		st.add_vertex(ang[i])
	for i in 4:
		var a := ang[i]
		var b := ang[(i + 1) % 4]
		var giu := Vector3(0, 2.5, 0)
		var nrm := (b - a).cross(Vector3.UP).normalized()
		for tri in [[a, b, b - giu, a, b - giu, a - giu], [b, a, a - giu, b, a - giu, b - giu]]:   # in both directions
			for v: Vector3 in tri:
				st.set_normal(nrm)
				st.set_uv(Vector2(v.x + v.z, v.y) * 0.25)
				st.add_vertex(v)


## A light object that cars knock over: a sleeping rigid body (like the cones).
func _loose(model: String, piece: int, xf: Transform3D, box: AABB, s: float) -> void:
	var body := RigidBody3D.new()
	var size := box.size * s
	body.mass = clampf(size.x * size.y * size.z * 60.0, 4.0, 60.0)
	body.can_sleep = true
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size.max(Vector3.ONE * 0.15)
	col.shape = shape
	col.position.y = size.y / 2.0
	body.add_child(col)
	var node: Node3D
	if piece < 0:
		node = Scenery.instance(DIR + model, size.y)
	else:
		node = Scenery.piece_instance(DIR + model, piece, s)
	for g in node.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).visibility_range_end = 220.0
		(g as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(node)
	_t.add_child(body)
	body.global_transform = Transform3D(xf.basis.orthonormalized(), xf.origin + Vector3(0, 0.08, 0))
	body.sleeping = true


## Draws everything batched by _add: one MultiMesh per part, model and square of the map.
func _flush() -> void:
	Rocce.semina(_t, _rocce, _t.tinta_rocce)
	for key in _batches:
		var model: String = key[0]
		var piece: int = key[1]
		var shadow: bool = key[3]
		var xfs: Array = _batches[key]
		var parts: Array
		if piece < 0:
			var box: AABB = _box(model, -1)
			parts = Scenery.parts(DIR + model, box.size.y)  # own units, standing on y = 0
		else:
			parts = Scenery.pieces(DIR + model)[piece]["parts"]
		var size := _box(model, piece).size * (xfs[0] as Transform3D).basis.get_scale().y
		var vis := clampf(size.y * 30.0, 80.0, 500.0)
		# 6/12 evening (FPS): the city buildings (flag "citta") are heavy: they are seen up to 260 m (the skyscrapers 420)
		if "citta" in key[4]:
			vis = 420.0 if size.y > 40.0 else 260.0
		shadow = shadow and size.y > 4.0 and not ("plant" in key[4])
		for part in parts:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = part[0]
			mm.instance_count = xfs.size()
			for i in xfs.size():
				mm.set_instance_transform(i, (xfs[i] as Transform3D) * (part[1] as Transform3D))
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.visibility_range_end = vis
			mmi.name = model
			if not shadow:
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_t.add_child(mmi)
	_batches.clear()
	if _piazzole != null:
		var cemento := StandardMaterial3D.new()
		cemento.albedo_color = Color(0.5, 0.5, 0.52)
		cemento.roughness = 1.0
		cemento.cull_mode = BaseMaterial3D.CULL_DISABLED
		_piazzole.set_material(cemento)
		var mi := MeshInstance3D.new()
		mi.mesh = _piazzole.commit()
		mi.name = "Piazzole"
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_t.add_child(mi)
		_piazzole = null
	if not _neon.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = BoxMesh.new()
		mm.instance_count = _neon.size()
		for i in _neon.size():
			mm.set_instance_transform(i, _neon[i][0])
			mm.set_instance_color(i, _neon[i][1])
		var mat := ShaderMaterial.new()
		mat.shader = load("res://arte/shader/neon.gdshader")
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = mat
		mmi.name = "Neon"
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_t.add_child(mmi)
		_neon.clear()


# ---------- Power line ----------

## Poles about one span apart on one side of the road at `off` metres from the centre, with the
## cables of the model stretched to the next pole. Where the line would cross another stretch of
## road it stops and starts again further on.
func _power_line(side: float, off: float) -> void:
	if not Scenery.exists(DIR + POLE):
		return
	var split := _pole_meshes()
	var span: float = split[2]
	var n := _t.pts.size()
	var poles: Array = []  # Vector3 bases, null for a gap
	var last := Vector3.INF
	for k in n:
		var p := _t.pts[k] + _t._right(k) * side * off
		if last != Vector3.INF and Vector2(p.x - last.x, p.z - last.z).length() < span * 0.98:
			continue
		var ok := _t._road_dist_at(p.x, p.z) > off - 1.5 and _clear(Vector2(p.x, p.z), 0.8)
		if ok:
			p.y = _t.ground_height(p.x, p.z)
			poles.append(p)
			_occupy(Vector2(p.x, p.z), 0.8)
			last = p
		else:
			if not poles.is_empty() and poles[-1] != null:
				poles.append(null)
			last = p
	var pole_xf: Array = []
	var cable_xf: Array = []
	for i in poles.size():
		var p: Variant = poles[i]
		if p == null:
			continue
		var nxt: Variant = poles[(i + 1) % poles.size()]
		var dir: Vector3
		if nxt != null:
			dir = (nxt as Vector3) - (p as Vector3)
		else:
			var prev: Variant = poles[i - 1]
			dir = (p as Vector3) - (prev as Vector3) if prev != null else Vector3.FORWARD
		var flat := Vector3(dir.x, 0, dir.z).normalized()
		var x := Vector3.UP.cross(flat).normalized()
		pole_xf.append(Transform3D(Basis(x, Vector3.UP, flat), p))
		if nxt != null and dir.length() < span * 1.6 and absf(dir.y) < 6.0:
			cable_xf.append(Transform3D(Basis(x, Vector3.UP, dir / span), p))
	_multi(split[0], pole_xf, 350.0, false)
	_multi(split[1], cable_xf, 260.0, false)
	if _body == null:
		_body = StaticBody3D.new()
		_t.add_child(_body)
	for xf in pole_xf:
		var c := CylinderShape3D.new()
		c.radius = 0.3
		c.height = 4.0
		var col := CollisionShape3D.new()
		col.shape = c
		col.position = (xf as Transform3D).origin + Vector3(0, 2.0, 0)
		_body.add_child(col)


func _multi(mesh: Mesh, xfs: Array, vis: float, shadow: bool) -> void:
	# Grouped by squares of the map like the rest.
	var groups := {}
	for xf in xfs:
		var c := Vector2i(floori((xf as Transform3D).origin.x / CHUNK), floori((xf as Transform3D).origin.z / CHUNK))
		if not groups.has(c):
			groups[c] = []
		groups[c].append(xf)
	for c in groups:
		var list: Array = groups[c]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.visibility_range_end = vis
		if not shadow:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_t.add_child(mmi)


static var _split_cache: Array = []


## The power pole model holds a pole and the cables of one span, in one mesh: split them into a
## pole (base at the origin) and cables (starting at the origin, running along +z for `span`).
## Returns [pole mesh, cable mesh, span].
static func _pole_meshes() -> Array:
	if not _split_cache.is_empty():
		return _split_cache
	var parts := Scenery.parts(DIR + POLE, POLE_HEIGHT)
	var box: AABB = Scenery._bounds[DIR + POLE]
	var s := POLE_HEIGHT / box.size.y
	var span := box.size.z * s
	# parts are centred: the pole stands at the -z end.
	var shift := Transform3D(Basis.IDENTITY, Vector3(0, 0, span / 2.0))
	var pole := ArrayMesh.new()
	var cable := ArrayMesh.new()
	for p in parts:
		var mesh: Mesh = p[0]
		var xf: Transform3D = shift * (p[1] as Transform3D)
		for si in mesh.get_surface_count():
			var arr := mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			for i in verts.size():
				verts[i] = xf * verts[i]
				if norms.size() > i:
					norms[i] = (xf.basis * norms[i]).normalized()
			arr[Mesh.ARRAY_VERTEX] = verts
			if norms.size() > 0:
				arr[Mesh.ARRAY_NORMAL] = norms
			arr[Mesh.ARRAY_TANGENT] = null
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var a := PackedInt32Array()
			var b := PackedInt32Array()
			for t in range(0, idx.size(), 3):
				var z := (verts[idx[t]].z + verts[idx[t + 1]].z + verts[idx[t + 2]].z) / 3.0
				var target := a if z < 1.5 else b
				target.append(idx[t])
				target.append(idx[t + 1])
				target.append(idx[t + 2])
			for pair in [[pole, a], [cable, b]]:
				if (pair[1] as PackedInt32Array).is_empty():
					continue
				var copy := arr.duplicate()
				copy[Mesh.ARRAY_INDEX] = pair[1]
				(pair[0] as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, copy)
				var m := (pair[0] as ArrayMesh)
				m.surface_set_material(m.get_surface_count() - 1, mesh.surface_get_material(si))
	_split_cache = [pole, cable, span]
	return _split_cache


## Tropical Race (4/12/2026, Stefano: "let's use everything we have saved"): plants, rocks and houses of the kits
## become OUR OWN: our own plants (arte/piante_nostre) and houses from the modular library (assets/edifici_nostri).
## The rest (letterboxes, booths, tables, petrol pumps, barrels...) stays as it is, in style B2.
const NOSTRI := {
	"palm": "nostro_palma", "pine_tree": "nostro_pino", "oak": "nostro_albero", "oak_set": "nostro_albero",
	"bush": "nostro_cespuglio", "shrub": "nostro_cespuglio", "vegetation_pack": "nostro_felce", "grass_patches": "nostro_felce",
	# 8/12: rocks, boulders, walls and cliffs of the kits are our own 3D rocks (Rocce.KIT, see _entry)
	"suburban_house": "nostro_casa_003", "shabby_house": "nostro_casa_007", "house_mobile": "nostro_bungalow_001",
	"brick_house": "nostro_casa_012", "wooden_house": "nostro_casa_pescatori_002", "rural_set": "nostro_negozio_001",
	"warehouse": "nostro_magazzino_portuale_001", "container_building": "nostro_magazzino_portuale_003",
}
static func _nostri(kit: Array) -> Array:
	var out := []
	for e in kit:
		var m: String = e[0]
		var nuovo: Array = e.duplicate(true)
		if m == "conifer_pack":
			nuovo[0] = "nostro_pino" if (e[1] as Array).has(4) or (e[1] as Array).has(5) else "nostro_cespuglio"; nuovo[1] = []
		elif m == "trees_collection":
			nuovo[0] = "nostro_albero" if float(e[3]) > 6.0 else "nostro_cespuglio"; nuovo[1] = []
		elif NOSTRI.has(m):
			nuovo[0] = NOSTRI[m]; nuovo[1] = []
		out.append(nuovo)
	return out
