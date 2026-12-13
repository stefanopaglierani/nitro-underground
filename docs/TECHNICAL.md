# How Nitro-Racers is built

This document explains **how the game works inside**: the technical choices, why they were
made and how they were checked. It is meant for whoever is evaluating the project (recruiters, developers,
game designers) and wants to understand what is behind the screenshots.

> Context: the game was conceived and directed by Stefano Paglierani, who made every product
> decision and tested every build on phone and PC. The code was written by Claude
> (Anthropic's AI assistant) from his direction. See the [development history](HISTORY.md).
> Nitro-Racers was called Nitro Underground until November 2026; some file names in the code still use the old name.

## Contents

1. [Project numbers](#1-project-numbers)
2. [Architecture](#2-architecture)
3. [Car physics](#3-car-physics)
4. [Rivals, traffic and police](#4-rivals-traffic-and-police)
5. [Circuits written as text maps](#5-circuits-written-as-text-maps)
6. [Graphics: the 2.5D comic style (off since v0.13)](#6-graphics-the-25d-comic-style-off-since-v013)
7. [Audio](#7-audio)
8. [Assets: sources, licences and optimisation](#8-assets-sources-licences-and-optimisation)
9. [Performance on the phone](#9-performance-on-the-phone)
10. [Automated tests and tools](#10-automated-tests-and-tools)
11. [Building and distributing test versions](#11-building-and-distributing-test-versions)

---

## 1. Project numbers

| | |
|---|---|
| Duration | from 27 October to 12 December 2026 (concept → v0.31, then the December work on `prova-pc`) |
| Versions tested on phone or PC | 38 (v0.1 → v0.31), plus test variants, then the December builds tested by Stefano on PC |
| Code (measured 13/12/2026) | ~21,600 lines of GDScript in `scripts/`, ~3,400 of shaders, ~3,300 of tools and tests |
| Races | 14 since December 2026: 10 three-lap circuits from 2.6 to 3.9 km and 4 point-to-point routes from 6.8 to 15.4 km (see the maps in section 5) |
| Cars | 29 in the catalogue (`scripts/car_catalog.gd`), 3 to choose from in the starting garage, the others at the Dealer; traffic and service vehicles |
| Third-party assets | over 120 entries in the licence register (models, textures, sounds), CC0 and CC BY plus the declared exceptions |
| Budget | €0: only free tools and assets |

*Until 11/12/2026 this table described the first five days (v0.11.1); the [history](HISTORY.md) tells every step.*

## 2. Architecture

The game is made with **Godot 4.7** in **GDScript**, with the **Mobile (Vulkan)** renderer on PC (until 22/11/2026 also **Compatibility (OpenGL)** on the phone, removed with the Android version), and **Jolt** physics.
A choice made on the first day: almost everything is **built by code**. The `.tscn` scenes
are two almost empty files (menu and race); roads, terrain, guardrails, trees, cars, interface and
materials are born in the scripts. So everything is readable text, versionable and editable without
opening the editor, which was essential for a project developed in remote sessions.

```mermaid
flowchart LR
    Title["title.gd<br/>waiting page: START"] --> Menu["menu.gd<br/>garage: car, money,<br/>world map → RACE"]
    Menu <--> Dealer["dealer.gd + Tuning<br/>buy, sell, paint,<br/>6 upgrades"]
    Save["SaveGame<br/>user://partita.cfg"] -.-> Menu
    Menu --> Main["main.gd<br/>race rules, laps,<br/>leaderboard, damage, camera"]
    Main --> Track["Track (track.gd)<br/>common interface of the circuits"]
    Track --> Mountain["Mountain<br/>road, terrain, guardrails,<br/>racing line"]
    Mountain --> Coast & Night["NightCity"] & Desert
    Layout["TrackLayout<br/>tracks/*.txt"] --> Mountain
    Scenery["Scenery<br/>realistic roadside models"] --> Mountain
    Main --> Car["Car (RigidBody3D)<br/>player, rivals, police"]
    Car --> CarAudio["CarAudio"]
    Car --> CarModel["CarModel / CarCatalog"]
    Main --> Traffic["TrafficCar<br/>traffic you can hit"]
    Main --> Hud["Hud + Dashboard + Minimap<br/>dashboard, minimap,<br/>loading"]
    Main -.-> Save
    Comic["ComicStyle<br/>toon materials + screen pass"] -.-> Main
```

- **`Track`** is the interface the rest of the game knows: road points, nearest
  point, traffic lanes, advised cornering speed, terrain height. `Mountain`
  implements it, and `Coast`, `NightCity` and `Desert` extend `Mountain` redefining only a few
  "hooks" (terrain, materials, where the trees grow, what is at the roadside). Adding
  a circuit means writing a map and, if needed, a subclass of a few hundred lines.
- **`Car`** is the same class for player, rivals and police: a controller fills in the
  inputs (`in_throttle`, `in_steer`...) and the physics does the rest. The computer's cars therefore drive
  with the same rules as the player, without shortcuts.
- **`CarCatalog`** describes every car (model, top speed, drivetrain, name) and the garage.

### From the START page to the race, and progress (v0.17-v0.22, updated in December)

- **Waiting page** (`scenes/title.tscn`, `scripts/title.gd`): the first scene of the game, with the
  picture chosen by Stefano and a START button that opens the garage (since 10/12/2026 a new game also asks for the player's name).
- **Starting garage** (`scripts/menu.gd`): the 3D car in the middle, arrows to browse three starting
  cars, SELECT with a two-tap confirmation because **the choice is final**, money, DEALER and START RACE.
  Only the cars on offer are read from disk. Since December the race is chosen on the neon world map.
- **Save** (`scripts/save_game.gd`): owned cars and the one being driven, the colour and upgrades of each,
  money and wins live in a `ConfigFile` (`user://partita.cfg`) with a version number, so an older save is
  brought up to date.
- **Economy** (`scripts/main.gd`, rules decided by Stefano): 2,000 of money at the start. Until December
  every race brought money and reputation; since 4/12/2026 there is no reputation and the prizes go by finishing
  place (since 10/12/2026 8,000/5,000/3,000/1,000 for the first four, none from 5th or after a retirement).
- **Dealer** (v0.19, redone in v0.20, `scripts/dealer.gd`): the car turns on the turntable of the
  showroom picture, always centred whatever the shape of the screen. Sections MY CARS (drive, paint,
  sell if it is not the last one) and FOR SALE; since 11/12/2026 tuning and paint have their own workshop page.
- **Tuning** (`scripts/tuning.gd`): six parts (engine, ECU, exhaust, nitro, brakes, suspension) with
  five levels; taking them all to the maximum costs about twice the car, and every level costs more than
  the previous one. The effects apply to the player's car when the race starts: for example every engine
  level gives +12% force, every brake level +18% braking, every suspension level +7.5% grip. A sold
  car returns about half its price.
- **Minimap** (`scripts/minimap.gd`): the route seen from above, north up, an arrow for the player and
  for the rivals. The track is drawn only once; each frame only the arrows are redrawn, so it costs almost nothing.
- **Loading with the roller door** (`scripts/hud.gd`): over the picture of the garage the roller door rises
  with the percentage. Loading waits at most 0.12 s per step for the door to catch up (`Main.DOOR_WAIT`), so the
  animation adds at most a couple of seconds.

## 3. Car physics

`scripts/car.gd` · test bench `tests/physics_bench.gd`

The car is a **`RigidBody3D`** carried by four wheels simulated by hand, not a ready-made
`VehicleBody3D`, to have full control over its behaviour:

- **Wheels as cylinders projected downwards** (shape cast), not simple rays: a wheel
  that meets a kerb climbs over it instead of slamming into it.
- **Spring-damper suspension** per wheel, with extension damped 1.8 times more than
  compression (like a real shock absorber), so a heavy landing does not throw the car back into the air.
- **Tyres with grip limited by the load** on that wheel, pushing along and across the road:
  under braking the weight goes forward and the rear gets lighter, as in reality.
- **Drive from the driven wheels**: front, rear or all-wheel drive depending on the car
  (`front_drive` from 0 to 1). The front wheels really steer and the car goes where they point.
- **6-speed automatic gearbox** with long ratios and force dropping with the gear
  (`force ~ ratio^0.55`), engine revs from 900 to 7,800 for dashboard and audio.
- **Steering that narrows with speed** (from 38° at walking pace to 9° beyond 160 km/h), and the
  player steers 30% more gently than the rivals (Stefano's request after testing).
- **Handbrake** that takes away part of the rear grip (from 100% to 65%) for
  drifting, and a yaw assist that stays active at 80% even while drifting: the car slides
  sideways but does not spin (v0.22).
- **Brake with an arcade assist** (v0.22): on top of the tyre brakes, a deceleration of 9 m/s²
  at full pedal that does not depend on grip. The tyres share their grip between braking and
  turning, so in a bend the pedal alone braked almost nothing.
- **Nitro** (v0.22): top speed +30%, engine 2.6 times stronger and a push of 5.5 m/s²
  that does not depend on the gear.
- **Weight** (v0.22): the cars weigh 1,800 kg (1.5 times before). Engine, brakes, springs,
  dampers, air resistance and downforce grew by the same factor, so
  driving is the same, but in crashes the car is moved much less. In car-to-car crashes the
  upward push is limited to 1 m/s and roll to 1.5 rad/s, and while the car goes up in the air
  there is 0.8 g of extra gravity: no more flights of several metres.
- **Jumps**: in the air steering does nothing (a car has nothing to turn against); the car
  straightens itself. Take-off, rotations and landing quality are counted.
- **ABS and TCS** (v0.28, R and T keys, on in a new game; `scripts/car.gd`). When off,
  the car drives exactly as before. The measured problem: with the keyboard steering is all or
  nothing, and the rotation assist asked the car to turn up to five times faster
  than the tyres allow at 180 km/h, so the rear stepped out (20-26° of slip).
  - **TCS** (traction and stability): the rotation asked for by the steering is limited to what the
    grip can give at that speed (lateral grip plus downforce, divided by the speed);
    if the car slips by more than 4° the throttle is cut and the nose brought back towards the direction of
    travel; a driven tyre that has no grip left gets no more thrust than what remains after
    cornering. The handbrake turns off the stability part (for 0.6 s until 5/12/2026, now only while it is pulled), so the intended drift remains.
  - **ABS**: under braking the tyre serves the bend first and the brake takes the rest (never less than
    half of what it would have had), and the same stability as TCS keeps the car in line.
  - Each aid says how much it is working (0-1): the HUD (`scripts/aid_panel.gd`) flashes the
    key, fills the bar underneath, counts the interventions and lights the amber label next to the dashboard.

  Test bench, new manoeuvres (`--handling`), 5 cars, 60 ticks, aids off → on:

  | Manoeuvre at 180 km/h | Maximum slip | Speed |
  |---|---|---|
  | Full-lock slalom (0.8 s per side) | 19-24° → 0.2-0.3° | 165-174 → 199-216 km/h after 5 s |
  | Long full-lock bend for 2 s | 24-26° → 0.2-0.3° | 141-145 → 179-184 km/h |
  | Full braking with full lock from 162 km/h | ~14° (below 40 km/h) in both cases | stop 61.6 → 55.8 m |

  The other tests (acceleration, straight braking, jumps, kerbs, falls) give the same numbers with
  the aids on or off. At 30 and 120 ticks the results are the same (slip 0.4° with the
  aids). An effect worth knowing: at full lock above 130 km/h the car turns less tightly (radius
  79 m instead of 40 m at 137 km/h), because before the tighter turn was made by sliding.

**Checked with numbers, not by feel.** The test bench drives a reference car on a
test terrain, measures and prints everything as JSON. It is run at 30, 60 and 120 ticks per second to
check that the physics does not change with the frame rate. Results at 60 ticks (v0.22):

| Test | Result |
|---|---|
| 0-100 km/h | 3.55 s |
| Braking from 144 km/h | 33.4 m in 1.7 s (v0.21: 62.9 m in 3.2 s) |
| Top speed (reference car) | 212.6 km/h |
| Nitro: speed after 3 s from standstill | 146 km/h (v0.21: 91 km/h) |
| Handbrake drift | maximum angle 38°, exits at 95 km/h (v0.21: 84°, 38 km/h) |
| Tight bend at 59 km/h / fast bend at 101 km/h | 1.85 g / 2.09 g lateral |
| Jump from a 15° ramp at 90 km/h | 15.3 m (v0.21: 19.7 m; shorter on purpose, gravity while climbing) |
| Jump from a 25° ramp at 107 km/h | 33.5 m (v0.21: 45.1 m) |
| Tilt on landing | 1.1-3.0° (clean landing, car straight after 4 s) |
| 15 cm kerb at 40 and 90 km/h | cleared in both cases |
| Fall from 8 m | 0.1 m bounce, stopped in 0.2 s, stays upright |
| Head-on crash into a wall at 156 km/h | stopped in half a second |

The same test at different frame rates gives almost identical results, so driving does not change between
a slow phone and a fast one:

| Ticks per second | 0-100 km/h | Braking from 144 km/h | Top speed | 25° jump |
|---|---|---|---|---|
| 30 | 3.60 s | 33.4 m | 212.7 km/h | 33.9 m |
| 60 | 3.55 s | 33.4 m | 212.6 km/h | 33.5 m |
| 120 | 3.52 s | 33.3 m | 212.8 km/h | 33.8 m |

## 4. Rivals, traffic and police

- **Rivals** (`car.gd`, `mountain.gd`): they follow the circuit's **racing line** and
  brake before the bends by reading the advised speed. When there is traffic ahead
  they compute a sideways shift to overtake it on the free side, then return to the line.
  After a hit they lose grip for a moment (`_knocked`), so a crash really unsettles them.
  They take the bends at 92% of the advised speed and, if they do not reach the next point
  of the route for 8 seconds, they are put back on that point.
  Since v0.29: for 6 s after the start they stay in their grid lane; they do not move towards a car
  alongside if less than 3.3 m would remain between the centres (`_keep_side_gap`) and they lift off if they are
  wheel to wheel; they brake in proportion to how much they exceed the advised speed; they countersteer
  when the rear slides by more than 7° (`_catch_slide`); to decide whether there is room to overtake
  they only count the cars ahead on the overtaking line, so they don't block each other.
- **Traffic** (`traffic.gd`): 18 civilian cars (9 in light mode; they were 24 and 12 until v0.27) that are **rigid bodies with the weight of a car**.
  While they drive, a limited push keeps them in lane at their speed: a hit stronger than
  that push moves them, a very strong one spins them and makes them skid under gravity. Any hit from
  a race car stops them for 3 seconds; then they set off by themselves, going around the car that
  blocks them, and return to their lane. If they are upside down, out of the drivers' sight they return to their lane. Separate collision layers stop the traffic
  from behaving like an infinite mass (in Jolt collisions are "one-way").
  Since v0.29 every civilian car predicts where each race car will pass in the next 2.5 s: if
  it will pass at less than 3.4 m it moves 1.4 m to the opposite side and, if it comes the wrong way, slows down.
- **Police** (`main.gd`): called after 20 seconds of racing; crashes raise an alert
  level and the higher it is, the more police cars appear. Each police car chases the first race car it
  meets and switches to the player when he passes within 35 m of it. Arrest if the player stays below
  5 km/h next to a police car for 5 seconds; shaken off if he stays more than 110 m away for 10 seconds.
- **Pause** (`main.gd`, `hud.gd`): the MENU button and the game window losing focus
  stop the scene tree (`get_tree().paused`); only the interface stays active.
- **Countdown timer**: for every stretch between two checkpoints the game computes the ideal time on the
  racing line and allows `ideal time × 1.55 + 4 s`. A stretch full of hairpins gives more
  time than a straight, and leftover time carries over to the next stretch. (Checkpoints and the timer were removed on 6/12/2026: now whoever crosses the line first wins.)
- **Closed world**: since v0.13.1 there are no more guardrails; a car that stays off the road for
  3 seconds, or falls off the mountain,
  is put back on the road.

## 5. Circuits written as text maps

`scripts/track_layout.gd` · maps in `tracks/*.txt` · guide for non-programmers in [`tracks/HOW_TO.md`](../tracks/HOW_TO.md)

Stefano wanted more varied circuits **and to be able to draw them himself without programming**. The solution is a
small language that reads like a satnav, one piece of road per line. It was born with Italian
keywords (`DRITTO`, `TORNANTE`...); since 12/12/2026 the maps are written with the English keywords below, and
the Italian ones are still understood:

```text
# ROUTE 66 - map of the "Desert" circuit
START
STRAIGHT 520            # the very long Route 66 straight
RIGHT 60 220            # very fast sweeping bend
CLIMB 4
S-BEND LEFT 45 70       # inside the canyon
HAIRPIN RIGHT 24        # hairpin at the bottom of the canyon
ELBOW LEFT              # entering the town
...
```

![The maps of the 14 races drawn by tools/map_preview.gd](images/circuit-maps.png)

*The 14 races of December 2026, drawn from their text maps by `tools/map_preview.gd` (measured 13/12/2026):
Caribbean 2.8 km, USA City 2.6 km, Road 66 12.3 km, Alpine Circuit 3.9 km, Autobahn Black Forest 15.4 km,
Italian Lakes 3.1 km, New Delhi 3.0 km, Scandinavian Road 6.8 km, French Riviera 8.0 km, Isle of Man 3.9 km,
Greece 3.6 km, Tokyo 3.2 km, Kangaroo Canyon 3.1 km, Dubai 3.9 km. Road 66, the Autobahn, Scandinavian Road
and the French Riviera are point-to-point routes; the others are 3-lap circuits. The colour shows the altitude,
from yellow (lowest point) to red (highest); the white square is the start.
The maps of the first four circuits (v0.11) are in [v0.11-circuit-maps.png](images/v0.11-circuit-maps.png).*

From the map to the playable circuit:

```mermaid
flowchart LR
    A["tracks/deserto.txt"] --> B["TrackLayout<br/>reads the commands,<br/>closes the loop"]
    B --> C["centre line<br/>one point every 2 m<br/>+ grade"]
    C --> D["road, verges,<br/>road markings"]
    C --> E["block terrain<br/>blended into the road"]
    C --> G["racing line<br/>+ speed per stretch"]
    G --> H["rivals' AI,<br/>checkpoint time,<br/>coloured line on the ground"]
```

- **Automatic loop closing**: the bends are adjusted so that they add up to a full
  turn and the straights lengthened or shortened slightly so that the end meets the start.
  Whoever writes the map doesn't have to do any maths.
- **Racing line**: a band "pulled tight" inside the carriageway with 220 relaxation
  passes (first wide ones to shape the bend, then fine ones to smooth it), so it goes wide before
  the bend, touches the inside and goes wide again. The speed along the line comes from the radius of curvature
  (`v = √(μ·g·r)`), then from a backward pass with braking and a forward one with
  acceleration, repeated twice so that the lap closes. On the asphalt it becomes a dashed
  green (accelerate), yellow (lift off) or red (brake) line.
- **Map check**: `tools/map_preview.gd` draws the map as a PNG and measures the minimum distance
  between different stretches of road (below ~33 m they would overlap), so a mistake shows up
  before starting the game.

### Generated worlds (v0.23)

`scripts/baked_world.gd` is a circuit that builds nothing: it opens a ready-made file
(`assets/worlds/isola_gara.scn`) with terrain, roads, villages, objects and collisions. The file
also contains the `terrain_data`, including the path and heights of the roads: the first one is the
race. The game does not use the code of the tools that created it.

From the road's path the circuit derives start, checkpoints, rivals' route, traffic, police and
back-on-track, like the other `Track`s. It starts with `--level=isola` (small island), `--level=x5`
(big island) or `--level=x5costa` (Coast on the big island); with the phone profile it showed FPS
(current and minimum), memory, video memory, triangles and draw calls on screen, read from Godot's
`Performance` monitors.

Since v0.24 a world too big to fit in memory all at once comes in tiles
(`scripts/tiled_world.gd`): every 320 m tile has a detailed mesh, a light one beyond 480 m
and its collision. The tiles around the camera are read in the background, at most three at a
time, and one is added per frame. On the phone they are 5×5, on PC 7×7.
Since v0.25 the tiles use `shaders/terrain.gdshader` like the hand-made circuits: the red
channel of the vertex colours says how close the terrain is to the road (gravel). The world's objects have
light versions prepared by the tools (LOD), chosen by the engine according to distance.
Since v0.26 a road of the world can be a closed loop: the race is then a lap, with the
finish on the start, and the stopwatch estimates times from the bends (`BakedWorld.drive_time`).

**Tropical island (v0.30)** · `scripts/tropical_island.gd` · `tools/import_isola_tropicale.gd`.
The island from the Unreal period (8×8 km, a volcano of about 600 m, 79 roads totalling 114 km, 250,000 plants and
rocks) was already generated by our generator: the tool brings it into the same tiled format
as Island X5. 256 tiles of 512 m, each with detailed terrain (4 m mesh) up to 760 m and
a light one (16 m) beyond, a heightmap collision, the road pieces that fall within the tile
with their collision, and plants and rocks in 128 m squares: one MultiMesh per type and square, with
light versions (LOD) chosen by the engine. The plants are saved in random order, so the game draws
only part of them (`visible_instance_count`) without redoing the files. On PC 5×5 tiles are read around
the camera. The race is the first 6.5 km of the Coast Road (2:07-2:23 with the autopilot).
The tool must be run **with** a window: without a renderer the MultiMesh positions are not saved.

Measurements on Stefano's PC (i5-8365U, Intel UHD 620, 1920×1080, complete automated race):

| Tropical island | Average FPS (min-max) | Average triangles |
|---|---|---|
| Without plants | 26.9 (23-30) | 526 thousand |
| All 250,000 plants | 14.3 (11-17) | 692 thousand |
| Chosen share (palms and pines 35%, trees 20%, grass 25%, rocks 35%) with shadows | 20.3 (17-26) | 678 thousand |
| **Chosen share without plant shadows (in the game)** | **21.6 (19-25)** | 615 thousand |
| For comparison: Island X5 | 21.6 (19-24) | 578 thousand |

Race loading: about 4.5 s. Files: 80 MB of tiles in the repository.

## 6. Graphics: the 2.5D comic style (off since v0.13)

`scripts/comic_style.gd` · `shaders/stylize.gdshader` and 12 other shaders

> **Since v0.13 (4 November 2026) this style is off** (`ComicStyle.ENABLED = false`): on
> Stefano's phone the game froze while loading and he decided to go back to realistic
> graphics, starting from Godot's basic settings. The description below remains as
> documentation of how it worked. The game later moved to the pastel "B2" style and, on 11/12/2026, to the
> "modern American comic" style (`scripts/stile_fumetto.gd`, see the history).

After trying a realistic style, an anime one and a comic one, Stefano chose the **2.5D
comic** (in the style of recent animated films) as the only style. The game stays 3D, but it is
"drawn":

- **Toon materials**: every material that enters the scene, even ones added later (cars, debris,
  the garage car), is converted to banded lighting with crisp shadows.
- **Ink outline** on the cars.
- **Full-screen pass** (`stylize.gdshader`): colours flattened into bands, ink
  lines where the depth jumps, dotted halftone in the shadows, hatching in the darkest
  areas, and slightly offset red and blue colour plates that grow with distance instead
  of blur (a "misregistered print" effect).
- **Pop-art sky** painted by a shader, **speed lines** at high speed and with nitro.
- **Realistic environments, drawn**: trees, buildings, palm trees, motels are realistic 3D models
  (CC BY) that go through the style, so the result is rich but coherent.
- **Bright night city**: windows lit by a façade shader, pools of light on the asphalt,
  neon and 8 real lights that follow the camera (the first night city had been rejected because it was too dark).
- **Route 66 menu**: an original illustration drawn in SVG (`tools/art/route66.svg`) and
  turned into an image with Chromium.

## 7. Audio

`scripts/car_audio.gd` · `tools/audio/make_engine_sounds.py`

- **V8 engine synthesized from scratch** in Python: 6 looping recordings at 1,000, 2,000, 3,200,
  4,500, 6,000 and 7,600 rpm, each on and off throttle. No external samples, so
  no licensing problem.
- **Real-time mixing**: every frame the two loops closest to the current revs
  are crossfaded and pitched to the exact revs, and the on/off-throttle versions
  are mixed according to the throttle. Checked by recording a video of a game: the
  frequency of the firing pulses follows the revs.
- **Events**: gear change with turbo blow-off, crackles on lift-off, tyres squealing under braking
  and while drifting, nitro, wind, crashes at three strengths, landing thud, siren. The
  recordings are CC0 (Freesound, OpenGameArt), trimmed and normalised with a script.
- The other cars are positioned 3D sounds and switch off beyond a certain distance, to save
  computation on the phone. A limiter on the master bus prevents distortion.

## 8. Assets: sources, licences and optimisation

- **Zero budget and tracked licences**: every file in `assets/` is recorded in
  [`assets/LICENSES.md`](../assets/LICENSES.md) with source, author, link, licence at the date of
  download and changes. The non-commercial exceptions are declared in [`CREDITS.md`](../CREDITS.md).
- **Sources**: Poly Haven (skies, PBR textures), Kenney, OpenGameArt, Freesound (CC0) and
  Sketchfab (CC BY). Since v0.14 all the cars are detailed Sketchfab
  models; since v0.15 only CC BY ones (sellable), with invented names and the separate logos hidden
  by the catalogue (`"hide"`).
- **`Scenery`**: every model is scaled to its real height, set on the ground and **merged into a
  single mesh with one surface per material**. A model made of 123 pieces went from over
  1,000 draw calls to a handful.
- **Textures** of the new landscapes compressed for the GPU (VRAM) and limited to 512-1024 px.
- **`Roadside`** (v0.21, `scripts/roadside.gd`): every circuit has a "kit" of environment models
  (`assets/scenery/env/`) with number of copies, height and distance from the road. The copies are
  scattered along the track where there is room (an occupancy grid that also knows the collisions
  already there), drawn as MultiMesh grouped in 128 m squares, with a visibility
  distance proportional to height and no shadows for plants and small objects. Before entering
  the project the models go through `gltf-transform` (simplification with meshoptimizer, textures
  reduced and in JPEG). The light pole is split into pole and wires, and the wires are strung from one pole
  to the next. `tools/piece_grid.gd` shows the pieces of a pack numbered, to choose them.
- **Separate library**: models downloaded but not used stay out of the exported game thanks to the export
  filters (`export_presets.cfg`), and the full library lives outside the repository.

## 9. Performance on the phone

Until 22/11/2026 the target was a mid-range Android phone (now the game is PC only,
but these choices remain and keep it light on a modest PC too). Some come from real problems
reported by Stefano:

- **Freeze at 69% of loading (v0.10)**: solved by building only the chosen circuit instead of
  everything, loading the car models **in parallel threads** while the level is being built,
  turning 3D off during construction and fixing two causes found in the code: a sky that
  recomputed the reflection map every frame and an unused 2K panorama that ended up in the APK.
- **Loading bar always visible**, because the player must be able to tell whether the game is working or stuck.
- **Memory**: going back to the menu, the race's car models are freed.
- **Pre-baked cars (v0.14)**: `tools/bake_cars.gd` prepares every car on the development computer
  (turned, scaled, wheels separated onto four pivots, pieces welded by material, triangles reduced
  with Godot's LOD generator to about 45 thousand in the garage and 18 thousand in traffic, v0.16) and saves it
  in `assets/cars_baked/<id>.res` (`BakedCar`). The phone loads only that file: preparation
  goes from 50-350 ms to about 10 ms per car on the test bench, and the original models stay out of
  the APK. The menu keeps in memory the car on show, the previous one and the next one, and reads the latter in the background.
  After changing or adding a car in the catalogue the tool must be run again.
- **Light distant cars (v0.16)**: since v0.14 the rivals, the police and 24 traffic vehicles
  are detailed models too, and the phone started stuttering again. Every pre-baked car now also has a
  copy of about 4,000 triangles in a single piece (wheels included, per material); with Godot's
  `visibility_range` that one is shown beyond 25 m, without a shadow, while the player's car always stays
  detailed. Caps up close: 45 thousand triangles in the garage, 30 thousand police, 18 thousand traffic.
- **Block terrain** (32×32 cells) and trees drawn with MultiMesh; guardrails grouped into
  a few physics bodies, so breaking a section rebuilds only a small piece.
- **Phone profile (v0.22, `scripts/perf.gd`)**: v0.21 stuttered a lot on the Galaxy A51. Since
  22/11/2026 the profile only turns on by hand, on PC with `-- --mobile` (useful for weak PCs): 3D is rendered at 62% of the resolution, without MSAA and
  without glow. The sun's shadow is a single map up to 45 m. The view reaches half the distance with
  linear fog. Decorations, trees and grass are halved and disappear at 60% of the distance. The
  traffic is 12 cars, the player's headlight is on only at night and the street lamps lit in the
  city are 3 instead of 8 (in the Compatibility renderer every light redraws what it lights).
  In the same shots triangles drop by 25-39% and draw calls by 21-32%.
- **Generated island (v0.23)**: with the phone profile the PC draws about a million triangles,
  almost twice the Coast, and the world file weighs 45 MB. Never tested on the phone.
- **Measurements**: the screenshot tool prints triangles and draw calls per shot,
  to check the cost of every environment before testing on the phone.

## 10. Automated tests and tools

| Tool | What it is for |
|---|---|
| `tests/physics_bench.gd` | Physics test bench (table above), results as JSON |
| `--autotest` | The player's car drives the whole race by itself with a fixed seed and prints a log; with `--shots=` it saves screenshots |
| `--autotest` (v0.29) | Counts contacts between race cars (at the start, in the race, against the player, with the police, with traffic) in the `CONTACTS` line; `--seed=N` changes the seed, `--testtime=N` the duration. At the start the autopilot keeps its lane for 8 s |
| `tools/map_preview.gd` | Draws the maps and checks the minimum distances |
| `tools/shot.gd` | Screenshots of a circuit from chosen points, with rendering statistics |
| `tools/pack_sheet.gd`, `inspect_glb.gd` | Show the pieces inside a pack of models |
| `tools/air_test.gd` | Tests of behaviour in the air |

Every version was checked with these tools before being delivered, and then tested
by Stefano on the phone: his impressions are the basis of the next version.

## 11. Building and distributing test versions

- **PC only since 22/11/2026**: the Android version was removed (no more APK, Android export
  preset, `apk-prova` workflow and `tools/build_android.sh`). The only export
  preset is "Windows Desktop" (`build/NitroUnderground.exe`, x86_64). Until v0.26 the APKs
  were built in a cloud container with the official templates and signed with `apksig`.
- **Test APK in the cloud (v0.23-v0.26, removed on 22/11/2026 with the Android version)**: at every update of
  `prova-pc` GitHub Actions downloaded Godot 4.7.2 and the Android templates, created a throwaway signing key
  and built the APK (about two and a half minutes). The app was called "Nitro Prova", installed next to the
  real game and had the island as its first race: these changes applied only to that build.
- **Testing on PC without installing anything**: `tools/windows/Gioca-Nitro.bat` downloads Godot and
  the latest build from the `prova-pc` branch, imports it and starts it; it downloads again only when the branch changes.
  It was born because moving a 300 MB APK to the phone every time was the most awkward part of testing.
- **A pull request for every version**, with a description of what changes and how it was checked.

## Tropical Race FPS (04/12/2026)

Measured on Stefano's PC (Intel UHD 620, full screen 1920x1080, OpenGL Compatibility) with the autotest, switching off
one thing at a time with `-- --prova=...` (see `scripts/perf.gd`). Before: Coast 23, Night City 20 on average.
What changed:
- Night City: beyond 150 m the real buildings become boxes with drawn windows (the hotel towers alone made
  3.6 million triangles; `tools/conta_scena.tscn` says what weighs the most).
- 3D image at 85% of the resolution, FXAA instead of 2x MSAA.
- Sun shadows: a single 2048 px map up to 60 m; the terrain casts no shadow.
- Manga outline: not beyond 70 m, no outline on the objects scattered by the thousands.
- Mirror: one image every 4 frames, view up to 160 m.
- Coast houses visible up to 320 m (they were 700), rock walls up to 230 m.
After (average / minimum): Coast 38 / 34, Night City 42 / 35, Mountain 41 / 37, Desert 41 / 35.
