# Development history

The logbook of Nitro-Racers (formerly Nitro Underground, then Tropical Race and Nitro-Races), from the
first idea to today.

Every version follows the same cycle: **Stefano tests the build** on his Android phone or on PC,
writes down what is wrong and what he wants, **Claude builds it** and checks it with the automated
tests, then delivers it as an APK (until November 2026) and as a pull request. For each entry you will find:

- **Request**: what Stefano asked for, often in his own words.
- **How it was built**: the technical solutions, with the files where they live.
- **Testing and outcome**: how it was checked and what Stefano thought of it when he tried it.

For the full architecture see [TECHNICAL.md](TECHNICAL.md). The most recent entries are at the bottom.

> To add an entry at the end of a session: [UPDATING_THE_HISTORY.md](UPDATING_THE_HISTORY.md).

![How the game evolved from v0.1 to v0.11.1](images/evolution.jpg)

## At a glance

| Version | Date | In one line | PR |
|---|---|---|---|
| Concept | 27/10/2026 | The idea, the 4-step plan, choosing Godot | — |
| v0.1 | 27/10/2026 | First prototype: low-poly night city, top-down view | — |
| v0.2 | 28/10/2026 | New physics: rigid body on four wheels, Vulkan, test bench | [#1](https://github.com/stefanopaglierani/nitro-underground/pull/1), [#2](https://github.com/stefanopaglierani/nitro-underground/pull/2) |
| v0.3 | 29/10/2026 | Camera behind the car, ramps, jumps and landings | [#3](https://github.com/stefanopaglierani/nitro-underground/pull/3), [#4](https://github.com/stefanopaglierani/nitro-underground/pull/4) |
| v0.4 | 29/10/2026 | From the dark city to a daytime mountain road | [#5](https://github.com/stefanopaglierani/nitro-underground/pull/5), [#6](https://github.com/stefanopaglierani/nitro-underground/pull/6), [#7](https://github.com/stefanopaglierani/nitro-underground/pull/7) |
| v0.5 | 29/10/2026 | Garage in the menu, first realistic cars | [#8](https://github.com/stefanopaglierani/nitro-underground/pull/8) |
| v0.6 | 30/10/2026 | Driving from the wheels, different drivetrains, dashboard, breakable guardrails | [#9](https://github.com/stefanopaglierani/nitro-underground/pull/9) |
| v0.7 | 30/10/2026 | Engine audio, traffic you can hit, hexagon controls, comic style | [#10](https://github.com/stefanopaglierani/nitro-underground/pull/10), [#11](https://github.com/stefanopaglierani/nitro-underground/pull/11), [#12](https://github.com/stefanopaglierani/nitro-underground/pull/12) |
| v0.8 | 30/10/2026 | Long gears and 210+ km/h, 20-car garage, three circuits | [#13](https://github.com/stefanopaglierani/nitro-underground/pull/13), [#14](https://github.com/stefanopaglierani/nitro-underground/pull/14) |
| v0.9 | 31/10/2026 | 2.5D comic becomes the only style, realistic landscape | [#10](https://github.com/stefanopaglierani/nitro-underground/pull/10) |
| v0.10 | 31/10/2026 | Route 66 menu, light loading, countdown timer | [#16](https://github.com/stefanopaglierani/nitro-underground/pull/16) |
| v0.11 | 31/10/2026 | Circuits written as text maps, environments rebuilt, Desert | [#17](https://github.com/stefanopaglierani/nitro-underground/pull/17) |
| v0.11.1 | 31/10/2026 | Gentler steering, no more flipping in the air, 7-car garage | [#17](https://github.com/stefanopaglierani/nitro-underground/pull/17) |
| v0.12 | 02/11/2026 | Stabilisation: pause, fairer police, smarter rivals and traffic | [#19](https://github.com/stefanopaglierani/nitro-underground/pull/19) |
| v0.13.1 | 04/11/2026 | The phone froze: lighter cars and textures, goodbye 2.5D comic (basic realistic graphics), guardrails removed, new police | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.14 | 05/11/2026 | OpenGL on the phone, new 5-car garage also driven by the rivals, traffic with 9 detailed cars, "pre-baked" cars for a faster menu, all low-poly cars removed | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.15 | 06/11/2026 | Only "sellable" cars (CC BY): 14 in the garage and for the rivals, 4 police cars, 13 traffic vehicles; invented names and logos removed from real-brand cars | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.16 | 06/11/2026 | Light versions of distant cars against stutter, asphalt flush with the terrain, red wrong-way warning, Petalo Roadster no longer floating | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.17 | 07/11/2026 | The game opens straight in the garage (3 cars, final choice, money and reputation), minimap in the race, loading screen with the garage door opening | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.18 | 07/11/2026 | Waiting page with START, money and reputation earned in races, asphalt 10 cm above the terrain, semi-transparent racing line | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.19 | 08/11/2026 | Dealer with 14 cars, RGB colour and 5-level upgrades; new drift combo; after the Coast comes the City | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.20-v0.20.4 | 08/11/2026 | Dealer redone: big car on the turntable, sections, selling, 15 colours, tuning cards, icon buttons; showroom with a 3D floor, shadows and reflection | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.21 | 08/11/2026 | Richer environments: 51 new models (woods, rocks, American houses, street furniture, light poles, American road signs), city neon cut to a third | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.22 | 08/11/2026 | Light graphics profile for the phone; brake, handbrake and nitro fixed, heavier cars, back on track facing the right way | [#21](https://github.com/stefanopaglierani/nitro-underground/pull/21) |
| v0.22.1-v0.22.2 | 08/11/2026 | Garage and dealer with the icons of the racing icon sheet chosen by Stefano | [#20](https://github.com/stefanopaglierani/nitro-underground/pull/20) |
| v0.23 | 09/11/2026 | First race on a tool-generated world: island with road, villages and collisions in a single file; test APK built in the cloud with the performance numbers on screen | [#22](https://github.com/stefanopaglierani/nitro-underground/pull/22), [#23](https://github.com/stefanopaglierani/nitro-underground/pull/23) |
| v0.24 | 10/11/2026 | Island x5 loaded in tiles; police cars prepared during loading | [#25](https://github.com/stefanopaglierani/nitro-underground/pull/25) |
| v0.25 | 11/11/2026 | Island x5 with textures, sea, two villages, trees and light models in the distance | [#26](https://github.com/stefanopaglierani/nitro-underground/pull/26) |
| v0.26 | 11/11/2026 | Coast circuit in the single world, as a closed loop, with a village and a link road | [#27](https://github.com/stefanopaglierani/nitro-underground/pull/27) |
| — | 22/11/2026 | PC only: the Android version removed (APK, export preset, build script), Windows export added | [#29](https://github.com/stefanopaglierani/nitro-underground/pull/29) |
| v0.27 | 22/11/2026 | PC controls: WASD, arrow-key camera with 4 views, full screen, first Windows executable | [#30](https://github.com/stefanopaglierani/nitro-underground/pull/30) |
| v0.28 | 22/11/2026 | ABS and TCS (R and T keys) with intervention light, EXIT button, save reset, all 51 cars at the Dealer | [#31](https://github.com/stefanopaglierani/nitro-underground/pull/31) |
| v0.29 | 22/11/2026 | Better rivals: no more shoving the player at the start, room for whoever is alongside, measured braking, traffic that moves aside, 25% less traffic | [#32](https://github.com/stefanopaglierani/nitro-underground/pull/32) |
| v0.30 | 22/11/2026 | The tropical island from the Unreal period, in tiles, as the first race of the campaign; then Island X5 and all the other circuits | [#33](https://github.com/stefanopaglierani/nitro-underground/pull/33) |
| v0.31 | 22/11/2026 | Camera on the V key only: cockpit view and arrow keys removed, new low view in front of the bumper | [#34](https://github.com/stefanopaglierani/nitro-underground/pull/34) |
| December | 4-9/12/2026 | 14 circuits from around the world with their own kits, dice-roll weather, no more checkpoints, Stefano's marked maps, shortcuts, time of day to choose | branch `prova-pc` (commit 3073322) |
| December | 10-11/12/2026 | 10 cars per race with time gaps and damage (visible too), the name Nitro-Racers, "modern American comic" style on every circuit, world map with previews, V3 dashboard, start sounds, buttons and time-of-day choice drawn by Stefano | branch `prova-pc` |
| December | 12/12/2026 | The whole repository translated into English: documentation, in-game text and code comments | branch `claude/project-thread-rmpyjk` |

## The main turning points

Today's game is very different from the first day's idea. Every turning point came from Stefano's
tests on his phone:

1. **From the top-down view to the chase camera** (v0.3): from above it "doesn't work" and
   gives no sense of speed.
2. **From the dark night city to the daytime mountain** (v0.4), and later back to a night
   city, but a **bright** one (v0.8), rebuilt with real buildings (v0.11).
3. **From low poly to 2.5D comic** (v0.7-v0.9): three styles tried side by side in the same game,
   the comic one chosen as the only one.
4. **From formula-generated circuits to circuits written as maps** (v0.11): now anyone can draw
   a circuit, even without programming.
5. **From 54 cars to 7** (v0.5 → v0.11.1): fewer cars, but detailed and picked one by one.
6. **From the 2.5D comic back to realistic** (v0.13): on the test phone the game froze while
   loading; Stefano decided to go back to realistic graphics, and then to OpenGL (v0.14).
7. **Only cars that could be sold** (v0.15): every car in the game is CC BY, with invented
   names; the non-commercial models left the repository too.
8. **From the menu to the garage** (v0.17-v0.18): the game opens with a START page and a garage with
   money and reputation earned in races, the first foundations of a career.
9. **From the garage to the dealer** (v0.19-v0.20.4): cars are bought, sold, painted and
   tuned; the races become a campaign (Coast, City, Desert, Mountain).
10. **A profile made for the phone** (v0.22): v0.21, with much richer environments, stuttered
   on the A51; the game now recognised the phone and lightened the graphics by itself.
11. **From a world of circuits to an island in tiles** (v0.23-v0.26, v0.30): first an island generated
   by the tools, then a world five times bigger loaded in pieces around the car, and finally
   the tropical island as the first race of the campaign.
12. **From the phone to the PC** (22 November): after a trial with Unreal Engine, Stefano stayed with
   Godot and chose to make the game for PC only; keyboard controls, ABS and TCS (v0.27-v0.31).
13. **From one island to the world** (December): 14 races in as many countries, each with its own kit,
   10 cars per race with damage, the "modern American comic" style and the new name Nitro-Racers.

---

## Concept (27 October 2026)

**Request:** a racing game for phones, to be published one day on the App Store and Google Play.
Arcade, 3D, in the spirit of illegal street racing: tuning, illegal races, police
chases. The big titles of the genre are only a reference: the game's name, cars and world
must be original.

**Choices made:**
- **Godot 4** instead of Unity: free, light on the phone, and scenes and scripts are text
  files, so everything can be built and reviewed without opening the editor.
- **Claude writes all the code**, Stefano decides and tests. Zero budget: free assets only.
- **4-step plan**, approved: 1) concept document, 2) prototype to try on the
  phone ("is driving fun?"), 3) vertical slice, 4) production and release.

## v0.1 — The first prototype (27 October)

![v0.1](images/v0.1-race.jpg)

**Request:** a first version to install on the phone, to find out whether driving is fun.

**How it was built:**
- A 6×6-block city **generated by code** (`city.gd`): streets, buildings with a shader that
  lights random windows on the façades (`building.gdshader`), neon, street lamps.
- An arcade car on `CharacterBody3D` (movement computed by code, without rigid-body physics), with automatic
  acceleration, handbrake drifting and nitro that recharges while drifting.
- Rivals and police following paths along the streets; civilian traffic.
- Two modes: **sprint race** (7 checkpoints, 3 rivals) and **police escape** (stay more
  than 110 m from every police car for 10 seconds), with an alert level that rises with crashes.
- An automated test (`--autotest`) lets the car drive itself for the whole race: it became the
  basis of every later check.
- Android build script (`tools/build_android.sh`), run in a cloud container without the official
  Android SDK, with a purpose-made APK signer.

**Outcome:** Stefano installs the APK on his phone and it works. First milestone reached.

## v0.2 — Real physics (28 October)

**Request:** a leap in quality: more realistic assets and believable arcade physics, with jumps,
landings, crashes and stunts. First a complete review of the project is done; Stefano
approves the choices and the order of work.

**How it was built:**
- The car becomes a **`RigidBody3D`** with **Jolt** physics: four simulated wheels with
  spring-damper suspension and per-wheel grip limited by load (`car.gd`).
- Switch to the **Mobile renderer (Vulkan)**.
- **Physics test bench** (`tests/physics_bench.gd`): measures acceleration, braking, cornering,
  drifting, a crash into a wall and prints the results as JSON, at 30, 60 and 120 ticks per second
  to check that the physics does not depend on the frame rate.
- First **CC0 assets from Poly Haven**: HDRI skies, asphalt, concrete, bricks, street lamps, with a
  licence register (`assets/LICENSES.md`) started from day one.

**Outcome:** he really likes the physics, crashes with the other cars are "spectacular", the
drift works. But the speed can't be felt, braking is barely noticeable and above all
**the top-down view doesn't work**.

## v0.3 — Chase camera and jumps (29 October)

![v0.3](images/v0.3-camera.jpg)

**Request:** top-down view dropped for good. Camera behind the car, close and a little
high, to see the car and the road far ahead.

**How it was built:**
- **Chase camera** at a constant distance, looking at a point in front of the car;
  the field of view widens a little with nitro.
- **KayKit (CC0)** 3D cars with shader-repaintable paint (`car_paint.gdshader`) and lights.
- **Curved ramps** (`ramp.gd`) with a blend at the start, take-off and landing signs,
  counting of rotations in the air and softer landings.
- The test bench compares the length of the jumps with the **theoretical ballistic trajectory**
  (`d = v² sin 2θ / g`): today the gap is about 2%.

## v0.4 — From the night city to the daytime mountain (29 October)

![v0.4](images/v0.4-mountain.jpg)

**Request:** the night city is too dark and the lights are not convincing. A **mountain road
by day**, with full light, vivid colours and a more realistic look.

**How it was built:**
- A **`Track`** base class separates the circuit from the rest of the game: race rules, AI and
  traffic only use its interface, so levels become interchangeable.
- **`Mountain`** (`mountain.gd`): a closed 2.7 km loop generated from fixed seeds (the same in every
  game), slopes up to 12%, two-lane carriageway, **block terrain** blended into the
  road with a shader mixing grass and rock, rock walls where the road cuts the slope,
  guardrails on both sides, sky and rocks from Poly Haven.
- **Advised cornering speed** computed from the road's radius: the rivals use it
  to brake before the bends.
- A **CC0 model library** from OpenGameArt (Kenney, rgsdev, Quaternius, Yughues and others),
  kept out of the APK with a `.gdignore` file.
- rgsdev cars, Quaternius pines and birches, Yughues grass tufts. The rivals avoid the traffic.

## v0.5 — The garage (29 October)

![v0.5](images/v0.5-garage.jpg)

**Request:** choose the car before the race, and **realistic** cars, even of real brands.
Stefano himself finds and downloads from Sketchfab a McLaren 600LT, a Ford F-150 Raptor R and a RAM TRX.

**How it was built:**
- **`CarCatalog`**: a catalogue of 54 vehicles with name, model and properties, and a starting menu
  with a scrolling garage.
- **`CarModel.build_generic`**: loads any glTF model, works out its front and back by itself
  (from the mesh and material names), scales it to its real length, sets it on the ground and links the
  front wheels to the steering when they are separate objects.

**Licensing decision:** real-brand models and models with a non-commercial licence are fine
while the game is a prototype and a portfolio piece; before any release they will be replaced.
They are all declared in [CREDITS.md](../CREDITS.md).

## v0.6 — The structure of driving (30 October)

![v0.6](images/v0.6-dashboard.jpg)

**Request**, in 11 points after testing v0.4: a loading bar (to tell whether the game
is working or stuck), no steering in the air, thrust and steering from the wheels with front-wheel,
rear-wheel and all-wheel drive that feel different, a camera at an always constant distance, a digital dashboard,
**manual throttle**, a closed world, destructible objects, suspension that climbs
steps, a racing line on the ground and smarter rivals.

**How it was built:** all 11 points.
- **Wheels as projected cylinders** (shape cast) instead of rays: they climb a
  15 cm kerb even at 90 km/h instead of slamming into it.
- **Thrust only from the driven wheels** and front wheels that really steer; drivetrain per car in
  `CarCatalog` (`front_drive` from 0 to 1). Steering angle that narrows with speed.
- **6-speed automatic gearbox** with engine revs; **digital dashboard** (`dashboard.gd`) with
  rev counter, speed, gear and nitro.
- **Destructible guardrails** (`guardrails.gd`): 4 m sections drawn with MultiMesh and grouped
  into a few physics bodies; a hit above a threshold breaks off the section and the post, which fly off as
  free pieces. Bend signs are bodies resting on the ground that a car can send flying.
- **Racing line** drawn on the asphalt in green (accelerate), yellow (lift off) and red
  (brake) dashes, computed with the method described in [TECHNICAL.md](TECHNICAL.md#5-circuits-written-as-text-maps).
- **Closed world**: anyone who stays beyond the guardrail for 3 seconds is put back on the road.

## v0.7 — Sounds, crashes and a new style (30 October)

![v0.7](images/v0.7-crashes.jpg)

**Request:**
- Sounds that follow the car: engine revs, gear changes, brakes, crashes.
- The traffic stayed still when you hit it: **real crashes** and more traffic.
- Nitro on the left, smaller hexagonal buttons with icons.
- He likes the anime/cartoon style and wants to try a **2.5D comic** look.

**How it was built:**
- **Audio** (`car_audio.gd`): a V8 engine **synthesized from scratch** in Python
  (`tools/audio/make_engine_sounds.py`), 6 on-throttle and 6 off-throttle loops, mixed and
  pitched to the revs every frame. Gear changes with turbo blow-off, crackles, tyres, nitro,
  wind, crashes at three strengths, siren; CC0 recordings from Freesound trimmed by script.
  Checked by recording a video of a game.
- **Traffic as rigid bodies** (`traffic.gd`): a limited push keeps them in lane, a stronger
  hit moves them, a very strong one spins them and makes them skid. 24 cars. Separate collision
  layers, because in Jolt a "one-way" collision turns the hit car into a wall.
- **Hexagonal touch controls** drawn in SVG at the screen's size.
- **Three graphic styles side by side** (realistic, anime, 2.5D comic) with a button to switch them,
  so Stefano could compare them on his phone.

## v0.8 — Speed, garage and circuits (30 October)

![v0.8](images/v0.8-circuits.jpg)

**Request:** the gears are too short (the cars top out at 160 km/h): at least 210 km/h,
longer and more spaced gears, a garage of **at most 20 cars**. Then, after the car, choose the
circuit among **Mountain, Coast and Night City**.

**How it was built:**
- **Top speed per car** (210-255 km/h) in `CarCatalog`; longer ratios
  (`GEAR_TOPS`) with force dropping in the high gears (`force ~ ratio^0.55`). Measured on the flat:
  McLaren 249 km/h, 0 to 200 in 9.1 seconds.
- **20-car garage** approved by Stefano, including 4 he downloaded himself.
- **Coast** (`coast.gd`) and **Night City** (`night_city.gd`) as subclasses of `Mountain` that
  redefine only shape, terrain, materials and decorations. This time the city is **bright**:
  strong ambient light, lit windows, pools of light on the asphalt, neon and 8 real lights that
  follow the camera.

## v0.9 — 2.5D comic only (31 October)

![v0.9](images/v0.9-comic.jpg)

**Request:** after trying the three styles, the **2.5D comic is the game's only style**. For
the environment, the most realistic models available for free, but drawn in 2.5D.

**How it was built:**
- **`ComicStyle`** (`comic_style.gd`): turns every material that enters the scene into toon lighting,
  even later ones (cars, debris), adds an ink outline to the cars and a **full-screen
  pass** (`stylize.gdshader`) with colour bands, ink lines on depth jumps,
  halftone, hatching and offset colour plates. Pop-art sky and speed lines.
- **`Scenery`** (`scenery.gd`): realistic trees, chalets, signs, cones and barriers from Sketchfab
  (CC BY), scaled to their real height and placed along the road; roadworks with cones.

## v0.10 — Route 66 menu and light loading (31 October)

![Route 66 menu](images/v0.11.1-menu-circuits.jpg)

**Request:** on the phone the game froze at 69% of loading ("lights and shadows"). Don't
load everything at start-up; a new menu with a 2.5D **Route 66** background, a single panel
(first the circuit, then the car, then GO!); a **countdown** timer to the next checkpoint; no
more police escape, only the sprint race remains.

**How it was built:**
- **Menu** as a separate scene (`menu.gd`) with an **original** Route 66 illustration
  drawn in SVG (`tools/art/route66.svg`) and turned into an image with Chromium.
- **Staged loading**: only the chosen circuit is built, the car models are read
  **in parallel threads** while the level is being built, 3D is off until the level is
  ready and the bar moves forward at every step.
- **Causes of the freeze** found in the code and fixed: a sky that recomputed the reflection map
  every frame and an unused 2K panorama that ended up in the APK.
- **Countdown timer**: every checkpoint adds the time to reach the next one, leftover time
  carries over; "+N s" under the stopwatch, which turns yellow under 10 seconds and flashing red under 5.

## v0.11 — Circuit maps and rebuilt environments (31 October)

![The four environments](images/environments.jpg)

**Request:** sensible, well-made environments (the night city's buildings were
"unwatchable"), a big search for 3D models, much more varied circuits (hairpins, elbows,
chicanes, straights) **or a way to draw them yourself**, and a picture on every circuit button.

**How it was built:**
- **Map language** (`track_layout.gd`): one piece of road per line, in Italian
  (`DRITTO 300` = straight, `TORNANTE DESTRA` = right hairpin, `CHICANE SINISTRA` = left chicane, `SALITA 4` = climb...). The loop closes by itself
  by adjusting bends and straights. A guide for non-programmers in [tracks/HOW_TO.md](../tracks/HOW_TO.md).
- **Map checker** (`tools/map_preview.gd`): draws every circuit and measures the minimum
  distance between two stretches of road, to catch overlaps before playing.
- **Night city rebuilt** with real buildings (Sketchfab, CC BY) and a shader that lights the
  windows; a skyline of towers, traffic lights at crossroads, neon on the shop windows.
- **New Desert circuit** (`desert.gd`): Route 66 with a very long straight, a red rock canyon,
  a hairpin and a town with a petrol station, a motel with its sign, a bank and a water tower.
- **Optimisation**: `Scenery` merges the pieces of each model into one mesh with one surface per
  material (a 123-piece model went from over 1,000 draw calls to a few); textures
  compressed for the GPU at 512 px.
- **Library of 58 models** split by environment, for future work; checkpoint time
  now comes from the ideal time on the racing line (× 1.55 + 4 s).

![Circuit maps](images/v0.11-circuit-maps.png)

## v0.11.1 — Gentler driving (31 October)

![7-car garage](images/v0.11.1-menu-cars.jpg)

**Request:** player steering 30% gentler, no more nose pitching up when braking
in the air, and a 7-car garage: McLaren 600LT, Porsche 911 GT3, Mustang 1969, Skyline R34,
Charger 1970, F-150 Raptor R and RAM TRX.

**How it was built:** a steering coefficient for the player only (`PLAYER_STEER = 0.7`,
the rivals stay the same); in the air the pedals no longer rotate the car, which straightens itself;
7-car garage. The excluded cars stay in the repository but the export filters keep them out
of the APK, which drops to about 310 MB.

**Testing:** physics test bench at 60 ticks: 0-100 km/h in 3.48 s, braking from 144 km/h in
62.9 m, jumps within 2-2.5% of the ballistic trajectory, landings with 2-3° of tilt.

## v0.12 — Stabilisation: pause, police, rivals and traffic (2 November)

![Race paused](images/v0.12-pause.jpg)

**Request:** on 2 November Stefano set a development directive: before adding
new things, **make the existing game stable**. After a complete check of v0.11.1 (code,
automated tests, a race on every circuit) he chose the fixes: a real pause, less
over-the-top police ("it arrives at 20 seconds and first deals with the race cars it meets"), rivals
20% faster and more careful about crashes, and traffic that stops for
3 seconds after a hit and then frees itself.

**How it was built:**
- **Pause** (`hud.gd`, `main.gd`): a "PAUSED" panel with *Resume* and *Menu*. It opens
  with the MENU button, with Android's Back key (which used to close the game abruptly) and
  by itself when the phone sends the game to the background (a call, the Home key). Everything
  stops: stopwatch, cars, physics. In the menu, Back goes from the cars back to the circuits.
- **Race position**: the POSITION label could freeze for the whole race if the player
  skipped a point of the route (for example by going through a broken guardrail); now it also looks at the
  following points.
- **Police**: called at 20 seconds instead of 14; each police car chases the first race car it
  meets and switches to the player only when he passes close to it (35 m); arrest only if stopped under
  5 km/h next to the police for 5 seconds.
- **Rivals** (`car.gd`, `main.gd`): +20% top speed and thrust, bends taken at 92% of the
  advised speed, traffic watched from further away; if they stay stuck for 8 seconds they are
  put back on the route.
- **Traffic** (`traffic.gd`): any hit from a race car stops the civilian car for
  3 seconds (it can still be pushed); then it sets off by itself: if a car is stuck in front of it, it
  reverses a little, slowly goes around it and returns to its lane.
- **Camera** (`main.gd`): raised and pulled back by 20% (with the pickups the car hid the road);
  only walls and rocks make it come closer, no longer the cars behind, and never closer than 4 m.

**Testing:** physics test bench at 30, 60 and 120 ticks with the same numbers as v0.11.1
(driving has not changed). The automated race, which with v0.11.1 always ended in an arrest,
now reaches the finish on all 4 circuits. Pause, Back, background, traffic crashes
and race position were tested with test scripts. Still to be tried on the phone.

## v0.13.1 — The phone freezes: back to realistic graphics (4 November)

**Request:** Stefano tried v0.12 on his Samsung Galaxy A51: at the loading step
"Lights and shadows" the game stood still for almost 60 seconds and then closed; the car preview
in the menu was slow too. After two attempts at making it lighter he took a
"drastic decision, with immediate effect": **all the 2.5D and cartoon graphics out, back to basics with
realistic graphics**, starting from a version with the basic graphics settings, without filters.
The same evening he asked to **remove the guardrails** ("they are really annoying"), to delete
the Mustang 1969 and to use two new police cars he chose himself.

**How it was built:**
- **Measured diagnosis** (Mountain, McLaren): 407 of 661 textures were saved without compression
  for the graphics card and without reduced versions for distance (about 420 MB in a race); the garage
  cars were PC models split into hundreds of pieces (1,630 for the Porsche, 766 for the Skyline) and every
  piece was drawn twice for the comic outline: about 2,900 draws per frame.
- **Welded cars** (`scripts/car_model.gd`): when a car loads, its pieces are joined into
  one mesh per material for the body and one per wheel; the glass stays separate, otherwise
  the seats behind the windows disappear. Porsche from 8,270 to 148 draws, Skyline from 3,869 to 309.
  Models already made of few pieces stay as they are and keep their light versions for distance.
- **Compressed textures**: every 3D texture now uses graphics-card compression with
  reduced versions for distance (mipmaps); car textures at most 1024 px. In a race texture memory
  drops from 418 to 104 MB. Stefano first saw a direct comparison (original,
  ASTC, ETC2): identical cars, the asphalt even cleaner.
- **Comic style switched off** (`scripts/comic_style.gd`, `ENABLED = false`): no banded light,
  outlines, halftone, full-screen filter or speed lines; the sky is Godot's
  standard one. The code stays, switched off, as part of the history. Without the style the Mountain goes from about
  1,200 to about 200 draws per frame.
- **No guardrails** on all 4 circuits (including the city barriers): if you leave the
  road, the existing "Back on track" kicks in.
- **New police**: Ford Mondeo Police and a police saloon, downloaded by Stefano from
  Sketchfab (credits in `assets/LICENSES.md`; the Mondeo is non-commercial). The Mustang 1969
  left the garage, which now has 6 cars.
- **Two APKs for every test**: one with Vulkan and one with the "Compatibility" (OpenGL) renderer, to
  find out on the phone whether the freeze depends on Vulkan on the A51's Mali GPU.

**Testing and outcome:** before/after image comparisons for the welded cars (identical) and for the
textures; automated race on all 4 circuits without guardrails (1st on the Mountain in 1:56, 1st on the
Coast, 2nd in the Desert and in the city). v0.12.1 (welded cars only) still froze on the phone
in the same way. On the phone v0.13 and v0.13.1 work well again. Between the two renderers
Stefano chose **OpenGL "for life"**: with Vulkan the race was "particularly full of lag,
almost unplayable", with OpenGL "everything runs smoothly". The car preview in the menu
was still slow: more than 20 seconds.

## v0.14 — New cars, ready to use (5 November)

**Request:** lock OpenGL on the phone; for the rivals "the same cars available to the
player", for traffic only the models from the "Auto-scaricate" (downloaded cars) folder on Stefano's PC,
deleting "all the old low-poly ones", always with compressed textures; and fix the menu
preview, "almost more than 20 s to see the car". Shortly afterwards Stefano chose the new garage: Dodge
Charger R/T 1970, Chevrolet Corvette Z06, BMW M3 GTR E46, Toyota Supra A80 and Mercedes C-Class W203.

**How it was built:**
- **OpenGL on Android** (`project.godot`): the phone uses the "Compatibility" renderer, the PC stays on Vulkan.
- **"Pre-baked" cars** (`tools/bake_cars.gd`, `scripts/baked_car.gd`, `assets/cars_baked/`): measuring showed that
  the preview time was not spent reading the files but in the work done right after (rotating,
  scaling, separating the wheels, welding the pieces) and in the first draw of very heavy models (the
  Mercedes W203 had 645 thousand triangles). Now this work is done only once on the development
  computer: every car is saved already prepared and lightened (at most about 90 thousand triangles in the
  garage, 30 thousand in traffic; the tyres less, because they turn polygonal quickly). The phone
  only reads the result; the originals stay in the repository but do not go into the APK.
- **Wheels that steer even when the model has them all in one piece** (BMW M3 GTR, Supra, Camaro,
  Impala): the piece is cut in four, one for each corner of the car.
- **Menu**: cars already seen stay in memory and, while the first one is shown, the others in the garage
  are read in the background one at a time.
- **Rivals** (`scripts/car.gd`, `scripts/main.gd`): the 3 rivals drive the garage cars, except
  the one chosen by the player.
- **Traffic** (`scripts/traffic.gd`): 9 detailed cars (Corvette 1969, two Camaros, Impala 1967,
  GMC Sierra, Defender 90, BMW E46, Mercedes 190E, Jeep), textures at 512 px; the colliding body is
  as long as the car.
- **Low-poly cars removed**: rgsdev, Kenney, KayKit and the library's low-poly cars were taken
  out of the repository. McLaren, Porsche, Skyline "Brian", Raptor and RAM are no longer in the garage.
- Credits and licences of the 13 new models in `assets/LICENSES.md`; they are all real brands and 6 are
  non-commercial (list in [CREDITS.md](../CREDITS.md)).

**Testing and outcome:** original/lightened comparison photos for every car (which caught a
showroom backdrop in the BMW model, the Mercedes turned the wrong way round and tyres that were too polygonal);
on the test bench with OpenGL the first draw of a menu car goes from about 1.4-6 seconds to about
0.6-1.7, and the preparation from 50-350 to about 10 milliseconds. Automated race completed on the Mountain
with the Supra. Still to be tried on the phone.

## v0.15 — Only cars that could be sold (6 November)

**Request:** Stefano decided to replace every car that could not be used in a
game for sale. After research done in another line of work he chose invented cars
(without brands) and real-brand cars with a commercial licence, asking for the latter to
"remove the brand and change the name", and to use them for the player, rivals, traffic and police.

**How it was built:**
- **22 CC BY models** downloaded from Sketchfab, in `assets/cars_cc/`. 20 of them go into the game: the Muscle
  Car Concept has open doors and hood in the model and the RX-7 has a wrong pose in the file.
- **14-car garage**, also driven by the rivals (3 picked at random per race among the ones the
  player did not take): Phoenix 455 '71, Tiara GT '83 Tuned, Saba V12 '95 and Goblin V12 (invented),
  and Kaze R-34, Nova SX '90, Shiro 13, Shiro 14, Petalo Roadster, Zenith Proto, Falco Turbo '75, Kraft
  Sport '87, Sakura GT '78, Sterrato Evo (real brands with an invented name).
- **Police**: Illinois '90, Negotiator '80, Interceptor '01 and the saloon from v0.13.
- **City traffic**: Carter '98, Conquer '89 Pickup, Monarch '71, Ace '11, Sigil '07, an ambulance,
  a tow truck, an LCT 3000 lorry and a bus, plus the CC BY cars that were already there (Cruiser '67,
  Ranger 90, Kraft Berlina '98, Trail 4x4). The colliding body now matches the vehicle's size: the bus
  is 11 metres long.
- **Archived for later**: 15 vehicles from the second search (off-roaders, SUVs, pickups, buggies) for
  player and rivals; as requested, they are not in the test version.
- **Logos**: the catalogue (`scripts/car_catalog.gd`) can hide pieces or materials of a model;
  that is how the badges of the Kraft Sport, Sterrato Evo, Monarch and Shiro 13, the "NSX" plates and the
  writing on the Ranger's hood disappeared. Logos painted inside the textures (for example on the Zenith Proto)
  remain: the images will need editing.
- **Menu memory**: with 14 cars the menu keeps in memory only the one on show, the previous one and the
  next one.
- The unusable cars are out of the game and the APK and, at Stefano's request, their files
  were deleted from the repository (about 290 MB less; they remain in the git history).

**Testing and outcome:** front/back photos of every prepared car (which caught three cars mounted
backwards or out of scale); automated races on the Coast and in the Desert with the Falco Turbo. Still to be tried
on the phone.

---

## v0.16 — Smoother, flush asphalt and driving direction (6 November)

**Request:** after trying v0.15 on the phone, Stefano reported four things: the game was
"really stuttering a lot" again; cars that left the road jumped or flipped because of the
step between asphalt and terrain ("I would keep the asphalt at the same height as the world"); driving the wrong way
had no consequences ("a red label in the middle of the screen"); the Petalo Roadster floated,
even in the menu, "as if there were an invisible block" under it.

**How it was built:**
- **Why it stuttered:** until v0.13.1 only the player's car was a detailed model; from
  v0.14 so are the 3 rivals, the police and the 24 traffic vehicles, all always drawn at
  maximum detail.
- **Light version in the distance:** `tools/bake_cars.gd` also prepares for every car a copy of
  about 4,000 triangles, wheels included, in a single piece. Beyond 25 metres from the camera the game
  shows that one, without a shadow (Godot's `visibility_range`). The player's car always stays detailed.
- **Fewer triangles up close:** a cap of 45,000 triangles for the garage cars (70,000 before),
  30,000 for the police and 18,000 for traffic; the police saloon drops from 95,000 to 48,000.
- **Flush asphalt:** the terrain beside the road is now at the same height as the asphalt and the
  gravel (40 cm lower before; a 3 cm margin remains, only so the two surfaces don't flicker on
  screen), so leaving the road and coming back no longer works like a springboard. Stefano asked for "zero"
  after a first test at 10 cm.
- **Wrong way:** if the player drives against the race direction for a second and a half above 30 km/h,
  "WRONG WAY" flashes red in the middle of the screen.
- **Petalo Roadster:** the model had an invisible vertical panel (the backdrop of the author's
  showcase) more than twice the car's height, which lifted it. The catalogue now hides it.

**Testing and outcome:** in the same starting scene on the mountain (GPU-less render in the cloud) it
goes from 1.19 million triangles and 982 draw calls to 0.93 million and 810; the Petalo
sits on the ground; the red warning appears (tested by forcing it). In the automated races on Coast and Mountain it appeared
only after two spins, briefly: the threshold was raised to 1.5 seconds and 30 km/h. Still to be tried on the phone.

---

## v0.17 — The garage, the minimap and the roller door (7 November)

![The new starting garage](images/v0.17-garage.jpg)

**Request:** Stefano asked for "several structural changes". No more starting menu: "the
player will walk straight into the garage", with a car "nice and big" in the middle,
name and specs underneath, two arrows at the sides to choose among 3 models, a
"Select" button above ("once the car is selected the player can no longer change it"), money and
reputation at the top right, the map button at the top left and "Start race" at the bottom
right, leading to the first race on the coast. In the race, "a small interactive map" with a
black arrow for the player and three red ones for the rivals. And instead of the loading bar,
a picture of his own: the garage seen from the hood, with the roller door opening as the
loading progresses.

**How it was built:**
- **Garage** (`scripts/menu.gd`): the background is his picture without the hood in the foreground;
  the car is a 3D model slowly turning over a soft shadow, in a window almost half the
  screen wide. The arrows (drawn in code) scroll through the 3 starting cars, placeholders for now
  (`CarCatalog.STARTER`). "SELECT" asks for confirmation with a second tap, then the car is
  saved on the phone (`scripts/save_game.gd`, file `user://partita.cfg`), the arrows disappear
  and "START RACE" unlocks. Money and reputation are read from the same file and stay at
  0 for now: no race changes them yet. The map only shows "coming soon".
- **Minimap** (`scripts/minimap.gd`): at the top left, the race route seen from above,
  with a green start and a white finish; the arrows follow the cars' position and heading. The
  route is drawn only once, every frame only the 4 arrows are redrawn.
- **Loading** (`scripts/hud.gd`): `tools/art/garage_images.py` cuts the roller door out of the
  picture and lengthens it by repeating its slats, so that when closed it reaches the ground. The
  loading raises it from the floor up to where it is in the picture, with a short slide;
  the floor and the hood light up as the light comes in. At the top, the title, the
  percentage and the stage.

![The loading roller door at 0, 35, 65 and 94%](images/v0.17-loading.jpg)

![The minimap in the race](images/v0.17-minimap.jpg)

**Testing and outcome:** screenshots of the garage before and after the choice and an automated race on the
coast with the loading and minimap images (GPU-less render in the cloud). Still to be tried
on the phone. Stefano tried it on PC: "it works very well, especially the game's
loading. The map is great. And so is the vehicle selection." The three placeholder cars stay.

---

## v0.18 — START, money and reputation (7 November)

![The waiting page](images/v0.18-start.jpg)

**Request:** after testing v0.17 on PC, Stefano set the rules: you start with 2,000
in money and earn 5,000 with every race; reputation starts at zero, +1,000 for every
win, +20 for every drift, "in a combo the payout doubles if the next drift comes
within 3 s", +100 for every police chase won. Then: asphalt 10 cm above the terrain
("you were right", when flush the terrain often covered it), racing-line dashes 50%
transparent, and a waiting page with a picture of his and only a START button at the bottom centre.

**How it was built:**
- **Waiting page** (`scripts/title.gd`, `scenes/title.tscn`): it is the game's first scene;
  the picture covers the screen and START, gently pulsing, opens the garage.
- **Money** (`scripts/main.gd`, `scripts/save_game.gd`): 5,000 for every race brought to the finish,
  whatever the placing; nothing if time runs out or you get arrested. Games saved
  in v0.17 with 0 go to 2,000.
- **Reputation:** a drift counts when it ends, if it lasted at least half a second; the next one,
  if it starts within 3 seconds, is worth double (20, 40, 80... up to 320). Every gain appears
  briefly under the MENU button ("Drift x4 +80 REP"); the race total is on the final
  screen and is saved even if you quit or restart halfway.
- **Asphalt and racing line** (`scripts/mountain.gd`, applies to every circuit): terrain 10 cm below
  the road, racing-line dashes 50% transparent.

**Testing and outcome:** screenshots of the waiting page and of the garage with the starting 2,000, an automated
race on the coast with the reputation gains written to the log. Stefano tried it and
decided that doubling every drift was too much: the combo was redone in v0.19.

---

## v0.19 — The dealer (8 November)

![The dealer](images/v0.19-dealer.jpg)

**Request:** "the fundamental part is building the dealer, that is the car dealership", with a
picture of his as the background: the other cars for sale, the option to change colour "with a
classic RGB", and an upgrades menu on six points (engine, ECU, exhaust, nitro, brakes,
suspension), five levels each shown as dots, with prices such that maxing everything costs
about twice the car; the three starting cars are worth 9,000. In the garage, the button for the
dealer; after the first race you go back to the garage and the next race is the city. And a new combo: every
drift is worth 20, at the fifth in a row the total doubles, from the sixth each one is worth 30, at the tenth
the total triples.

**How it was built:**
- **Dealer** (`scripts/dealer.gd`, `scenes/dealer.tscn`): the 14 garage cars turn one at a time
  on the showroom turntable, with the arrows, the price and "BUY"; the ones already owned show
  "DRIVE THIS ONE". Only the car on show and its two neighbours are loaded from disk.
- **Colour:** three R, G, B sliders; the car changes colour as they move. The game tints only the
  body material (named for every car in `scripts/car_catalog.gd`), so textured
  bodies keep their details. "ORIGINAL" goes back to the model's colour.
- **Upgrades** (`scripts/tuning.gd`): six rows with five dots and the price of the next level.
  Each part has a slightly different share of the total (fixed for each car) and the high levels cost
  more. In the race, for example, the engine gives +4% thrust per level, the brakes +6% braking.
- **Save** (`scripts/save_game.gd`): owned cars, car in use, colours, levels, next
  race. In the garage the arrows now scroll through the owned cars; the one on show is the one you drive.
- **Campaign:** Coast, City, Desert, Mountain, then back to the start; the garage button
  says which race is waiting. You move on to the next one by reaching the finish.
- **Combo** (`scripts/main.gd`): ten drifts in a row are worth 1,050 reputation points.

**Testing and outcome:** the combo was tested on its own (20, 20, 20, 20, +120, 30, 30, 30, 30, +730);
every car was painted fuchsia to check that the colour takes the right body (the
Goblin has two overlapping shells: the paint is pushed out by a hair); an automated race on the
coast with the car painted green and three upgrades. Still to be tried on PC and phone.

---

## v0.20 — The dealer redone (8 November)

![The redone dealer](images/v0.20-dealer.jpg)

**Request:** after testing v0.19 on PC, Stefano found the car "off-centre relative
to the platform" and "very small": to be doubled. Then a button to separate the garage
cars, the ones to buy and the upgrades; on the car in use the button must become "buy
a new one"; selling cars (never the last one), paid at most 50% with a little extra value
for every upgrade; 15 colours instead of RGB; upgrades as big icons scrolling
sideways, with "stage 1-5" dots and the price, every stage dearer than the previous one. And the buttons,
"really horrible": icons with modern lettering, a bit graffiti, neon colours, a spray can for
the paint shop, crossed spanner and screwdriver for tuning, a house with a roller door for
the garage.

**How it was built:**
- **Car on the turntable** (`scripts/dealer.gd`): the 3D window now covers the whole screen and the camera
  is computed from the turntable's position in Stefano's picture. The background covers the screen
  keeping its proportions, so the game redoes the same calculation (scale and crop) and puts the centre
  of the car on the centre of the turntable, almost as long as the turntable, on any screen (PC 16:9 or
  phone 20:9). Camera slightly from above (7°) like the photo, a "longer" lens so as not to
  distort the car.
- **Three sections** at the top: MY CARS, FOR SALE, TUNING. The arrows scroll only the cars of the
  section. On the car in use the central button says "BUY A NEW ONE" and leads to the cars for sale;
  on the other owned cars it says "DRIVE THIS ONE"; among the ones for sale, "BUY".
- **Selling:** the SELL button appears only with at least two cars and asks for confirmation on the first tap.
  The request was ambiguous (50% plus 0.2% per stage, but "at most 50%"); choice: 44% of the
  price plus 0.2% for every stage fitted, so a car with everything at stage 5 (30 stages) reaches
  exactly 50%. Colour and tuning of the sold car disappear with it.
- **Paint shop:** 15 colours (from white to black, reds, orange, yellow, greens, light blues, blues,
  purple, pink) and ORIGINAL.
- **Tuning cards:** six big cards, each with its icon, its name, what it does, the five
  "stage 1-5" dots and the price of the next stage; they scroll sideways. Prices now necessarily rise
  at every stage (at least $50 more), even after rounding.
- **Neon style** (`scripts/neon.gd`): icons drawn in code as neon tubes (house with
  roller door, spray can, spanner and screwdriver, engine, ECU, exhaust, nitro bottle, brake
  disc, spring), dark buttons with a glowing border, lettering in the Permanent Marker font (marker
  style, Apache 2.0 licence, `assets/fonts/`).

**Testing and outcome:** screenshots of the dealer in 16:9 and 20:9 in every section; separate tests of
selling (the last car can't be sold, selling the one in use switches to the other) and of the stage
prices (no stage costs less than or the same as the previous one, on all 14 cars). Still to be tried on PC and
phone.

---

## v0.20.1 — Pastel, catalogue and shadow (8 November)

![The dealer in v0.20.1](images/v0.20.1-dealer.jpg)

**Request:** after testing v0.20 on PC, Stefano found the neon too strong: "let's keep a
pastel colour". For tuning he asked for a single card at the bottom right, with two arrows to
leaf through the parts "as if we were leafing through a catalogue". And he noticed that the car looked
"stuck" on the photo: no shadows, almost raised at the back.

**How it was built:**
- **Pastel** (`scripts/neon.gd`): same drawings and same font, but soft colours, no glow;
  icons and lettering have a dark border so they read on any background.
- **Tuning catalogue** (`scripts/dealer.gd`): one card (icon, name, what it does, stage dots
  1-5, price, "1 / 6") with the arrows at the sides; the car stays on the turntable, smaller and moved to
  the left.
- **Car resting on the floor:** the model is lowered until the tyres touch the turntable (before, every
  car sat at the height of its origin point). Under the car there is a soft shadow that turns with
  it (first drawn in 2D, replaced by the 3D floor in v0.20.2).

**Testing and outcome:** screenshots of every section. It is a stopgap: real integration with
coherent reflections and lights needs a showroom built in 3D. Still to be tried on PC.

---

## v0.20.2 — The showroom's 3D floor (8 November)

![The showroom with the 3D floor](images/v0.20.2-dealer.jpg)

**Request:** the car in v0.20.1 still looked like it was sitting on top of a photo. Among three options
(3D floor with the photo in the background, fully 3D showroom, leave it as it is) Stefano chose the
first.

**How it was built** (`scripts/dealer.gd`):
- **Invisible but real floor:** a 3D plane at the height of the turntable, with a shader that shows
  at every point exactly the pixel of the photo behind it (same scale and crop calculation
  as the camera). It can't be seen as a separate object, but being 3D it receives lights and shadows.
- **Real shadow:** a light coming from the open door, behind the turntable, casts the car's shadow
  towards the viewer; the other lights only light the car, so the floor keeps the
  photo's colour. Under the car, a darker area that turns with it "sets" it on the ground.
- **Reflection:** an upside-down copy of the car under the floor; the floor lets it
  show through only near the car, like on the photo's polished concrete.
- The dealer scene's tonemapping is linear, because the floor must give back the photo's colours
  without changing them.

**Testing and outcome:** screenshots in 16:9 and 20:9 (the floor matches the photo, no
visible seam). Cost on the phone: one more copy of the car and a shadow map, only on
this screen. Still to be tried on PC and phone.

---

## v0.20.3 — Bright colours, tuning on top of the car (8 November)

![Tuning on top of the car](images/v0.20.3-tuning.jpg)

**Request:** the tuning catalogue is fine, but the car must not be shrunk or moved: the
card goes on top of the car, a little transparent. And the pastels are "too bland": bright red
instead of pink, lemon yellow, bright green, electric blue instead of light blue.

**How it was built:** in TUNING the car stays big in the middle of the turntable and the card sits
on top of it with a more transparent background; the colours of buttons, icons and lettering (`scripts/neon.gd`)
are now fire red, lemon yellow, bright green, electric blue and orange.

**Testing and outcome:** screenshots of the sections. Still to be tried on PC.

---

## v0.20.4 — Buttons like the map, a still car, tuning you can feel (8 November)

![The dealer in v0.20.4](images/v0.20.4-dealer.jpg)

**Request:** Stefano tried v0.20.3: no dark box and no coloured border on the
buttons, just icon and label; and every button, including the garage ones ("DEALER" and "START
RACE" were "horrible"), at the same level as the small map icon, his favourite.
The car must no longer turn by itself: still, almost side-on, facing the player, and turned with a finger or
the mouse. In the dealer you must be able to switch from one car to another in tuning too. And tuning could
barely be felt: "+4% thrust per level", to be tripled.

**How it was built:**
- **Coloured figures** (`scripts/neon.gd`): every icon is a small flat drawing in solid colours
  with a dark outline, like the map: house with roller door, spray can, spanner and
  screwdriver, car, price tag, banknote, shop with a striped awning, chequered
  flag, key, tick, engine, ECU, exhaust, nitro bottle, brake disc, spring.
  The button is only figure and label; when pressed it shrinks for a moment, the chosen card is
  underlined.
- **Garage** (`scripts/menu.gd`): SELECT, DEALER (shop) and START RACE (flag, with the
  race name underneath) in the same style.
- **Still car:** dealer and garage show the car almost side-on with its nose slightly towards the
  viewer; dragging on the screen turns it. In the garage, dragging used to change car:
  now only the arrows do that.
- **Tuning:** in the TUNING section two arrows appear next to the name to change car without
  leaving. Effects tripled (`scripts/tuning.gd`): engine +12% thrust per stage, ECU
  +6% and +4.5% top speed, exhaust +6% and +3%, nitro +18% force and +24% duration, brakes
  +18%, suspension +7.5% grip.

**Testing and outcome:** screenshots of garage and dealer; two automated races on the coast with the
same car (Kaze R-34), stock and with everything at stage 5. After 5 seconds of racing 59 against 84
km/h, after 7 seconds 104 against 164 km/h; the first three checkpoints come at 11.7 / 22.7 / 29.5 s
stock and at 10.3 / 20.0 / 27.9 s tuned, even though the autopilot struggles more to
hold it (a jump with the car sideways at the third bend). Still to be tried on PC.

---

## v0.21 — Fuller environments (8 November)

![The coast with the new houses, palm trees and light poles](images/v0.21-coast.jpg)

**Request:** use the environment models just downloaded (114, all sellable: CC BY 4.0 or
CC0) to "improve the environment graphics": all of the vegetation, "to fill it up a lot";
a good part of the rest, but without duplicates ("we have three types of bin... let's use
just one"). Light poles yes; the arch bridge later, when there is a complete 3D map.
Study the road pieces (crossroads, hill road, road with parking). Then, after testing
v0.20.3: the city's neon signs "are really too many... even more than halve them".

**How it was built:**
- **51 models chosen** (`assets/scenery/env/`): all the vegetation and rocks (17 files), a
  single model for each duplicated type (one bin, one bag, one mailbox, one parking meter,
  one fence, one street lamp, one container...), American houses, brick buildings, a row of
  small-town buildings with a diner, petrol stations, warehouses, light poles. Excluded: the
  duplicates, objects with real brands (a painted Coca-Cola, "Flying A" petrol) and
  signs in Chinese. Full list with authors and licences in `assets/LICENSES.md`.
- **Lightened for the phone** before entering the project: reduced textures (256-1024 px,
  JPEG when no transparency is needed) and compressed at 512 px; the heaviest models simplified
  (a small bush with 27,000 triangles now has 1,400, the scanned rocks went from 84,000 to 16,000).
  The 920 MB library became 65 MB.
- **A "kit" for every circuit** in `scripts/roadside.gd`: a list of models with how many copies,
  how big and how far from the road. The script scatters them along the track only where
  there is room (not on the asphalt, not in the sea, not on top of houses and trees already there), turns the
  houses towards the road and sets them level on the terrain. Mountain: woods, bushes, rocks, a
  hut, a farm, picnic tables. Coast: palm trees, wooden houses with mailboxes,
  street lamps, phone booths. Desert: rocks and dry grass, small-town buildings, petrol pumps,
  tyres and drums. City: bins, parking meters, booths and utility boxes on the pavements, yards
  with containers and warehouses, 7 new buildings among those on the streets.
- **Real light poles**: the model has pole and wires together; the game separates them and strings the wires
  from one pole to the next, following bends and climbs.
- **American road signs** (55 limit, Route 66, SLOW, winding road) instead of the European ones.
- **Performance:** the copies are drawn in groups (MultiMesh) per 128 m zone, so distant zones
  disappear; bushes and small objects are visible up to 80-100 m and cast no shadow.
- **City:** façade neon reduced to about a third (`scripts/night_city.gd`).

**Testing and outcome:** screenshots of the four circuits and a race autotest on all four.
Measured on the development PC (software rendering, so only the counts are valid, not the FPS),
at the same instant after the start: triangles drawn +13-22% and draw calls +3-11% compared
to v0.20.3. Stefano tried it: on PC "everything works very well", on the phone however
it stuttered a lot (see v0.22).

**The road pieces (study, not yet in the game):** crossroads, hill crossroads and road with
parking are fixed "tiles" of 35-84 m with roads about 7 m wide (ours are 12 m).
To drive on them we need: a collision derived from the model's asphalt, a command in the
circuit map (e.g. `INCROCIO`, crossroads) that makes our road run exactly inside the
tile and level, and the scale adapted to our carriageway. Proposal awaiting approval.

## v0.22 — A lighter phone build and fixed driving (8 November)

**Request:** after testing v0.21 Stefano writes that on PC "everything works very well", but
on the phone there are "huge lag problems... we have to find a way to lighten the
whole thing, but really, really a lot". And about driving: the brake "doesn't work at all" (tested
with three cars), the handbrake "sends the car completely out of control", the nitro "seems to
give practically nothing", in crashes the car "flies for several metres" ("I would give it more weight, in
the sense of kilos, more gravity"), and getting back on track "9 times out of 10 puts us facing the wrong
way".

**How it was built:**
- **A graphics profile just for the phone** (`scripts/perf.gd`); the PC stays as it was.
  - 3D is rendered at 62% of the resolution and then scaled up: less than 40% of the pixels.
    Buttons and lettering stay sharp.
  - No antialiasing and no glow: the glow blurs the whole screen several times
    every frame.
  - The sun's shadow is a single map instead of two, up to 45 m from the camera.
  - You can see up to half the distance, and a fog hides the cut-off.
  - Trees, grass, rocks, houses and roadside objects are halved and disappear sooner.
  - There are 12 traffic cars instead of 24 (each one is a physics body with four simulated
    wheels).
  - By day the car's headlight is off. Every light forces the phone to redraw what it
    lights a second time, so in the city the street-lamp lights are 3 instead of 8.
  - To try it on PC, just start the game with `--mobile`.
- **Brake** (`scripts/car.gd`): the tyres share their grip between braking and cornering, so in
  a bend or with a little slide the pedal braked almost nothing. Now the brakes are 20%
  stronger and there is a 9 m/s² arcade assist that always brakes.
- **Handbrake**: the rear keeps 65% of its grip instead of 43%, brakes less and
  the steering assist stays on, so the car slides sideways without spinning.
- **Nitro**: top speed +30% instead of +20%, engine 2.6 times stronger instead of 1.8, and
  an extra push that does not depend on the gear. Nitro tuning now really gives +18% per
  stage, as written in the dealer.
- **Weight**: cars weigh 1,800 kg instead of 1,200. Engine, brakes and suspension have grown
  in proportion, so driving does not change, but traffic moves the car much less. Also:
  - in car-to-car crashes the upward push and the rollover are limited;
  - while the car goes up in the air there is almost one extra gravity.
- **Back on track**: the game turned the car the way it was pointing when it left the road
  (often turned around after a spin). Now it places it in the race direction, towards the next
  checkpoint (`scripts/main.gd`).

**Testing and outcome:**
- **Performance**, measured on the development PC with the phone profile, in the same
  shots of the same automated race:

  | Circuit | Triangles | Draw calls |
  |---|---|---|
  | Mountain | −37% | −29% |
  | Coast | −39% | −32% |
  | Desert | −30% | −27% |
  | Night City | −25% | −21% |

  Rendering there is software, so the PC's FPS say nothing about the phone.
- **Test bench** at 30, 60 and 120 ticks, with the same results at every rate:
  - braking from 144 km/h in 33 m instead of 63 m;
  - handbrake drift at 38° instead of 84° (a spin), exiting at 95 km/h instead
    of 38;
  - with nitro, 146 km/h after 3 s instead of 91;
  - jumps from ramps 25% shorter;
  - cornering, acceleration and top speed unchanged.
- **Autotest:** 12 autopilot races, 3 per circuit. 9 reach the finish; the
  other 3 end with an arrest or with time running out after a crash in traffic. Two of
  these same cases also end badly with the v0.21 driving. The game must be tried on the
  Galaxy A51.

---

## v0.22.1 — Stefano's icon set (8 November)

![The dealer with the icons from the set](images/v0.22.1-icons.jpg)

**Request:** Stefano prepared a pack of 50 SVG icons for the game ("Nitro UI Icon
Pack v1": metallic silver lines with a blue, amber, red or green accent, transparent
background) and asked to use it as the interface set for garage and dealer.

**How it was built:**
- The 18 icons needed are in `assets/ui/icons/` (imported at twice the resolution, with
  mipmaps, so they stay sharp on every screen); the other 32 stay in the pack for future menus.
- `Neon.draw_icon` uses the set's icon when one with that name exists; the six tuning parts
  (engine, ECU, ...), which the set does not have, keep the v0.20.4 drawings.
- Garage: MAP, DEALER, START RACE, SELECT / YOUR CAR. Dealer: GARAGE, MY CARS,
  FOR SALE, TUNING, PAINT, BUY / BUY A NEW ONE, DRIVE THIS ONE, SELL, ORIGINAL, OK and the
  stage button. Arrows (previous / next) and the money and reputation panels taken
  from the set. The lettering uses the pack's four accent colours.
- The icons' glow (an SVG filter) is not read by Godot: lines and colours remain.

**Testing and outcome:** screenshots of garage and dealer in every section. Still to be tried on PC.

---

## v0.22.2 — The right icons, cut from Stefano's sheet (8 November)

![The dealer with the icons from the sheet](images/v0.22.2-icons.jpg)

**Request:** right after v0.22.1 Stefano realised that the SVG pack was not the right
one and withdrew it. In its place he sent a picture with 50 glossy racing-style icons
(garage, dealer, chequered flag, map, car, price tag, spanner and screwdriver,
spray can, coins, star, cart, arrows...) and asked to take the garage
and dealer icons from there.

**How it was built:**
- The 17 icons needed were cut out of the sheet with a script: the dark background
  around each icon becomes transparent starting from the edges, the fragments of the
  name tags are removed and every icon is centred in a 256-pixel square.
- The SVG files from v0.22.1 were removed; `Neon` now loads `assets/ui/icons/<name>.png`.
  Same names and same buttons as before, so garage and dealer do not change in the code.
- The icons are in full colour and are no longer tinted: SELL uses the coins, the tuning stage the "+".
- The six tuning parts still keep the v0.20.4 drawings, because the sheet does not have them.

**Testing and outcome:** screenshots of garage, dealer and tuning. Still to be tried on PC and phone.

## v0.23 — The first race on a generated world (9 November)

![The race on the generated island](images/v0.23-island.jpg)

**Request:** try the 3D world made with the tools in "a real Nitro race". Stefano
tried it on PC, said he was satisfied, and asked to publish everything.

**How it was built:** terrain, road, two villages with their streets, trees, rocks, props and
collisions come from a single file, `assets/worlds/isola_gara.scn`, created outside the game with
the private tools UPTG and UPRG: their code is not inside the game. `scripts/baked_world.gd`
is a circuit like the others (`Track`): it opens the file, reads the road's path and from it derives
the start, checkpoints, rivals' route, traffic, police and back-on-track. The world is not
yet in the campaign: it starts with `--level=isola`.

Right after it (PR #23) came a **test APK built in the cloud**, for free, without installing
anything on the PC: `.github/workflows/apk-prova.yml` was a GitHub Actions workflow that, at every
update of `prova-pc`, downloaded Godot 4.7.2 and the Android templates, created a throwaway signing
key and built the APK. In this build the app was called "Nitro Prova" and installed next to the
real game, and the island became the first race of the campaign (only there). With the phone profile
`scripts/baked_world.gd` showed FPS (the minimum too), memory, triangles and draw calls on screen,
to measure the island directly on the Galaxy A51.

**Testing and outcome:** complete races with the autopilot, rivals, traffic and police,
headless, in Vulkan and in OpenGL with the phone profile. Stefano drove it on PC and is
satisfied with it. The real phone was not tested: with the phone profile the PC draws about a
million triangles, almost twice the Coast, and the file adds 45 MB. The models are listed
in [`assets/LICENSES.md`](../assets/LICENSES.md).

For the test APK: successful build on GitHub in about two and a half minutes (a 480 MB APK with the
"test" app and the island inside) and a complete race on PC with the phone profile and the numbers on screen.
Installation and a race on a real phone were never tested; the signing key changed at every build,
so "Nitro Prova" had to be uninstalled before updating. The workflow was removed on 22/11/2026 with the Android version.

## v0.24 — A world five times bigger, in tiles (10 November)

![Island x5](images/v0.24-island-x5.jpg)

**Request:** the project is a single big world with four zones, and the island must be at least
five times bigger. Before building the content, Stefano wanted to know if the phone could cope.

**How it was built:** the tools cut the terrain into 80 tiles of 320 m, each with
a detailed version, a light one for distance and its collision
(`assets/worlds/isola_x5/`). `scripts/tiled_world.gd` reads them in the background around the
camera: 25 on the phone, 49 on PC. The race road is 5.4 km and, at Stefano's request
after the first test, it climbs and drops less: maximum gradient 5%. The three police cars are now
prepared during loading (`scripts/main.gd`): creating one mid-race cost 50 ms on PC,
and on the phone it became a lag of a few moments after a crash or a jump, that is, when the
alert rises.

**Testing and outcome:** on the Galaxy A51 Stefano measured 37-42 FPS, minimum 26-33 and 200-230 thousand
triangles, against the 910 thousand of the small island. He judged the test passed with flying colours,
apart from the lag after crashes and jumps, now fixed but not yet re-tested on the phone. On PC, with
the phone profile, no slow frames remain when the police arrive.

## v0.25 — The big island gets its colours (11 November)

![Island x5 with trees and asphalt](images/v0.25-island-x5.jpg)

**Request:** after testing v0.24 on the A51, "passed magnificently", Stefano gave the
go-ahead for stage 2: textures, houses, trees and objects in the big world.

**How it was built:** the tiles' terrain uses the same shader as the hand-made circuits
(`shaders/terrain.gdshader`): grass, rock on the slopes, sand on the beaches and gravel at the
roadside, which the tools mark in the red channel of the vertex colours. The sea is the Coast one and the road
has the City asphalt. Two villages with their streets and about 6,100 trees, bushes, rocks and
props come from the tools, which now also prepare up to six light versions of every model:
the game picks the right one for the distance by itself. During loading, smoke,
nitro flame and checkpoint ring appear for a moment, to prepare their graphics before the race.

**Testing and outcome:** complete race on PC with the phone profile, 240-470 thousand triangles and
300-490 draw calls, below the Coast's peaks. The phone has not been tested yet.

## v0.26 — The Coast joins the single world (11 November)

![The Coast on the big island](images/v0.26-coast-x5.jpg)

**Request:** stage 3 of the single world, the first complete zone. Stefano chose to start from the Coast.

**How it was built:** the route is that of the Coast circuit, read from its text map
(`tracks/costa.txt`) and brought to the west coast of the big island, with the sea on the right side.
The tools can now make closed-loop roads: the race is a lap, and the finish is the
start. A road with two junctions links the Coast to the main loop, and next to it there is a village
with its streets. In the game, `scripts/tiled_world.gd` chooses which road of the world is the race (the
race is called COSTA X5), and the stopwatch computes the times from the bends, with 5 extra seconds for the
standing start.

**Testing and outcome:** three complete races with the autopilot (1:07-1:26) and two on the main
loop. With the phone profile the PC draws 200-490 thousand triangles. The phone has not been
tested yet.

---

## PC only — goodbye to the Android version (22 November)

**Request:** after a few days of tests with Unreal Engine (too heavy for his PC),
Stefano decided to stay on Godot and to make the game **for PC only**: the phone was too
limiting for the project. The Android version must be removed entirely.

**What changed:** the Android export preset removed (replaced by "Windows Desktop", which creates
`build/NitroUnderground.exe`), along with the workflow that published the test APK and the script
`tools/build_android.sh`. The phone-only entries left the project settings
(OpenGL renderer for Android, ETC2/ASTC texture compression, screen orientation, Back
key). The game no longer handles Android's Back key; the race pauses when the
window loses focus. The light profile born for the phone remains, but it only turns on by hand
on PC with `-- --mobile`. The on-screen controls remain usable with the mouse, alongside the keyboard.

**Testing and outcome:** the project was opened with Godot 4.7.2 and the race started in an automated
test (details in the pull request). The Windows executable has not been exported yet: Godot's export
templates are needed.

---

## v0.27 — PC controls and four cameras (22 November)

![The cockpit view](images/v0.27-cockpit.jpg)

**Request:** now that the game is PC only, Stefano asked to remove the touch buttons
right away, to drive with **WASD** (Space handbrake, **left Shift** nitro) and to use the
**four arrow keys for the camera**: right and left to look sideways, with the camera returning
behind on release; up and down to bring it closer to the car in several steps, up to the hood and, if possible,
the driver's seat. The game must start **in full screen**.

**How it was built:**
- The six hexagonal buttons drawn in SVG removed (`scripts/hud.gd`): during the race the
  dashboard remains. The MENU button remains, clickable with the mouse.
- The keys are read by physical position (`scripts/main.gd`, `_setup_input`), so WASD stays in
  place even with non-Italian keyboards. Only the left Shift counts.
- **Four views** with ↑ and ↓, announced on screen: base (the usual one), close, hood and
  cockpit. Hood and cockpit are attached to the car and are placed by measuring the model
  of the player's car, so the eye lands in the right spot on every model. From the driver's seat
  the coloured light under the car switches off, otherwise it lit the interior pink.
- ← and → held down turn the view about 80° towards that side, with a smooth movement; on
  release it goes back behind.
- Full screen by default (`project.godot`, `window/size/mode`).

**Testing and outcome:** complete race with the autopilot in Godot 4.7.2 in full screen
(1920×1080): 1st place in 1:58.6, no errors. Photos of all four views and of the sideways
look. First Windows executable exported (official Godot 4.7.2 templates) and tested with a
complete automated race. Stefano has not tried it with the keyboard yet.

Stefano tried it: "the tests gave good results", a button to quit was missing.

## v0.28 — ABS and TCS, EXIT, a new game and every car at the Dealer (22 November)

![ABS and TCS at work](images/v0.28-abs-tcs.jpg)

**Request:** an **EXIT** button; fix road holding with **ABS and TCS** "to help the
player keep the car on the road and not skid, which happens quite often at high
speeds", with a small menu at the bottom right ("R - ABS", "T - TCS": red if on, transparent
black if not) and, for the first tests, the two systems' corrections clearly visible **while**
they intervene. Then reset every result and start from scratch, and find **every**
car in the project at the Dealer, to make a selection.

**How it was built:**
- **EXIT** on the start page, in the garage (next to the map) and in the race's pause
  panel, which first saves what was earned.
- **Measure first**: new manoeuvres on the test bench (`tests/physics_bench.gd --handling`): at 180 km/h
  a keyboard steering input made the rear slide by 20-26° on all five cars
  tested. The cause: the rotation assist asked the car to turn much faster than the
  tyres allow at that speed.
- **TCS and ABS** (`scripts/car.gd`): TCS limits rotation to what the grip can give,
  cuts the throttle and straightens the nose if the car slides, and does not give the driven wheels more thrust than
  what is left after cornering; ABS does the same under braking and leaves the tyre the grip to steer.
  The handbrake turns stability off for a moment: the intended drift (and its reputation) remains.
  With the aids off the car drives exactly as in v0.27. Details and numbers in
  [TECHNICAL.md](TECHNICAL.md#3-car-physics).
- **Intervention light** (`scripts/aid_panel.gd`): the two keys at the bottom right; when an aid
  corrects, its key flashes amber like a dashboard warning light, the bar underneath shows how much
  it is working, a counter counts the race's interventions and next to the dashboard an amber
  "ABS" / "TCS" label lights up. The R/T choice stays saved.
- **New game** (`scripts/save_game.gd`): on the first start of v0.28 the old save is
  copied aside (`partita-prima-del-riavvio-1.cfg`, nothing is deleted) and you start again from the garage
  with $2,000 and 0 reputation.
- **Dealer with 51 cars** (`scripts/car_catalog.gd`, `scripts/dealer.gd`): the 14 from the garage, 20 new ones
  from the folder of cars downloaded by Stefano, 13 from traffic and 4 from the police. The 20 new ones are
  prepared by `tools/bake_cars.gd` (turned, rescaled, including those saved in centimetres, and
  lightened) and only the light version is in the repository; at the Dealer they load one at a time,
  when they are in the showcase. All CC BY 4.0; the real-brand ones have an invented name (list in
  `assets/LICENSES.md`).

**Testing and outcome:** test bench at 30, 60 and 120 ticks with aids off and on (5 cars for the
new manoeuvres); four complete races with the autopilot in Godot 4.7.2 (Coast, Mountain, City,
Desert, all in 1st place, no errors, from 44 to 57 aid interventions in the races where I
counted them) and one complete race
with the exported Windows executable; test of the three EXIT buttons; test of the reset on
a copy of the save; photos at the Dealer of all 20 new cars. Stefano has not tried it yet.

## v0.29 — Better rivals and more polite traffic (22 November)

**Request:** «the driver of the car that starts in fourth position, every single race, at the start
throws himself against the player's car and pushes it to the right [...] and during the whole race the
rivals' cars don't seem like great drivers either, let's give them more intelligence, and the traffic too,
which will try as far as possible to avoid crashing into the race cars. And the
traffic density must be reduced by at least 20% or even 25%.»

**How it was built:**
- **The cause of the crash at the start** (`scripts/main.gd`, `scripts/car.gd`): on the grid the rival
  at the back left, next to the player, had as "its" racing line a point 1.6 m to the right
  of the ideal line. At the green it aimed straight there, that is across the player's lane, and
  the rivals only looked at the cars ahead, not those alongside. Now every rival has its line on the
  side it starts from and for the first 6 seconds stays in its grid lane, then slides slowly
  onto its line.
- **Room for whoever is alongside** (`_keep_side_gap`): a rival never moves towards a car
  running next to it if less than 3.3 m would remain between the centres; if it is already too close it moves away by
  a metre and, if it is not ahead, lifts off instead of leaning on the other car.
- **Measured braking and slides** (`_steer_towards`, `_catch_slide`): before the bends the rivals
  lift off just below the advised speed and brake as much as they are above it, instead of
  slamming on the brakes; when the rear steps out they countersteer and apply throttle gently.
- **No more jams** (`_avoid_traffic`): behind a stopped car the three rivals took away each
  other's room to overtake (a car within 12 m was enough) and stayed there until the game
  moved them. Now only a car ahead on the overtaking line counts.
- **Traffic that moves aside** (`scripts/traffic.gd`, `_update_yield`): every civilian car works out whether
  a race car will pass it at less than 3.4 m in the next 2.5 seconds; if so it moves 1.4 m to the
  opposite side (towards the roadside if it comes straight on) and, if it comes the wrong way, slows down.
- **Traffic −25%**: from 24 to 18 cars (`TRAFFIC_CARS`), from 12 to 9 in light mode.
- The cost per frame is small: each car only looks at the 4-8 race cars, and there are 6 fewer traffic
  physics bodies to simulate.

**Testing and outcome:** the automated race now counts contacts (`--autotest`, `CONTACTS` line), and
for the start the autopilot keeps its lane for 8 seconds as a person would.
16 races of 90 seconds (Coast, City, Desert and Mountain, two seeds each), before and after:

| | Before | After |
|---|---|---|
| Rival alongside hitting the player at the start (within 3 s) | 17 contacts, in 8 races out of 8 | **0** |
| Contacts between race cars in the first 6 s | 23 | **0** |
| Contacts between race cars (police excluded), whole race | 100 | **50** |
| Rivals below 5 m/s (samples every 5 s) | 21% | **11%** |
| Rivals put back on track because stuck | 17 | **10** |
| Crashes between race cars and traffic | 23 | **12** (with 25% fewer cars) |

Many of the remaining contacts are by the test autopilot, which cannot avoid cars and rear-ends the
rivals under braking. FPS on Stefano's PC were not measured (cloud tests without
graphics). Stefano has not tried it yet.

## v0.30 — The tropical island opens the campaign (22 November)

![The tropical island](images/v0.30-tropical-island.jpg)

**Request:** after returning to Godot, Stefano asked to put as the **first races** the island
imported from the Unreal period, then Island X5 and all the other maps made so far.

**How it was built:** the island (8×8 km, volcano, 79 roads, 250,000 plants and rocks) was generated
by a program of ours, so the data can be brought into Godot without losses and without third-party licences.
`tools/import_isola_tropicale.gd` cuts it into 256 tiles of 512 m in the same format as Island X5:
detailed and light terrain, collision, road pieces and plants in squares with light versions.
`scripts/tropical_island.gd` reads them in the background around the car and draws only part of the
plants. The race is the first 6.5 km of the Coast Road, between sea and hills. The campaign is now:
Tropical Island, Island X5, Coast, City, Desert, Mountain, Coast X5, Small Island.

**Testing and outcome:** before choosing how many plants to show, complete automated races on
Stefano's PC with different amounts: without plants 27 FPS, with all of them 14 FPS; the chosen share, without plant
shadows, runs at 21.6 FPS like Island X5 (table in [TECHNICAL.md](TECHNICAL.md#generated-worlds-v023)).
Complete races also on Coast X5 and Small Island, and with the Windows executable. Known problems with the
island's data: some hill roads are deep cuttings and a few slopes are sheer walls.
Stefano has not tried it yet.

---

## v0.31 — A single key for the camera, a bumper view (22 November)

![The low view in front of the bumper](images/v0.31-bumper.jpg)

**Request:** Stefano found the cockpit view always too dark. A first attempt with
a courtesy light inside the car brightened it, but he decided to change course: to do it well
every car's interior would have to be rebuilt by hand (turning steering wheel, lights, the driver's arms).
So **the cockpit view goes**, replaced by a **low camera in front of the bumper**, and
no more arrow keys: **a single key, V**, cycles through the views.

**How it was built:**
- `scripts/main.gd`: the views are now base, close, hood and bumper; V moves to the
  next one and after the last goes back to the first, with the view's name on screen.
- The bumper view is attached to the car like the hood view and is placed by measuring the
  model: 30 cm above the bottom of the model (the ground under the wheels), 15 cm in front of the nose, in
  the middle, so the bumper stays out of the shot on every car.
- The arrow keys removed, including the sideways look, and the `--camlook` test aid that used it.

**Testing and outcome:** complete automated races on the tropical island in Godot 4.7.2 on
Stefano's PC, no errors: with the bumper view (`--camview=3`) 1st place in 2:16.5, with the base
view 1st place in 2:02.9. Same average FPS with the two views (11.7: the laptop was on battery,
so slower than usual), meaning the new view costs nothing extra. Stefano has not tried it
yet.

---

## Next steps (as of 22 November)

- Try ABS and TCS by hand, and make the selection of cars at the Dealer.
- Try the v0.29 rivals in a race: a clean start, overtaking and traffic that moves aside.
- Try the tropical island; fix the hill roads dug into cuttings and the sheer walls in its data; buildings and villages.
- A Coast more faithful to the original: palm trees, lighthouse and seafront.
- Stage 4 of the single world: City, Desert and Mountain.

- Road pieces (crossroads, road with parking) inside the circuits, if approved; arch bridge with the complete 3D map.
- The other buttons (garage, menus) in the same neon style; races that pay differently, what the map shows.
- Remove the logos painted in the textures of real-brand cars; add the vehicles from the second search (off-roaders, pickups, buggies, city traffic).
- Build the new realistic look (light, sky, shadows, materials) one approved step at a time.
- Step 3 of the plan: **vertical slice**, that is one circuit and one car polished to the level of the final game.
- Before any release: replace the non-commercial and real-brand models
  (see [CREDITS.md](../CREDITS.md)) and add end credits with the CC BY credits.

---

## 4 December 2026, evening: 8 circuits

Stefano asked for new names for the 4 circuits and 4 new circuits. The old ones are now called
**Puerto Rico** (coast), **Chicago Night** (night city), **Road 66** (desert) and **Alpine Circuit**
(mountain). The new ones:

- **Interstate 80**: a 9 km American motorway, few very wide bends and 5 far-apart checkpoints.
  Dual carriageway: two 4-lane Road Generator roads, double guardrail in the middle, oncoming traffic
  on the other carriageway, and faster (70-100 km/h).
- **Italian Lakes**: a 3 km lap around a lake, with two villages of our own houses on the shore.
- **New Delhi**: you start in a dense city of narrow houses in two rows, with more traffic (16 cars),
  climb into the hills at 4% and come back down into the city.
- **Rally Finland**: 2.3 km full of bends, all snow-covered, dense conifer forest and a few wooden houses
  (it took the place of a square test circuit).

FPS measured in a race (autopilot, 45-60 s): average 43-46, minimum 37-40 on all four.
The row of cards in the menu now scrolls sideways (wheel, bar or arrows).

Last changes of the evening: the MAP button removed (EXIT in its place) and reputation too (no points
for drifts, only money is shown). The first 3 circuits are open; the 4th opens by winning all 3,
then each one opens by winning the one before (wins saved in `partita.cfg`, key `wins`). Prizes:
7,000 for first, 5,000 for second, 3,000 for third, nothing from fourth. 6-car races (5 rivals).

The menu cards no longer show the minimap from above but a picture of the circuit taken in the game at
eye level (`tools/foto_carta.tscn` → `assets/carte_circuiti/`); on Road 66 there is the ROUTE 66 sign.
Locked circuits have a dark veil with LOCKED.

Car clean-up (same evening). Stefano sent the list of cars that loaded neither at the Dealer
nor in the race. Removed "without mercy": Muscle Concept, Rotore FD, Bokaroo '67, El Alamo '78, Rancher '50 Custom,
Lightbody Lifted '85, Land Explorer, Militare M10 '86, Steppa 4x4 and Trail 4x4. Ambulance, tow truck, LCT 3000
and bus stay only in traffic and are no longer for sale (`CarCatalog.SERVICE`).
The fault of the others was a single one: the prepared versions of 10 cars read the textures extracted from the original
models (`assets/cars_new/*.png`), which had never been put in the repository. Now they are there (compressed, 1024 px)
and all 13 cars on the list show up at the Dealer and race.

**New name.** Stefano: "from now on, the game and the project will be called Nitro-Races". Changed: the name
of the Godot project (window title), the logo on the start screen (NITRO RACES instead of NITRO UNDERGROUND),
the lettering on the loading screen and the executable's name. The save folder stays `TropicalRace`, so
Stefano's game is not lost.

Second pass on the cars: Stefano also had Pickup Hilo, Rancher '80 Lifted, Sakura 4x4, Stella G,
Off-Road Racer, Buggy Dune, Jump Buggy and Ranger 90 removed. Of the cars added to the Dealer in v0.28, Corsaro ZL '12,
Stella 190 Evo, Stella C '00 and Pickup C10 '63 remain.

**Paint shop and the last cars.** The Dealer's paint shop no longer changed colour: the B2 style turns the cars'
materials into shader materials, and the paint was still looking for the old ones. Now `CarModel.paint_model` goes back to the
original material (`b2_src`) and `CarModel.set_paint` changes the colour in the B2 style too. Corsaro ZL '12,
Stella 190 Evo, Stella C '00, Pickup C10 '63 and five traffic cars for sale can also be painted (key `paint` in the catalogue).
Stella C '00 was turned the wrong way round and drove backwards: new key `flip` in the catalogue and the car prepared again.
Kraft Berlina '98 had its whole body in a single transparent material, which the B2 style leaves as it is: with the new
key `opaque` it becomes solid and takes the game's style (black outline).

**Painting with a mask.** Kraft Berlina '98 and Cruiser '67 have their bodywork painted in the same texture as the rest
of the car. Now they have a mask (`assets/cars_traffic/bmw_e46_vernice.png`, `impala_1967_vernice.png`, made in Python
from their textures: white = bodywork, wheels and glass excluded) and the toon shader (`arte/shader/toon.gdshader`) colours only
the white of the mask, keeping the texture's shading. Catalogue keys: `paint_mask`, `paint_base`.

**First environment kit: Rally Finland.** Stefano approved the plan "houses, plants and textures for the 8 circuits": every
circuit will have its own kit made by us instead of the tropical one, starting from Finland (which had bungalows and green
pines in the snow). The house machine has three new types, `casa_finlandese` (Finnish house: red or yellow wood, white trim, one or
two storeys), `sauna` and `capanno` (shed), all with a snowy roof; the walls use vertical boards drawn by us, one texture per
colour. The new plants are the snowy fir (cone-shaped tiers with snow on top and tips underneath), the winter birch (white
trunk with black stripes, bare twigs with snow) and the woodpile. In the race: `Roadside.FINLAND` uses the new houses and
objects at their real height, and `Mountain.scenery_trees` lets Finland fill the woods with snowy firs
and birches. FPS at 720p the same as before (average 42.9 and 43.8 against 43.5, minimum 39).

**New Delhi and Chicago Night kits.** Stefano approved Finland ("yes, I'm convinced, let's go on"). New Delhi now has
faded plastered concrete houses (saffron, pink, turquoise...) of two to four storeys with balconies, rows of shops
with roller shutters, neighbourhood shrines, black water tanks on the roofs (placed by `NewDelhi._serbatoi`, which
finds each house's roof) and neem and banyan trees in the woods. Chicago Night has brick apartment blocks and warehouses (with
lit windows at night) and two diners instead of the tropical houses; the towers, bank, casino and supermarket remain.
New textures drawn by us: plaster (3 m), roller shutter and bricks. The house machine's random choices
stay the same as before for the old types (`MURO_TROPICALE`, `LEGNO_TROPICALE`). FPS at 720p: New Delhi 40.4 and 40.9
(before 39.9-44.2), Chicago Night 40.4 and 40.1 (before 41.8 and 40.3), Chicago minimum 31-33 (before 35-36).

**Dirty New Delhi, an Interstate with 30 bends, cars at 250-270 km/h, Alpine and Italian Lakes kits.** After testing
every circuit by hand Stefano approved Chicago and asked for New Delhi "very dirty and dusty": plaster redrawn with
smog streaks under the cornices, earth-coloured dust rising from below, patches of cement and brick and cracks;
rusty roller shutters, muted palette colours, dustier air (fog 0.0019, saturation 0.82).
Interstate 80 now has 30 bends instead of 10, all wide (radius 500-650 m), 11.8 km instead of 9, six checkpoints;
road rebaked and minimap re-shot (previous map in `tracks/_backup_0412`). All the garage cars, stock,
now go from 250 to 270 km/h in the same order as before (they were 175-265): measured with `tools/velocita_test.gd`
(251-268 km/h); the rivals rise in proportion (+9%) so as not to fall behind. Alpine Circuit kit: chalets with a stone ground floor
and larch upper floors with balconies, barns, a small church and bell tower, all with stone-slab roofs (new key
`muro_terra` in the house machine), spruces and larches, flowery meadow, fountains, woodpiles and fences (the
downloaded chalet removed). Italian Lakes kit: villas and village houses in ochre, yellow, pink and peach with clay-tile roofs and green
shutters, a Lombard bell tower, cypresses, olive trees, oleanders, potted lemon trees, cast-iron street lamps on the lakefront and in each village a
jetty with rowing boats (`ItalianLakes._porticciolo`). FPS at 720p: Alpine 43.2 (before 41.3-43.2), Italian Lakes 41.2
(before 44.8-46.1), Interstate 39.6 (before 41.2-44.7), New Delhi 41.1.

## 5 December 2026: handbrake, arid New Delhi, lights calibrated

**Request:** Stefano approved Alpine, Italian Lakes and New Delhi and asked for three things: remove the 0.6 s delay
of the aids after the handbrake; New Delhi with a "more desert-like" terrain and "a bit more traffic in the city
part"; and check the light, because "the brightness is really too much".

**How it was built:** in `scripts/car.gd` the driving aids (TCS and stability) stay off only while the
handbrake is pulled, no longer for another 0.6 s. New Delhi (`scripts/delhi.gd`) has ochre earth instead of the
meadow, packed-earth road edges, sandstone-coloured rock, dry grass tufts halved
(`Mountain.grass_color` and `grass_amount`) and 22 traffic cars instead of 16. For the light, the in-race photos of all
8 circuits gave an average brightness of 0.55-0.70 and up to 24% blown-out white pixels: the sun was at 1.1-1.45 and
the sky light at 0.8-1.0, so the shade received almost three quarters of the sun's light (in reality a quarter), and the
"banded" light of the B2 style fully lights every face turned to the sun. The new `scripts/luce.gd`, called by
`main.gd` after the circuit's light, brings the sun to 75%, the sky to 40% and the exposure to 85% (in Chicago at night
80%, 70% and 80%), keeping the differences between the circuits; the garage (`ui_kit.gd`) has lower lights. Another
calibration can be tried without touching the code with `-- --luce=sun,sky,exposure`, and `tools/foto_luce.tscn` photographs the same
shot with several calibrations. Found along the way: the scanned rock walls (`rock_face_01`) took the
B2 style's black outline and became black blotches; now they are excluded (`stile_b2.gd`).

**Testing and outcome:** handbrake tested with `tools/freno_mano_test.gd` at 60-180 km/h with TCS on and off: with TCS
on the slide after release drops (at 140 km/h from 86 to 49 degrees, at 180 km/h from 180 degrees, that is a spin, to 93), without
TCS nothing changes. After the calibration the average brightness is 0.45-0.60 and blown-out pixels are 3-6% (Finland stays
brighter because of the snow). In-race autotest of all 8 circuits without errors, average FPS at 720p 35-40, no drop (the earlier measurements, taken in the same conditions, gave 27-38).

## 5 December 2026, morning: weather, part 1 (dice, skies and light)

**Request:** Stefano wants weather in the races, decided "like a 100-sided die": New Delhi 60% rain, Rally Finland
60% snow, Italian Lakes and Chicago 30% rain, Alpine 40% snow, Interstate 40% rain, Route 66 and Puerto
Rico never; at every race the percentage shifts at random by at most 10 points. The skies must be "unmistakable"
(blue with a few white clouds, dark grey with black clouds for rain, grey with grey clouds for snow) and
change the light. Because of the week's usage limit only the visible part was done: grip, falling rain and snow
and wet asphalt come later.

**How it was built:** `scripts/meteo.gd` (called by `main.gd` after the light calibration) rolls the shift
(-10..+10), then the 1-100 die: if it comes out at the threshold or below, there is bad weather. The sky is `shaders/cielo_meteo.gdshader`, the
comic-style sky with the sun's strength and clouds that can cover everything; the colours of the three skies are in `Meteo.CIELI`. With an
overcast sky the sun drops to 30% (snow 45%), shadows get lighter, a grey haze comes in and the colours
fade. Even in clear weather every daytime circuit now has the new blue sky; Chicago in clear weather keeps its
starry sky. Test without the die: `-- --meteo=pioggia` (rain).

**Testing and outcome:** `tools/meteo_test.gd` over 10,000 races per circuit gives bad weather in 60.4% of races in
New Delhi, 60.0% in Finland, 30.9% at the Lakes, 29.9% in Chicago, 40.5% at Alpine, 40.2% on the Interstate, never on Route 66 and
Puerto Rico. Test race in New Delhi in the rain without errors, 37.1 FPS at 720p like the day before.

**The coloured lights under the cars removed.** Stefano: "those damned coloured lights under and sometimes inside the cars". They were
two real lights: the glow in the body colour under the player's car (`car.gd`, PC only) and the blue light
of the nitro (`fiamma_nitro.gd`), which also lit the cockpit. Both removed; the nitro flame stays.

### New race HUD

The rear-view mirror removed (it cost too many FPS). In the minimap the player's arrow turns blue and the rivals' red arrows appear. At the top left, without boxes, four lines: lap 1, lap 2, lap 3 and total time (in point-to-point races, the percentage of the route instead of the laps). The dashboard loses its arc: the rev counter becomes a rectangle of notches that light up one at a time (low green ones, yellow ones twice as tall, red ones as tall as yellow plus green) and underneath, in a row, the ABS and TCS lights, speed and gear.

## 6 December 2026: no more checkpoints, three-lap circuits and real routes

Stefano decided to split the races into two types. Alpine, Italian Lakes, New Delhi, Puerto Rico and Chicago are circuits and are raced over three laps; Rally Finland, Route 66 and Interstate become routes, from one point to another. With this the checkpoints and the countdown timer with bonus seconds disappear: whoever crosses the finish line first simply wins.

For the laps little was needed: the race route now contains three laps one after another, so rivals, position and finish work as before. At the top left the times of the three laps fill in one at a time, on crossing the line "LAP 2/3" and "FINAL LAP" appear, and the leaderboard at the side (narrower, with the name in a box without background) shows under each driver the time of the lap they are on.

The routes needed more: until today every road in the game closed by itself into a loop. Now a map can say APERTO (open: the road does not close) and ARRIVO (finish: where the finish line is); at the two ends of the road there is a white and red barrier, and traffic cars that reach the end set off again from the start. The three new maps were drawn by a small generator that picks straights and bends at random and discards anything that would pass less than 136-238 metres from another piece of road: Rally Finland 13 km with 80 bends, Route 66 13 km with 37 wide bends, Interstate 15 km of dual carriageway with 29 sweeping bends. To keep the game light, the terrain of these routes is in 8-metre squares instead of 4.

## 6 December 2026, afternoon and evening: seven new environments from around the world

![Dubai: the avenue towards the sea with the stepped tower](images/circuit-dubai.jpg)

**Request:** Stefano asked for seven new environments, "each one must have its own features, its own textures, and
reflect the real setting as faithfully as possible": two routes (Autobahn Black Forest and French Riviera) and
five three-lap circuits (Isle of Man, Greece, Tokyo, Sydney and canyon, Dubai and desert). Along the way: "let's remove
that mountain from under the Parthenon", "bring the Tokyo temples a lot closer" and "I would start Tokyo from the modern
city, and have 70% of the lap go through it".

**How it was built:** every environment has its text map (`tracks/`), its script (`scripts/riviera.gd`,
`greece.gd`, `japan_tokyo.gd`, `sydney.gd`, `dubai.gd`...) that draws the terrain, the light and the colours, and its kit in
`Roadside` (plants, houses and props all our own, listed in `assets/LICENSES.md`). The houses come from our house
machine (new types in `regole_edifici.json`: half-timbered houses, Riviera villas, Provençal mas, Isle of Man stone
houses, Cycladic houses, Greek tavernas, machiya, Tokyo apartment blocks and skyscrapers); the plants and monuments from
`arte/piante_nostre/costruisci_piante.gd`. The monuments are drawn by us, inspired by the real ones without copying them: a
columned temple for Greece (on a clearing at road level, with the corridor clear from the start), torii and pagoda
for Tokyo, a theatre with curved sails for Sydney, a 300 m stepped three-winged tower for Dubai. New hooks for the kits:
`_kit_ok` (where an object can go) and `_zona_ok` (which object in which part of the lap: in Tokyo the buildings only in the
city, in Dubai the skyscrapers in the city and the shrubs in the desert), plus `_rail_skip` to remove the countryside
guardrail in the city. Tokyo has kerbed pavements and RAMEN, KARAOKE and SUSHI signs (3D lettering in the
game's font). Sydney has the red sandstone plateau cut by the road like a canyon (`Mountain.slope_run` and
`blend_min` for steeper walls) and eucalyptus trees; Dubai has the flat city near the sea and orange sand dunes
that grow towards the interior, with sandy road edges.

**Testing and outcome:** automated test races without errors. Greece over three full laps: 2nd place in 6:02. One test lap
in Tokyo, Sydney and Dubai: regular finish (Dubai 4th in 1:52.7). The FPS measured today (16-26 at 720p) are not
comparable with those of the previous days, because the PC was busy with other programs: they must be measured again with the PC free.
Stefano saw and corrected Greece and Tokyo; Sydney and Dubai are waiting for his verdict on the photos.

## 6 December 2026, evening: weather, part 2 (grip, falling rain and snow, wet road)

![New Delhi in the rain: wet asphalt and falling rain](images/weather-rain.jpg)

**Request:** finish the weather from part 1 (which only changed sky and light): grip in the wet and on snow, falling rain
and snow, wet or snowy asphalt.

**How it was built:** `scripts/meteo.gd` now has the grip for the race's weather (`Meteo.ADERENZA`: dry 1,
rain 0.8, snow 0.65). `Car._grip_boost` multiplies it for every race car, player and rivals, handbrake
included; the rivals take the bends at a proportionally lower speed (square root of the grip) so as not to
go off. Rain and snow are CPU particles in a block of air that follows the camera (2,600 thin, fast
drops, or flakes that fall slowly). The asphalt shader (`arte/shader/asfalto_manga.gdshader`) has
two new values: `bagnato` (wet: darker, glossier asphalt, smoother puddles in the areas already used for wear, and a
fake grazing reflection of the grey sky, because the Compatibility renderer has no real reflections) and `neve` (snow: a patchy white
layer, lines partly covered). With snow the terrain turns white too. Test without the die:
`-- --meteo=pioggia`, grip by hand `-- --aderenza=0.7`.

**Testing and outcome:** an automated test lap in New Delhi: in clear weather 1:35.5, in the rain 1:45.8, without errors;
Alpine with snow 2:26.3, without errors. The particles cost about 1.5 FPS (21.9 against 23.4, measured with the PC
busy). For Stefano to test by hand: how much you really slide in the wet and on snow.

## 6 December, night: touch-ups after Stefano's tests

- **Red Riviera** (Esterel, between Cannes and Saint-Tropez): red earth and rock, walls on the inland side, sea on the outside, a paved pavement with a stone parapet instead of the guardrails (`Mountain._marciapiedi`).
- **Terrain over the asphalt** (Stefano: "the feet of the mountains must not go over the asphalt"): with 10 m cells and steep walls the terrain's triangles reached the road. New tool `tools/controlla_terreno.tscn -- --level=X` (headless) that counts the points where the terrain is above or below the road: Riviera 848 points out of 4001 (up to 1.84 m), after the fix 1 point (1 cm). Fix: `Mountain.senza_dossi` (vertices within `rail_offset + senza_dossi_extra + cell*1.42` do not rise above the road bed; they can be below it, so the "little bridge" hollows remain). Grass and trees: with `cell > 6` `_road_dist_at` uses the true distance from the track points (`_dist_strada_vera`).
- The same tool flags **Finland**: 95 points with the terrain above the road, up to 3.44 m (not fixed, `senza_dossi` changes nothing there: to be understood). Isle of Man 24 points of 4 cm. The other 11 circuits: zero.
- **Isle of Man**: first half of the lap inside the village (houses flush with the road, alleys, cobbled pavement, no guardrails). The cobbles on the carriageway are not done yet.
- **Greece**: low hills, three villages with lanes, real dry-stone walls, the flat rock `rock_face_01` removed, Parthenon with a dark outline and three smaller temples. One temple had ended up 36 m from the road (Stefano: "a Parthenon in the middle of the road"): `Greece._posto_libero` now measures the distance from every stretch and, if there is no room straight ahead, goes around; the log says "[greece] temple N m from the road".
- **Rivals**: the same cornering grip as the player, margin 0.96, more speed and thrust. With the test autopilot: Delhi 4th, Greece 3rd, Isle of Man 6th, Riviera 6th (always 1st before). The rivals still crash a lot (19-26 crashes per race).
- **B key**: puts the car back on the road by hand (R is the ABS). No more automatic reset for the player.
- **Concrete under the houses** (Stefano: "the houses sit on the grass instead of on concrete", on every track): `Roadside._piazzola` puts a concrete slab under every building in the kit (flag solid+flat+face), on every circuit. In the city the terrain itself is paved: `Mountain._cemento(k, d, x, z)` (overridden by Tokyo and Dubai) writes the green channel of the vertex colours and `shaders/terrain.gdshader` draws slabs with joints there (`cemento_tint`). `Mountain._road_k` = the road point nearest to each vertex.
- **Tokyo, signs** (Stefano: "ramen and sushi are definitely too many, let's keep only 4/5... Japanese ideograms... neon lights and screens projecting images"): 2 RAMEN, 2 SUSHI and 1 KARAOKE stay in English; the others are real Japanese words (`Roadside.PAROLE`), written with the system's Japanese font (`SystemFont`: Yu Gothic / Meiryo; no font file added to the game). It is the only exception Stefano wanted to the "text in English" rule. Neon (`arte/shader/neon.gdshader`, a single MultiMesh), vertical signs, giant screens on the tall buildings (`arte/shader/schermo.gdshader`, images in `assets/schermi/`, reduced from our circuit cards). Test race in Tokyo: 2nd place, no errors.
- **Time of day** (Stefano: "after choosing the circuit, before starting the race, 4 options: day, night, sunset and dawn... manual for the moment"): `scripts/ora.gd` (`Ora.scelta`, a table with sun, diffuse light, haze and sky for each time), applied in `main.gd` after `Meteo` and before the B2 style. In the menu, after the circuit card, the "CHOOSE THE TIME OF DAY" strip (`Menu._mostra_ore`). Tests without the menu: `-- --ora=day|dawn|sunset|night` (also in `tools/foto_luce`). Chicago can now race by day too. It is a TRIAL: if he likes it, Stefano is thinking of a probability percentage per time (like the weather die). Known limits: at night outside the city there are no street lamps (only the player's headlights), the rivals have no headlights, the sunset on the red Riviera is very heavy.
- **Time-of-day wheel** (Stefano, same evening: "instead of the lettering let's put photographs... a select button, and then it will look like a wheel of fortune going click click click... and the time of day comes out at random"; the weather stays as it is): the four cards have photos of the same stretch of Greece at the four times (`assets/ore/ora_*.png`, made with `tools/foto_luce --ora=`); SELECT spins the wheel (`Menu._gira_ruota`: four turns, slower and slower, our own sounds `assets/audio/ruota_tick.wav` and `ruota_fine.wav`) and the race starts at the drawn time. An empty `Ora.scelta` = the circuit's own time (tests without the menu). Very red sunset and hazy dawn: approved by Stefano.
- **Rivals' headlights** (Stefano: "outside the city it is very dark at night, let's put headlights on the rivals' cars"): at night (`Perf.night_level = Ora.buio(...)`) every rival has a shadowless beam and four lit lamps (`Car._add_headlight(true)`). Night race in the Alps: no errors, about 48 FPS.

## 8 December: Puerto Rico, from Stefano's marked map

A new method: Stefano tries each circuit and draws on the minimap, one colour per type of change. Puerto Rico is the first.

- **Small villages** (red marks; Stefano: "I don't like the scattered little houses... small villages with lanes giving access to the circuit, with internal lanes between the houses, nicely made gardens... this will come back on all the other circuits too"): `scripts/paesino.gd` (`Paesino`, reusable by every level). Given a boundary in metres it makes the main street along the long side, the cross streets, two accesses up to the asphalt with a gap in the guardrail (`Coast._rail_skip`), pavements, street lamps, houses from our library in rows on both sides facing the street, and for each house a path, lawn, hedge, palm tree and flowers. In Puerto Rico 4 villages (`Coast.PAESI_COSTA`), 142 houses; the terrain inside the boundaries is a terrace at the circuit's height (`Coast._natural`). The 40 scattered houses and the kit's houses removed (`Coast._zona_ok`).
- **Hills** (green marks, "halved or smoothed"): the two hills keep a third of their relief (`COLLINE_COSTA`).
- **Islets** (clay-coloured marks): the lighthouse one is no longer a round hump but several humps merged with an edge deformed by noise; two new islets to the west and east, with palm trees and rocks (`LOBI_FARO`, `ISOLOTTI_COSTA`, `_build_isolotti`).
- **Old dashboard on top of the new one**: `Hud.show_pause(false)` turned the phone controls and dashboard back on; with `Hud.interfaccia_nuova` (set by `main.gd`) they stay off.
- Tool: `tools/foto_luce.tscn -- --libera=x,height,z,tx,theight,tz;...` to take photos from wherever you like.

**Testing and outcome:** `controlla_terreno` on Puerto Rico: zero points with the terrain above the road. Automated test lap: 3rd place in 1:23.0, no errors, a median of 37 FPS at 720p (minimum 25, maximum 42; PC not free). In the race photos only the new interface can be seen. Not tested by hand: Stefano's exact case (first race after starting from the .bat) and entering a village from its access.

- **Streets that don't end in nowhere** (Stefano, 8/12 evening: "the village streets end in nothing... something realistic"): in `Paesino.piano` a ring joins the ends of all the cross streets, the main street goes from the first to the last cross street (villages narrower than 60 m don't have one), up to 3 accesses to the circuit; a long, narrow village has a single street that comes out on the circuit at both ends. Where a street would remain a dead end, a small round square with a flowerbed and a palm tree appears. Asphalt circles join the junctions. Now 146 houses. Test lap: no errors, terrain in place; FPS not comparable (PC busy: a median of 18 both with the new version and with the previous one put back).

## 8 December, evening: USA City (formerly Chicago Night), from Stefano's marked map

- **Names in the menu**: Puerto Rico becomes CARIBBEAN, Chicago Night becomes USA CITY (`Main.CAMPAIGN`; the internal ids stay `coast` and `night`).
- **Buildings out of place** (Stefano: "many buildings have no collisions and the car goes inside them, others have something invisible in front of them"; "neon floating in the air"): a single cause. The buildings in our library have their origin on a corner of the façade, but `NightCity` treated them as centred: collision, footprint and neon were shifted by half a building from what you see. `NightCity._xf_palazzo` places each model with the centre of its box where it should be. The neon signs are grouped in squares and disappear at the distance of their buildings.
- **Shortcuts and internal roads** (orange marks; "connections of internal roads... small shortcuts in the route"): three roads cross the blocks from one point of the circuit to another (`NightCity.TAGLI`); the side roads end on another road, and the remaining dead ends connect to each other without crossing the circuit. Buildings in rows along the internal roads too.
- **Valid shortcuts** (Stefano: "the system tells me the lap is not valid... if a player wants to cut, he is free to do it"): in `Main._checkpoints_logic` anyone who leaves the circuit and rejoins it further ahead (up to 6 tenths of a lap, in the race direction) carries on from there: position and laps count. It applies to every circuit. No more "Back on track!" warnings and no WRONG WAY when far from the track; "Press B" only with the car stopped.
- **Parks** (green marks; "single trees in the middle of the concrete... realistic park areas"): the kit's isolated trees removed; four parks with lawn, kerb, iron railings with open gates, crossing paths, fountain, rows of trees, street lamps (`NightCity._build_parks`).
- **Time of day in USA City**: the wheel draws the four times with the same probability (25%) on every circuit, here too: no preference for night.

**Testing and outcome:** automated test lap at night without errors, a median of 38 FPS at 720p. Shortcut test (`--provataglio=40`: the car moved 4 tenths of a lap further on): the game recognises the shortcut and the race ends normally. Not tested by hand: really driving along the three shortcuts and hitting the buildings one by one.
- **Crooked neon** (Stefano, on the photo: "I keep seeing crooked neon signs hanging in nothing"): there was a second cause. The neon's sizes were given with `Basis.scaled()`, which in Godot 4 scales along the world axes: on east-west streets it came out right, on north-south streets the strip stuck out perpendicular to the wall, as long as the building. Now the sizes are given along the neon's own axes. Checked by taking the same photo again.

## 8 December, night: Road 66, from Stefano's marked map

- **New start** (black line; Stefano: "since the end goes off the map, do the same with the start too... let's shorten it a little bit, maybe add one more bend"): the road arrives from the north, from off the map, goes down towards the south with an S and joins the old route just before the old 15% bend; the old start in the middle of the desert is gone. In `tracks/deserto.txt` the new command `INIZIO x z degrees` (`TrackLayout.inizio_fisso`) fixes where the road starts in the world: that way all the rest of the route stayed exactly where it was. Race from 13.0 to 11.7 km.
- **Road at ground level** ("the asphalt ribbon sits on a little hill that follows the route... I would bring it back to level 0"): all the climbs and descents removed from the track file; the road is flat and the dunes undulate around its height. The verge next to the asphalt is sand (it used to come out grass green). Asphalt rebaked (`assets/strade/desert.scn`) and minimap redone.
- **Guardrails**: removed along the whole route.
- **3D rocks** (blue mark; "the rocks, the stones that are two-dimensional... we must create 3D objects"): the scanned walls and cliffs (open sheets) and the downloaded pack of stones removed from the desert kit; in their place our own rocks made in code (`Desert.roccia`: a sphere deformed with noise, closed on every side, flat-faced), in 8 shapes among stones, boulders and small mesas, scattered in the desert and in small groups along the road.
- **Western town** ("another 2-3 rows of houses, more western textures, colours and materials... its internal lanes, its connections"): `scripts/western_town.gd` (`WesternTown`), all our own. The town REDROCK is on the 450 m straight: the race road is Main Street, with false-front shops, porches, a boardwalk and signs in English (SALOON, HOTEL, BANK, SHERIFF...); behind, two dirt streets on each side with wooden cabins, adobe houses, barns and corrals; five cross streets cross everything and close the streets into a ring; at the end of the middle cross street the small church and the water tower; an arch with the town's name at both entrances. A single mesh per material in the whole town. Our own textures in `assets/western/`.
- Tool: `tools/fotografa_circuito` no longer makes the photo come out of the terrain (no black bands).

**Testing and outcome:** `controlla_terreno`: zero points with the terrain above the road. Automated test race by day: finish in about 4 minutes, no script errors, a median of 44 FPS at 720p (minimum 19 at the start of the race, maximum 48); 191 buildings in the town, 1693 rocks. Not tested by hand: driving in the town's internal streets, hitting houses, rocks and the arch posts, the night race.

## 8 December, night: 3D rocks on every circuit

Stefano: "the problem of rocks and stones that are flat, in 2D, I'm noticing it on every circuit... let's replace them on every circuit".

- Model check (`tools/controlla_piatti.gd`, new: measures how thin a mesh is and how many open edges it has): the kits' scanned walls and cliffs (`rock_face`, `rock_scan`, `cliff_rock`) are sheets open at the back; the downloaded stone `rock_09` is a thin sheet.
- `scripts/rocce.gd` (`Rocce`): our own rocks born for Road 66 become common to every circuit. 8 shapes closed on every side, drawn in map chunks with a view distance.
- `Roadside._entry`: every rock, boulder, wall or cliff in the roadside kits (`Rocce.KIT`) becomes one of our rocks, with its collision. `Mountain._build_rocks`: the fallen boulders in the cuttings too. Colour per circuit in `Mountain.tinta_rocce` (grey by default; red on Road 66, Riviera and Sydney; light in Greece; sand in Dubai and New Delhi).

**Testing and outcome:** photos in the Alps and in New Delhi with the new rocks; 75 seconds of automated racing in the Alps without errors, a median of 38 FPS. The other circuits were not tested one by one (they use the same code). What remains: the downloaded models far from the road (the red mesas on the horizon of Road 66) and the rocks of the Caribbean islets, which are already our own.

## 8 December, night: Road 66, western houses along the whole route

Stefano tried the town of Redrock: he likes the style of the new houses and wants it on every house along the track; the isolated petrol stations, on the other hand, are "ridiculous" without a service area around them, so for now they are removed.

- Removed from the desert kit: the petrol pumps and signs, the modern houses and sheds; also removed the two stops with a supermarket, a motel and its sign.
- `WesternTown.sparse()` places 44 isolated farms along the whole route with the same building blocks as the town: a board cabin or an adobe house, sometimes a barn and a corral, now and then a general store with a sign (TRADING POST, CAFE, ROADHOUSE...). Only on flat ground, far from the town and from each other; cacti and rocks avoid them.
- Minimap redone.

Testing: terrain above the road at 0 points; automated race finished in 4:01 without script errors, a median of 42 FPS at 720p (minimum 32); crashes only between cars. Not tested by hand.

## 9 December, evening: Alpine with the shortcut and the farms, time of day to choose, Autobahn, Italian Lakes

Four requests from Stefano on the same evening, three from his marked maps.

- **Alpine Circuit, shortcut and farms** (Stefano, on the minimap: "here is the shortcut I was thinking of... make it alive together with the map... two farming areas, cultivated fields with wooden fences, an old 1950s farmhouse, tractors with trailers, silos"): `scripts/alpine.gd` (`AlpineCircuit`, now the `mountain` level). A 373 m lane from the exit of the fourth hairpin to the straight below, resting on the levelled ground around it, with two-sided collision and the guardrail opening with flared ends (a car that touches it slides off instead of getting stuck). On the two sides, where Stefano drew the green boxes, two farms with a farmhouse, barn, silos, gravel yard, cultivated fields, wooden fences, tractors with trailers, hay bales and animals.
- **Time of day to choose** (Stefano: "let's give the player the option of deciding at what time of day he wants to play... let's still always keep the wheel of chance"): in `scripts/menu.gd` the five photos of the times can be clicked (or chosen with the arrows and Enter); the button that spins the wheel is now called RANDOM. Lettering in English: "PICK A PICTURE, OR SPIN THE WHEEL WITH RANDOM".
- **Autobahn Black Forest** (Stefano: "trees and plants inside the left-hand lane, especially towards the end"; "the deterrents... one or two together and scattered... 3-4 zones with 10-12 next to each other"; "increase the traffic decisively"):
  - Trees and grass on the left carriageway: the plants were checked with 8 m cells and the true distance only from the race carriageway. `Interstate._road_dist_at` now counts the other carriageway too.
  - The scattered noise barriers of the roadside kit were removed (`scripts/roadside.gd`). In their place there are 4 fixed zones (at 20, 43, 64 and 86 hundredths of the route, on the straightest stretch nearby), each with 11 panels in a row on each side, with collision (`Interstate._barriere_antirumore`). We understood the "sound deterrents" as noise barriers.
  - Traffic from 9 to 24 cars. With 36 cars the average at 720p dropped to 22 FPS.
- **Italian Lakes** (Stefano: "the red mark is the new start... from now on the circuit will run on the yellow line... we'll go through the middle of the village... the lane in the middle will be the alternative for cutting the circuit... one lane per direction"):
  - `scripts/lakes.gd`. The start is in the south-west village, which has a row of houses on the lake side too, with room for the jetty.
  - In the north the track leaves the shore and runs on a new road (yellow, 579 m) through the middle of the village, now doubled, with houses on both sides, three lanes towards the lake and a few gardens.
  - The old lakefront road (503 m) becomes the shortcut: narrow, one lane per direction with a dashed line, and a stone wall on the lake.
  - `Mountain._ritocca_tracciato` (new) allows the map's track to be changed before the rest is built; `Mountain._paese` accepts a filter for the spots.
  - Road rebaked (`assets/strade/lakes.scn`).
- `scripts/stradina.gd` (new): secondary roads on any line, that is asphalt with the same grain as the track, verges, optional lines, collision and guardrails with flared openings. Lines and verges have triangles facing both ways: the B2 style redoes every material as single-sided, and before half of the lines could not be seen.
- Minimaps redone for the three circuits.

**Testing and outcome:**
- **Alpine:**
  - Terrain above the road at 0 points and above the shortcut at 0 points.
  - A car drives the shortcut from one end to the other in 19 s.
  - 3-lap race finished by everyone without errors, an average of 43 FPS at 720p (minimum 35).
  - When skipping a stretch of the lap (`--provataglio`) no warning and the race continues (45 s test, not to the finish).
- **Autobahn:**
  - Before/after photos of the end of the route: before there was grass on the asphalt and trees in the carriageway, after there is not.
  - Average FPS at 720p in the first 150 s: 32 before, 36 after with 24 cars (minimum 28).
  - Complete race finished in 3:36 without errors, an average of 36 FPS.
- **Italian Lakes:**
  - Terrain above the road at 0 points.
  - Shortcut and lanes: 0 rays from above hitting anything other than asphalt; a car drives the lakefront in 26 s and rejoins the track.
  - Two complete races without errors: in the rain an average of 42 FPS, in the sun 43 (minimum 34). The second one skipping a stretch of the lap: the lap counts.
- Not tested by hand.

## 10 December, evening: New Delhi becomes a dense city, with streets, two shortcuts and triple the traffic

**Request (Stefano, on the marked minimap):** "the two areas surrounded by the green marks must be completely covered with houses... surrounded by 1000 little streets weaving into each other, all leading back to the main road"; no terrain between the first houses and the track; "let's remove the guardrails in the city and inside the city part let's triple the traffic. At least 30 cars per lap must cross our players"; two shortcuts where the red marks were.

**What changed (`scripts/delhi.gd`):**
- The city covers the two green zones: outside the northern half of the lap and inside up to the green line (about 1283 x 727 m). The terrain there is flat and paved with dust-coloured packed earth.
- About 150 streets (24 km of asphalt 5 m wide): a slightly crooked grid, with a few missing stretches (dead ends, bigger blocks). The streets cross the track and act as junctions.
- About 3700 houses:
  - on the track, flush with the pavement (façade 9 m from the centre; before there was a strip of terrain);
  - along the streets and the shortcuts, with the Indian models from the library;
  - inside the blocks, blocks of coloured plaster (12 triangles instead of 5000: they can't be seen from the street, from afar you see the roofs).
- Every house has the black water tank on its roof. The light poles run along the pavement (at 7.6 m).
- For the FPS:
  - the houses are drawn in 100 m groups and disappear beyond 300 m (on the track), 150 m (on the streets) or 260 m (inside the blocks);
  - in each group the street houses come from 4 models;
  - the street houses have no black outline.
- No guardrails in the city; flared gaps where the shortcuts leave the track.
- Two shortcuts, one lane per direction with a dashed line:
  - west, 376 m from the north straight to the west side;
  - east, 486 m from the east bend down to the south-east, in the hills: profile softened to 7% and terrain shaped around it.
- Traffic: 36 cars on the track in the city part (an open stretch of 1536 m) and 8 on the rest of the lap. Before there were 22 in all.
- `scripts/roadside.gd`: the New Delhi poles moved onto the pavement.
- `scripts/main.gd`: in the automated tests, counts the traffic cars crossed per lap.
- Minimap redone.

**Testing and outcome (PC on battery: Italian Lakes, 43 FPS on mains yesterday, about 20 today):**
- Terrain above the road at 0 points.
- Shortcuts:
  - rays from above on the west shortcut: 0 off the asphalt; on the east shortcut: 2 out of 702, on the terrain where it joins the track;
  - a car drives the west shortcut in 23 s and the east one in 29 s and rejoins the track.
- Streets: 0.8% of the rays from above land on the terrain, at the ends of the streets.
- Complete race:
  - finished without errors (1st in 5:20);
  - average FPS at 720p 17.4 (minimum 10), against 21.7 before (minimum 13);
  - cars crossed per lap: 22, 18, 29.
- With 40 cars in the city: 26-29 crossed per lap, but 12 FPS. 30 are kept.
- Not tested by hand.
- Afterwards (Stefano: "try 34-36 cars"), with the PC plugged into the mains, three complete races without errors:

  | Cars in the city | Average FPS at 720p | Minimum FPS | Cars crossed per lap |
  |---|---|---|---|
  | 30 | 35.0 | 24 | 23, 21, 26 |
  | 34 | 38.5 | 29 | 23, 27, 29 |
  | 36 | 35.5 | 21 | 27, 23, 30 |

  The FPS change more from one race to another than between 30 and 36 cars. None reaches 30 crossed in every lap; 36 are kept, as they give the most.


## 10 December, night: Scandinavian Road, 10 cars, time gaps, damage, the player's name

Stefano: Rally Finland is "excessively long" (after 5 minutes he had had enough), then a series of things to fix across the whole game.

**Scandinavian Road (formerly Rally Finland, `tracks/finlandia.txt`, `scripts/finland.gd`):**
- Route from 12.7 to 4.8 km: 8 consecutive stretches of the old route kept, the ones with the tightest series of bends. The old one is in `tracks/_backup_1012/finlandia.txt`.
- The road arrives from 600 m before the start and after the finish continues for 1.3 km, like Road 66 and Autobahn.
- Asphalt from 7.2 to 10.8 m (one lane per direction, wider), no guardrails.
- 14 m of flat terrain beyond the verge, without trees (`Mountain.spalla`, previously fixed at 4 m), then the terrain resumes as before.
- Road rebaked, minimap redone, name in the menu SCANDINAVIAN ROAD.

**In every race (`scripts/main.gd`, `mountain.gd`, `car.gd`, `hud.gd`, `hud_guida.gd`, `title.gd`, `menu.gd`, `save_game.gd`, `traffic.gd`):**
- Grid: the first car with its nose on the start/finish line, the others behind, staggered, one every 6 m. Before, they started ahead of the line.
- 10 cars: the player and 9 rivals (5 before). Prizes $8000/5000/3000/1000, nothing from 5th.
- Rivals with invented common names: Mike Johnson, Tom Miller, Steve Wilson, Hiroshi Tanaka, Takeshi Suzuki, Carlos Garcia, Javier Martinez, Marco Rossi, Luca Bianchi. Abbreviated in the leaderboard, full name on the end-of-race screen (new RESULTS box).
- The player's name: the first time START is pressed (new game or a save without a name) an ENTER YOUR NAME box appears. Name stored in the save (new field `name`), used in the leaderboard, at the end of the race and in the garage (DRIVER: ...).
- B key: it did not really move the car. With Jolt a stopped car went back where it was at the next physics step. Now `Car.place` also puts the car back inside `_integrate_forces`.
- Time gaps without checkpoints: each car's passing time at 33/66/100% of each lap (circuits) or at 30/60/90% and at the finish (routes). Next to the name, the gap to the leader and a green (gained) or red (lost) arrow compared with the previous point. The leader has no gap (Stefano).
- Damage for every car (traffic too):
  - destructible object (guardrail): 5%;
  - fixed object: 0 below 20 km/h, from 0 to 15% between 20 and 60 km/h, then 15% + 3% every 20 km/h, on the speed against the obstacle (not scraping);
  - between two cars: the same formula on the relative speed, half each (proposal, to be confirmed);
  - from 90% no more than 40 km/h; at 100% retirement: for the player WRECKED with no prize, for the rivals DNF in the leaderboard;
  - DAMAGE in % on the dashboard; the B key does not repair.
- Countdown chimes: A, C#, E and the A above at the start, synthesized by `tools/suoni/campanelle_partenza.py` (`assets/audio/conto_*.wav`).
- Automated tests no longer write the real save: they use `user://partita-prove.cfg`, or `--partita=`.

**Testing (PC on mains):**
- Scandinavian Road:
  - terrain above the road at 3 points out of 3391, at most 2 cm (hollows below 0);
  - race with 6 cars finished without errors in 3:17.9, average 35.1 FPS at 720p (minimum 17);
  - with 10 cars 3:21.9, 42.3 FPS (minimum 21).
- 10 cars against 6, complete races without errors:

  | Race | 6 cars: average FPS (min) | 10 cars: average FPS (min) |
  |---|---|---|
  | USA City | 34.3 (18) | 26.1 (11) |
  | New Delhi (with 36 traffic cars) | 34.9 (24) | 24.8 (9) |

- Crashes into a test wall, damage measured against damage expected:

  | Launch speed | Damage measured (speed at impact) | Expected |
  |---|---|---|
  | 30 km/h | 2.4% (26 km/h) | 3.8% |
  | 40 km/h | 6.2% (37 km/h) | 7.5% |
  | 60 km/h | 13.2% (55 km/h) | 15% |
  | 80 km/h | 17.3% (76 km/h) | 18% |
  | 100 km/h | 20.6% (97 km/h) | 21% |
  | 120 km/h | 23.8% (119 km/h) | 24% |
  | 160 km/h | 29.9% (159 km/h) | 30% |
  | 200 km/h | 35.9% (199 km/h) | 36% |

  The difference comes from friction between the launch and the wall.
- At 90% and full throttle for 8 s: maximum 41 km/h. At 100%: WRECKED, prize 0.
- B key with the car upside down 13 m off the road: put back 1.6 m from the centre, upright, in the race direction.
- Name: empty refused (Please type a name), "Sam Taylor" saved and shown as S. TAYLOR in the leaderboard and in full at the end of the race.
- Chimes: at 3, 2, 1 seconds and at the start.
- Not tested by hand.

## 11 December: visible damage, rivals that dodge, stadium horns, new backgrounds

**Request:** Stefano asked for visible damage on every car ("dents, scratches, smoke... with maybe only the hood coming off"). Trying the game he then asked for lighter damage ("I couldn't finish even one race out of 3"), no damage from cones, a hit that counts again on every lap, stadium horns instead of the chimes and exactly one second between 3, 2, 1 and the start. Then: "let's boost the AI that drives the rivals so they avoid obstacles and traffic", in every race. During the day he brought the new backgrounds: START, dealer, a separate page for the workshop, the circuit choice and 14 loading pages, one per circuit.

**How it was built:**
- Visible damage (`scripts/danni_visivi.gd`, `arte/shader/danni_auto.gdshaderinc`): the dents move the model's vertices in the shader (up to 8 per car, deeper with every nearby hit), with scratches, bare metal and dirt. Grey smoke from 50%, black from 90%. The hood is found in the model automatically and after strong frontal hits it flies off and leaves the engine bay dark. The car's materials are copied only at the first hit.
- Damage (`scripts/car.gd`): nothing below 30 km/h, 7% at 60 km/h plus 1.5% every 20 km/h, guardrail 2%, between cars a quarter each. Cones and flying objects do not count. An object counts again as soon as you move away from it. Every hit goes into the `registro_danni.log` log.
- Rivals: three "whiskers" (rays) in front and two from the corners of the nose look at poles, walls and stopped cars up to 60 m away. The rival moves towards the free side and brakes if it can't get through. Obstacles more than 3 m beyond the road edge do not count.
- Start horns (`tools/suoni/campanelle_partenza.py`): a brass sound synthesized by us, notes B-G#-E and a final chord. The countdown follows the real clock.
- Backgrounds (`assets/ui/`): new START page, new dealer (`dealer_bg_1112.jpg`), new WORKSHOP page (`scenes/workshop.tscn`, the same `dealer.gd` with TUNING and PAINT; the dealer keeps MY CARS and FOR SALE and the two are linked by a button). The world map covers the garage while the circuit is being chosen.
- Loading (`scripts/hud.gd`): one photo per circuit. The roller door, taken from the workshop picture, rises with the percentage and goes behind the beam and the car's boot (cut-outs `loading/<id>_front.png`). The bar drawn in the picture fills with bright yellow notches, with the percentage in the circle. The last loading steps still in Italian were translated into English.

**Testing and outcome:**
- Test wall, damage on impact:

  | Speed at impact | Damage |
  |---|---|
  | 37 km/h | 1.5% |
  | 55 km/h | 5.8% |
  | 97 km/h | 9.8% |
  | 159 km/h | 14.5% |
  | 199 km/h | 17.4% |

- Rivals, hits against fixed objects in one race, before → after:

  | Race | Hits against fixed objects | Retired |
  |---|---|---|
  | New Delhi | from 78 to 32 | from 3 cars at 100% to none (maximum 61%) |
  | USA City | from 5 to 2 | — |
  | Alpine | from 2 to 1 | — |
  | Scandinavian Road | — | — |

  - Scandinavian Road: the times stay the same, 189-198 s.
  - New Delhi: the rivals finish higher up, 7 points instead of 5-8.
  - USA City: three rivals are a little slower (270 s instead of 240-250).
- USA City, 10 cars, on the power supply, 720p:
  - with visible damage, an average of 37.3 FPS (minimum 26);
  - without, 38.9 (minimum 28).
- The 14 loading pages photographed at 0, 37 and 100%.
- Real races (Caribbean, Tokyo, New Delhi): roller door and notches up to 100%, without errors.
- START, dealer, workshop and circuit-choice pages photographed.
- Not yet tried by Stefano.

**Name and clean-up (11/12, Stefano):** "the more correct Nitro-Racers is fine": the game is now called Nitro-Racers, as in the new pictures (project and window title, README). The signs in other languages on the loading pages stay: "they are environment illustrations, not real route directions". The interface images no longer in use removed (old title, old dealer, old loading screen with its roller door, old Route 66 menu and the four circuit photos of the old menu).

**Choosing races on the world map (11/12, Stefano: "WORLD MAP RACE SELECTION"):**

- The row of cards is replaced by the neon world map (`scripts/mappa_circuiti.gd`).
- Every race has a glowing dot where it is in the world, a thin broken line and a label with its name. Dot and label are both buttons.
- Where the dots are:
  - Caribbean: Puerto Rico;
  - USA City: Chicago;
  - Road 66: Arizona;
  - Alpine: Switzerland;
  - Autobahn: Black Forest;
  - Italian Lakes: Northern Italy;
  - Scandinavian Road: Finland;
  - French Riviera: Côte d'Azur;
  - Isle of Man: Irish Sea;
  - Greece: Athens;
  - New Delhi, Dubai and Tokyo: their cities;
  - the Australian race: Melbourne.
- The labels were placed by hand in the free spaces, the European ones around the continent, and checked on the photos so that nothing overlaps.
- States:

  | State | Look |
  |---|---|
  | locked | grey, with the padlock; clicking it says how to unlock it |
  | open | electric blue |
  | won | green |
  | selected | pulsing orange |
  | mouse over | everything lights up |

- The positions are in pixels of the image and follow the same fitting as the background. On screens narrower than 16:9 the labels at the edges move inwards.
- Unlocks, saves, time-of-day choice and start stayed as before.
- The Australian race is now called KANGAROO CANYON.
- The old card photos (`assets/carte_circuiti`) and the tool that made them removed.

**Trying a new art direction, "modern American comic" (11/12 afternoon, only on the Alpine circuit, off by default):**

- Stefano wants to leave the soft pastel colours of the B2 style for a modern comic look: solid colours, crisp shadows, black outlines, highlights. Reference: the new loading pages.
- Only the rendering changes (shaders, light, sky, image adjustments), never geometry, physics or gameplay. Everything in `scripts/stile_fumetto.gd`, turned on only with `-- --fumetto`.
- What it does:
  - more saturated colours and contrast on luminance (whites stay white), deeper shadows with a cold blue tint, a crisper light/shadow edge;
  - crisp highlights and sky reflections on glossy surfaces (bodywork, metals);
  - slightly bolder outlines and a full-screen ink pass (`shaders/inchiostro.gdshader`) that draws the silhouettes of mountains, hills, trees and houses, which had no outline before;
  - cobalt-blue sky, full white light, less haze, livelier greens;
  - one palette for each environment (Alpine only for now).
- FPS at 720p, Alpine, 10 cars, on mains: two races per type, before an average of 41.1 and 34.1, after 37.9 and 35.2. The difference is within the variation between one race and another.
- It is extended to the other circuits only after Stefano's approval.

**20-notch rev counter (11/12):** 20 notches again (8 green, 6 yellow, 6 red) instead of 10, with a slight glow behind the lit ones.

**Modern American comic on all 14 circuits (11/12, Stefano: "perfect just as you've worked it... you can make the same changes on all the rest of the circuits too"):**

- The style tried on Alpine is now **on by default** in every race, each with its own palette (shadows, sky, foliage, terrain, sun) in `scripts/stile_fumetto.gd`. To go back to the old B2 style just set `ATTIVO = false` in the same file, or pass `-- --stileb2` at start-up.
- Touch-ups after the photos: New Delhi with cleaner façades, Greece with lighter dry grass (with the new shadows it turned dark brown), Tokyo with less purple shadows (the white houses turned lilac) and neutral foliage (the cherry trees stay pink), Dubai with less purple shadows.
- FPS measured at 720p in a window, 10 cars, 75 s per race, before and after: every difference is within the measurement noise (two identical races differ by ±4 FPS), except the Autobahn at the first measurement (34 → 25); redone three times: 32.2 with the style, 34.1 without, 34.9 without the ink pass.
- Rain, snow, night, dawn and sunset were tried too: the style changes the sky only in clear daytime weather, at night it only touches the materials.

**Circuit preview under the world map (11/12, Stefano: "NITRO RACERS — Dynamic Circuit Preview System"):**

- Under the world map, 88% of the screen wide, a panel shows the 3:1 banner of the circuit under the mouse or of the one chosen with keyboard and pad. A futuristic display frame: cut corners, blue and cyan light, two orange touches, a light glow. No filters or lettering on the banners.
- It opens in about 0.55 s: a dot, a line that widens, the image opening vertically without distortion, a flash on the frame. When the circuit changes it closes back into a line, changes image and reopens (0.28 s). With many quick changes it always ends on the last one. The same circuit does not restart. With no circuit, or on a locked one, the panel stays closed.
- Stefano's 14 banners are in `assets/ui/banners/<id>.jpg`, one per internal identifier (Australia = `sydney`), preloaded. The panel is `scripts/anteprima_circuito.gd`, reusable; the world map (`scripts/mappa_circuiti.gd`) only tells it which circuit to show. The BACK button moved to the top right, because at the bottom it would have covered the panel or the KANGAROO CANYON label.
- Automated test: `tools/foto_anteprima.tscn` (14 correct matches out of 14, quick changes, frame-by-frame animation, 16:9, 16:10, 21:9 and 4:3 formats). On 21:9 screens the panel is short and the banner is cropped a lot, in the middle.

**V3 digital dashboard (11/12, Stefano: "NR-HUD-001 V3"):**

- New dashboard `scripts/cruscotto_v3.gd`, all drawn as vectors (no images): a 36-segment rev counter with a 0-8 scale, speed, gear (R/N/1-6), SHIFT!, damage in percent with a bar, ABS and TCS hexagons, 24-segment nitro. It places itself between the minimap and the leaderboard.
- After the first photos, at Stefano's request, all the lettering is upright (no italics) and "RPM x1000" is back inside the frame.
- The old dashboard stays in the code: `-- --cruscotto-vecchio` to get it back. `-- --cruscotto-demo=...` shows fixed values for photos.
- FPS, Coast, 75 s, two races per type: old an average of 29.7 and 31.5, new 28.4 and 29.1. The difference is within the variation between one race and another.

**Stefano's start sounds (11/12):** `countdown_tick.wav` on 3, 2 and 1, `countdown_go.wav` at GO (from his NR_Countdown_V2.zip, copied without changes). Each sound plays when the number on screen changes (in the race: 2.95 / 1.99 / 0.98 / 0.00 s before the start). The old horns were moved out of the project.

**NR-UI-002 restyling (11/12, Stefano: "go ahead with implementing the approved graphic restyling"):**

- The buttons drawn by Stefano instead of the neon lettering, on the same controls: EXIT, YOUR CAR, GARAGE, DEALER, START RACE, FOR SALE, WORKSHOP, PAINT, arrows, upgrade, coin, MY CARS, BUY A NEW ONE, TUNING, driver badge. Cut out of his boards into `assets/ui/navigation/` (512×512, transparent background).
- Garage: new background with the roller door closed; the player's name now sits on the driver badge's name plate, without "DRIVER:", and shrinks if it is long.
- On mouse-over the button brightens and grows a little, on press it sinks, the active section has a cyan border, unavailable ones are dimmed.
- Tuning: new icons for engine, ECU, exhaust, nitro and suspension. The brakes icon (NR-TUN-005) was missing from the boards: Stefano sent it the same evening and it went in too.
- The buttons that have no drawing stay neon: SELECT/CONFIRM? before choosing the car, BUY … $, DRIVE THIS ONE, SELL, ORIGINAL and OK for the colours.
- Automated test `tools/prova_negozi.tscn` on a test save: 30 checks out of 30 (buttons connected, valid and refused purchase, maximum stage, paint, save written). `tools/foto_negozi_formati.tscn` opens the window at 960×540, 1024×768, 1280×800 and 1680×720.

**Time-of-day choice with Stefano's drawings (11/12 evening, NR-TOD):**

- From his board NR-TOD_Source.png I cut (`tools/taglia_tod.py`, windows checked against transparency) five buttons DAY, DAWN, SUNSET, NIGHT, RANDOM on equal 640×360 canvases and the TIME OF DAY header, in `assets/ui/time_of_day/`.
- Under the world map: the drawn header instead of the lettering, the five buttons in a row, all the same size; the captions under the photos removed (they are already in the drawings). The help line and BACK remain.
- The same controls as before: click on a photo = that time, RANDOM = the same wheel, arrows/Enter/Esc as before. Mouse over: a little brighter and bigger; pressed: smaller; on: a thin pulsing gold outline that follows the bevelled frame.
- Tests: a real click on each of the 4 times and the race started with that light, RANDOM 5 times, keyboard all the way to the race, BACK and Esc, window at 960×540, 1024×768 and 1680×720 (`tools/prova_ore.tscn`, 15 checks out of 15).

## 12 December: the whole project in English

**Request:** Stefano opened the repository and found it entirely in Italian: "translate everything, everything about Nitro-Racers from its birth until today, every single word, exclusively in English."

**What changed:**
- Every document is now written in English only, with no Italian version: this history (`docs/HISTORY.md`, formerly `docs/STORIA.md`), the technical deep dive (`docs/TECHNICAL.md`, formerly `docs/TECNICO.md`), the end-of-session checklist (`docs/UPDATING_THE_HISTORY.md`), the credits (`CREDITS.md`, formerly `CREDITI.md`), the asset register `assets/LICENSES.md`, the track-drawing guide (`tracks/HOW_TO.md`, formerly `tracks/COME_FARE.md`), the README and the instructions for Claude (`CLAUDE.md`). The screenshots folder is now `docs/images/`, with English file names.
- The comments in the scripts, shaders and tools, the log messages of the automated tests and the remaining Italian text shown on screen (camera names, a car name, the pause panel) were translated into English.
- The track maps (`tracks/*.txt`) now use English commands (`STRAIGHT`, `RIGHT`, `LEFT`, `HAIRPIN`, `ELBOW`, `S-BEND`, `CLIMB`, `DESCENT`, `FINISH`...), with English comments. `scripts/track_layout.gd` still accepts the old Italian keywords (`DRITTO`, `TORNANTE`...), so older maps keep working.
- `tools/traduci_inglese.py`, an old one-off tool made only of Italian-to-English text pairs, was removed.
- From now on every new entry in the repository is written in English (rule in `CLAUDE.md` and `docs/UPDATING_THE_HISTORY.md`).
- Not renamed: file names, variable and function names in the code, scene node names and the save file names (`partita.cfg`), because changing them would break the game, the saves and the tools that read them. The messages of past commits stay as they were written: rewriting the public git history is not possible without breaking every copy of it.

**Testing and outcome:** all 22 track maps (the 14 in use and the 8 backups) were read by the new parser in their English form and by the old parser in their Italian form: the road points, gradients, start, finish and warnings come out identical for every one. Every changed script was loaded by Godot 4.7.2 without errors.

