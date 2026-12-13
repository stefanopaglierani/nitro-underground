# Nitro-Racers

_Since 11 December 2026 the game has been called **Nitro-Racers** (first Nitro Underground, then Tropical Race, then Nitro-Races from 4 December)._

**A 3D street-racing game for PC (Windows), built with Godot 4.**
Vehicle physics written from scratch · circuits written as text maps · "modern American comic" look.

![Nitro-Racers: a race on the French Riviera, with the red cliffs and the sea](docs/images/race-riviera.jpg)

[![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478CBF?logo=godotengine&logoColor=white)](https://godotengine.org)
![GDScript](https://img.shields.io/badge/GDScript-~7,500_lines-355570)
![PC](https://img.shields.io/badge/PC-Windows-0078D6?logo=windows&logoColor=white)
![Version](https://img.shields.io/badge/version-0.31_+_December_2026-ff3d8b)
![Status](https://img.shields.io/badge/status-playable_prototype-f5a623)

📖 [Development history](docs/HISTORY.md) · 🛠️ [How it is built](docs/TECHNICAL.md) · 🎨 [Credits and licences](CREDITS.md)

---

## In 30 seconds

- **What it is:** an arcade racer for PC (until 22/11/2026 also for Android phones) in the spirit of street racing: overtaking in
  traffic, nitro, drifts, jumps, damage and rivals who fight for every position. The name, world and
  circuits are original.
- **Who made it:** **Stefano Paglierani** conceived and directed the game: concept, style,
  circuits, cars, controls and every product choice, testing every build on his phone and later on PC.
  The code was written by **Claude** (Anthropic's AI assistant) from his direction.
- **How long it took:** 13 days, from 27 October to 8 November 2026: **33 versions** from the first prototype
  to v0.30, each one tested on phone or PC and improved after the tests. Then, from 22 November
  to 11 December, the move to PC, 14 circuits from around the world, the "modern American comic" style,
  10 cars per race with visible damage and the new interface designed by Stefano.
- **What it shows:** product direction and game design on a real project, a fast
  test → feedback → new version cycle, using artificial intelligence as a development team,
  care for asset licences and for performance on modest hardware.

## Screenshots (December 2026)

| | |
|---|---|
| ![START page](docs/images/menu-start.jpg) | ![Garage with the player's car](docs/images/menu-garage.jpg) |
| *START page with the Nitro-Racers logo* | *Garage: the player's car, money, Dealer and START RACE* |
| ![World map with the 14 races](docs/images/menu-world-map.jpg) | ![Dealer with a car on the turntable](docs/images/menu-dealer.jpg) |
| *The neon world map: the 14 races; the first three are open, the others unlock by winning the previous one* | *Dealer: the cars for sale on the turntable* |
| ![Race on the French Riviera](docs/images/race-riviera.jpg) | ![Race in Tokyo](docs/images/race-tokyo.jpg) |
| *French Riviera: red cliffs, sea, 10 cars and the leaderboard on the right* | *Tokyo: apartment blocks with signs, V3 dashboard and minimap* |
| ![Dubai](docs/images/circuit-dubai.jpg) | ![New Delhi in the rain](docs/images/weather-rain.jpg) |
| *Dubai: the avenue towards the sea* | *New Delhi in the rain: wet asphalt and falling rain* |

_Pictures taken on 13/12/2026 from the `prova-pc` build with the game's own screenshot options, in a
container without a graphics card (OpenGL, 1280×720). The screenshots of v0.11.1 are kept in
[`docs/images/`](docs/images/) with the version in their names (`v0.11.1-*.jpg`)._

<details>
<summary>Earlier versions (November 2026 and v0.11.1)</summary>

| | |
|---|---|
| ![Dealer with the car on the turntable](docs/images/v0.20.4-dealer.jpg) | ![Tuning card over the car](docs/images/v0.20.3-tuning.jpg) |
| *Dealer: the car on the showroom turntable, colours and purchases (v0.20.4)* | *Tuning: six upgrades with five levels (v0.20.3)* |
| ![Waiting page with the START button](docs/images/v0.18-start.jpg) | ![Starting garage with the car choice](docs/images/v0.17-garage.jpg) |
| *Waiting page: the picture chosen by Stefano and the START button (v0.18)* | *Garage: 3 cars, final choice, money and reputation (v0.17)* |
| ![Loading with the garage roller door](docs/images/v0.17-loading.jpg) | ![Coast race with the minimap](docs/images/v0.17-minimap.jpg) |
| *Loading: the roller door rises with the percentage (v0.17)* | *Coast race: minimap with the cars' arrows (v0.17)* |
| ![Coast on the big island](docs/images/v0.26-coast-x5.jpg) | ![The tropical island](docs/images/v0.30-tropical-island.jpg) |
| *Coast on the big island, as a closed loop (v0.26)* | *The tropical island as the first race (v0.30)* |
| ![Route 66 menu with the circuit choice](docs/images/v0.11.1-menu-circuits.jpg) | ![Race on the mountain pass](docs/images/v0.11.1-race-mountain.jpg) |
| *Route 66 menu: original illustration, circuit choice (v0.11.1)* | *Mountain pass in the 2.5D comic style, dropped in v0.13 (v0.11.1)* |
| ![Race in the night city](docs/images/v0.11.1-race-city.jpg) | ![Desert panorama](docs/images/v0.11.1-panorama-desert.jpg) |
| *Night city: lit windows and neon (v0.11.1)* | *Desert: a town with a motel and a petrol station (v0.11.1)* |

</details>

## What's in the game

| | |
|---|---|
| 🏠 **Garage** | After the START page: the player's car, money and the next race; the player types their name at the start of a new game and it appears on the driver badge |
| 🏪 **Dealer and workshop** | The cars for sale on a turntable, a separate workshop page for tuning (engine, ECU, exhaust, nitro, brakes, suspension) and paint |
| 🏁 **14 races** | 3-lap circuits: Caribbean, USA City, Alpine Circuit, Italian Lakes, New Delhi, Isle of Man, Greece, Tokyo, Kangaroo Canyon (Australia), Dubai. Point-to-point routes: Road 66, Autobahn Black Forest, Scandinavian Road (formerly Rally Finland), French Riviera. Each one has its own kit of houses, plants and monuments made by us (December 2026); several circuits have shortcuts and internal roads that count for the lap (USA City, Alpine Circuit with two farms, Italian Lakes on the lakefront, New Delhi with its dense city, its streets and two shortcuts) |
| 🚗 **Cars** | All with a commercial licence (CC BY), with invented names: the rivals drive them too; police cars and traffic vehicles, bus included |
| ⏱️ **Races** | 10 cars: the player and 9 rivals with invented names (since 10/12/2026). The grid starts behind the finish line. Prizes $8000/5000/3000/1000 for the first four. The leaderboard shows the gap to the leader, updated at 33/66/100% of each lap or at 30/60/90% and at the finish on routes, with a green or red arrow. Damage for every car: above 90% at most 40 km/h, at 100% retirement. Countdown with the sounds prepared by Stefano (11/12/2026), B key to get back on the road. Visible damage (dents, scratches, smoke, the hood flying off) and rivals that dodge poles, walls and stopped cars (11/12/2026). Loading pages with a picture of the circuit, the roller door rising and the yellow notches. Races are chosen on a neon world map with the 14 circuits, with an animated preview of the circuit under the map. Whoever crosses the line first wins (no more checkpoints since 6/12/2026), the weather is rolled like a die for every race; the time of day is chosen by clicking its picture or left to the wheel (RANDOM). Garage, dealer, workshop and time-of-day choice use the buttons drawn by Stefano (11/12/2026) |
| 💥 **Real physics** | A rigid body on 4 wheels with suspension, jumps, drifts, traffic that can be hit |
| 🔊 **Audio** | A synthesized V8 engine that follows the revs, gear changes, turbo, tyres, crashes |
| 🎨 **Graphics** | 3D models in the "modern American comic" style (11/12/2026): solid colours, crisp shadows, ink outlines, highlights, one palette per circuit |
| 🗺️ **Circuits as text** | Every track is a file that reads like satnav directions: anyone can draw one |
| 🎮 **Controls** | Keyboard (WASD, Space, left Shift), ABS and TCS switchable with R and T with an intervention light, four camera views with the V key (base, close, hood, low in front of the bumper), V3 digital dashboard (segmented rev counter, speed, gear, SHIFT, damage, ABS/TCS, nitro), minimap with the cars' arrows |

## How it is built, in short

The full detail, with diagrams and numbers, is in **[docs/TECHNICAL.md](docs/TECHNICAL.md)**.

- **Car physics written from scratch** on `RigidBody3D` + Jolt: wheels as projected cylinders
  that climb kerbs, spring-damper suspension, per-wheel grip limited by load,
  6-speed gearbox. Checked with an automated test bench: **0-100 km/h in 3.5 s**, braking from
  144 km/h in 63 m (33 m since v0.22), jumps **within 2.5% of the theoretical ballistic trajectory**, the same results at
  30, 60 and 120 ticks per second.
- **A language for drawing circuits** (`tracks/*.txt`): `STRAIGHT 520`, `HAIRPIN RIGHT`,
  `CHICANE LEFT`... The game closes the loop by itself and derives the road, terrain,
  racing line and cornering speeds for the AI from it.
- **Graphics**: realistic models drawn in a "modern American comic" style
  (`scripts/stile_fumetto.gd`): a palette per circuit, crisp shadows and a full-screen ink pass.
- **Built from code**: the scenes are almost empty; roads, terrain, cars, interface and
  materials are born in the scripts. Everything is readable, versioned text.
- **Light** (born for the phone): staged loading with models read in parallel threads, 3D models
  merged to cut draw calls (the Porsche went from 8,270 to 148), compressed textures with
  mipmaps (in a race from 418 to 104 MB).
- **Tracked licences**: over 120 free assets recorded with author, link and licence.

![Maps of the 14 races](docs/images/circuit-maps.png)

## How it changed

![How the game evolved](docs/images/evolution.jpg)

From the low-poly city seen from above on the first day, through the 2.5D comic, back to realistic graphics and on to the
modern comic of December: every turn came from the tests on the phone and on the PC. The [full history](docs/HISTORY.md) tells,
version by version, what was asked and how it was built.

| Version | In one line |
|---|---|
| v0.1 | First playable prototype on the phone: night city, top-down view |
| v0.2-v0.3 | Rigid-body physics, camera behind the car, jumps |
| v0.4-v0.6 | Daytime mountain, garage, driving from the wheels, dashboard, destructible guardrails |
| v0.7-v0.9 | Audio, traffic you can hit, hexagon controls, 2.5D comic style |
| v0.10 | Route 66 menu, light loading, countdown timer |
| v0.11-v0.11.1 | Circuits as text maps, environments rebuilt, Desert, 7-car garage |
| v0.12 | Stabilisation: pause, fairer police, faster rivals, traffic that frees itself |
| v0.13-v0.13.1 | The phone froze: lighter cars and textures, back to realistic graphics, guardrails removed |
| v0.14 | OpenGL on the phone, new garage and detailed traffic, pre-baked cars for a fast menu |
| v0.15 | Only sellable cars (CC BY), invented names and logos removed |
| v0.16 | Light distant cars against stutter, flush asphalt, wrong-way warning |
| v0.17 | The game starts in the garage (3 cars, final choice), minimap in the race, loading with the roller door |
| v0.18 | Waiting page with START, money and reputation earned in races, raised asphalt |
| v0.19 | Dealer: buy cars, RGB colour, 6 upgrades with 5 levels; Coast → City campaign |
| v0.20 | Dealer redone: big car on the turntable, sections, selling, 15 colours, tuning cards, neon buttons |
| v0.20.1 | Dealer: pastel colours, tuning you leaf through like a catalogue, the car's shadow on the turntable |
| v0.20.2 | Showroom with a 3D floor that matches the photo: real shadows and the car's reflection |
| v0.20.3 | Dealer: bright colours (red, lemon yellow, green, electric blue), tuning card on top of the car |
| v0.20.4 | Coloured figure buttons without a box, a still car you turn with your finger, tuning three times stronger |
| v0.21 | Fuller environments: 51 new models (woods, rocks, American houses, street furniture, light poles), less neon in the city |
| v0.22 | Much lighter on the phone (a dedicated graphics profile), a real brake, a controllable handbrake, strong nitro, heavier cars, back on track facing the right way |
| v0.22.1 | Garage and dealer with the icon set designed for the game (Nitro UI Icon Pack) |
| v0.22.2 | The right icons: cut from Stefano's sheet of racing icons |
| v0.23 | First race on a tool-generated world: an island with road, villages, trees and collisions in a single file |
| v0.24 | An island five times bigger, loaded in tiles while you drive; no more stutter when the police arrive |
| v0.25 | Island x5 dressed: grass, sand, sea and the circuits' asphalt, two villages and 6,100 trees, rocks and props |
| v0.26 | The Coast circuit on the big island: a closed lap by the sea, connected to the rest of the world |
| 22/11/2026 | PC only: the Android version removed (APK, export preset, build script), Windows export added |
| v0.27 | PC controls: touch buttons removed, WASD driving, arrow-key camera (4 views and a sideways look), full screen |
| v0.28 | ABS and TCS (R and T keys) with an intervention light, EXIT button, save reset, all 51 cars at the Dealer |
| v0.29 | Better rivals: a start without shoving the player, room for whoever is alongside, measured braking; traffic that moves aside and 25% fewer cars |
| v0.30 | The tropical island (8×8 km, 250,000 plants) in tiles as the first race; a campaign with every circuit |
| v0.31 | Camera: the cockpit view and the arrow keys removed; a single V key cycles 4 views, the new one is low in front of the bumper |
| 4-9/12/2026 | 14 circuits from around the world with their own kits, dice-roll weather, no more checkpoints, shortcuts, time of day to choose |
| 10-11/12/2026 | 10 cars per race with time gaps and damage, the name Nitro-Racers, "modern American comic" style, world map with previews, V3 digital dashboard, Stefano's start sounds, buttons and time-of-day choice drawn by Stefano (NR-UI-002, NR-TOD) |
| 12/12/2026 | The whole repository translated into English |

## Try it

**Windows PC (the easiest way):** download [`Gioca-Nitro.bat`](tools/windows/Gioca-Nitro.bat)
and [`gioca-nitro.ps1`](tools/windows/gioca-nitro.ps1) into the same folder and double-click the
`.bat`. The first time it downloads Godot 4.7.2 and the latest build (`prova-pc` branch), prepares the models
(5-10 minutes) and starts the game.

| Keyboard | Action |
|---|---|
| A / D | Steering |
| W / S | Throttle / Brake and reverse |
| Space | Handbrake (drift) |
| Left Shift | Nitro |
| R / T | ABS / TCS on and off |
| B | Put the car back on the road |
| V | Change camera, in turn: base, close, hood, low in front of the bumper |

The game starts in full screen; use EXIT or Alt+F4 to quit.

**Windows executable:** from the editor, Project → Export → "Windows Desktop" (Godot 4.7.2's export
templates are needed). The builds are not in the repository. Since 22/11/2026 the game is PC only:
the Android version no longer exists.

**Editor:** open the folder with **Godot 4.7** and press Play.

## Repository structure

| Path | Contents |
|---|---|
| `scripts/` | The whole game: menus, race, cars, circuits, traffic, audio, style, interface |
| `shaders/`, `arte/shader/` | Comic ink pass, sky, terrain, sea, lit façades, toon materials, damage |
| `tracks/` | The circuits' text maps and the guide [`HOW_TO.md`](tracks/HOW_TO.md) |
| `assets/` | Models, textures and sounds, with the register [`LICENSES.md`](assets/LICENSES.md) |
| `arte/` | Our own plants, monuments and house machine, and the shaders of the style |
| `tests/` | Physics test bench |
| `tools/` | Car preparation (`bake_cars.gd`), map preview, automated screenshots and tests, Windows launcher, audio synthesis |
| `docs/` | History, technical documentation, images |

Many file and variable names in the code are still in Italian (for example `tracks/deserto.txt`, `scripts/stile_fumetto.gd`):
they were kept so as not to break the game and its saves; every comment and document is in English.

## Licences

All the assets come from free sources (CC0 and CC BY) or were made for the project, and are recorded in
[`assets/LICENSES.md`](assets/LICENSES.md). Some car models (real brands) are used only because this is
a prototype with no commercial purpose: the honest summary is in [CREDITS.md](CREDITS.md). The code
does not have an open-source licence yet: all rights are reserved to the author.

## Roadmap

1. ~~Concept document~~ ✔
2. **Playable prototype on PC** ← we are here (v0.1 → v0.31 and the December 2026 work)
3. Vertical slice: one circuit and one car polished to the level of the final game
4. Production and release, replacing the non-commercial assets
