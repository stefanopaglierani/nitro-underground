# How to draw (or change) a circuit

Every circuit is a small text file in this folder (the file names are the original Italian ones,
kept so as not to break the game):

| File | Race |
|---|---|
| `montagna.txt` | Alpine Circuit |
| `costa.txt` | Caribbean (formerly Puerto Rico) |
| `citta_notte.txt` | USA City (formerly Chicago Night) |
| `deserto.txt` | Road 66 (route) |
| `autostrada.txt` | Autobahn Black Forest (route, dual carriageway; formerly Interstate 80) |
| `lago.txt` | Italian Lakes |
| `delhi.txt` | New Delhi |
| `finlandia.txt` | Scandinavian Road (route, formerly Rally Finland, snowy) |
| `riviera.txt` | French Riviera (route) |
| `isola_man.txt` | Isle of Man |
| `grecia.txt` | Greece |
| `tokyo.txt` | Tokyo |
| `sydney.txt` | Kangaroo Canyon |
| `dubai.txt` | Dubai |

It opens with any text editor (Notepad is perfectly fine) and reads like satnav
directions: **one piece of road per line**, from the start until you are back at the start. The game
reads the file and builds the road, the guardrails, the terrain and the rivals' racing line.

## The commands

| Write | What it does | Example |
|---|---|---|
| `STRAIGHT 300` | a 300-metre straight | `STRAIGHT 450` |
| `RIGHT 90` | a 90° right-hand bend (radius 60 m) | `RIGHT 45 120` = a wide, fast bend |
| `LEFT 60 30` | a 60° left-hand bend with a 30 m radius (tight) | |
| `HAIRPIN RIGHT` | hairpin (a 180° turn), radius 16 m | `HAIRPIN LEFT 22` |
| `ELBOW LEFT` | elbow corner (a sharp 90°), radius 14 m | `ELBOW RIGHT 18` |
| `CHICANE RIGHT` | chicane: a quick right-left-right | `CHICANE LEFT 45` = nastier |
| `S-BEND RIGHT 40` | S bend: 40° to the right and straight away 40° to the left | `S-BEND LEFT 30 90` |
| `CLIMB 8` | from here the road climbs by 8% | |
| `DESCENT 6` | from here the road goes down by 6% | |
| `FLAT` | from here the road is level again | |
| `START` | the start line is here | |
| `OPEN` | a route, not a circuit: the road does not close into a loop | |
| `FINISH` | the finish line of a route (`OPEN`) is here | |
| `ORIGIN 100 -250 90` | where the road begins in the world (x, z in metres) and which way it heads (0 = east, 90 = south) | |

- The **radius** (the number after the degrees) decides how tight the bend is: small = slow
  (15-30 m), big = fast (80-150 m). If you don't write it, it is 60.
- Everything after `#` is a comment: the game ignores it.
- Upper or lower case doesn't matter.
- The game was born with Italian commands, which it still understands: `DRITTO` (straight), `DESTRA` (right),
  `SINISTRA` (left), `TORNANTE` (hairpin), `GOMITO` (elbow), `ESSE` (S bend), `SALITA` (climb), `DISCESA` (descent),
  `PIANO` (flat), `PARTENZA` (start), `APERTO` (open), `ARRIVO` (finish), `INIZIO` (origin).

## The two golden rules

1. **The bends must make a full turn.** Count right-hand bends as + and left-hand ones
   as -: at the end you must reach +360 (clockwise circuit) or -360. A hairpin is worth
   180, an elbow 90, chicanes and S bends are worth 0. If you are a little off, the game adjusts
   the bends by itself and lengthens or shortens the straights a little to close the lap. (Routes marked `OPEN` don't need to close.)
2. **The road must not pass over itself.** Keep parallel stretches at least 30-40 m
   apart, otherwise the guardrails touch.

## To check the map

Just ask me "check the desert map" (or send me the changed file): I run
`tools/map_preview.gd`, which draws the circuit seen from above and says how long it is, the
minimum distance between two stretches and whether anything is wrong. Then I prepare a new version for the PC.

If you want to try it yourself on the PC with Godot:

    godot --headless --script tools/map_preview.gd -- folder_where_to_save_the_images

## Example: a short circuit (1.7 km)

Copy these lines into a new file, for example `tracks/test.txt`:

    START
    STRAIGHT 400          # start straight
    ELBOW RIGHT           # +90  hard braking!
    STRAIGHT 250
    CHICANE LEFT          # 0
    STRAIGHT 100
    RIGHT 90 50           # +90
    CLIMB 6
    STRAIGHT 120
    HAIRPIN LEFT 22       # -180
    FLAT
    STRAIGHT 120
    HAIRPIN RIGHT 22      # +180
    STRAIGHT 200
    RIGHT 90 40           # +90
    STRAIGHT 150
    RIGHT 90 60           # +90

Total of the bends: +90 +90 -180 +180 +90 +90 = 360. The two hairpins have a radius of 22 because with
the normal radius (16) the two lanes of the hairpin would be only 32 m apart and the guardrails would
touch: exactly the kind of mistake the map check reports.
