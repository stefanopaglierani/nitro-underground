# Updating the history at the end of a session

The repository is public and it is Stefano's portfolio: whoever visits must see where the game stands
and how it got there. That is why **every work session that changes the game ends by
updating the documentation**, in the same pull request or commit as the work (or in a small separate one).

**Everything is written in English only** (Stefano's rule, 12/12/2026): documents, comments in the code,
commit messages and pull request descriptions. Stefano writes in Italian in the chat: translate his
words when you quote them. No Italian version and no Italian summary.

## End-of-session checklist

1. **[docs/HISTORY.md](HISTORY.md)**
   - Add a line to the "At a glance" table (version or date, one line, link to the PR or branch).
   - Add a section at the bottom with this layout:

     ```markdown
     ## v0.X — Short title (day month)

     ![description](images/v0.X-something.jpg)

     **Request:** what Stefano asked for, in his own words (translated) when they are telling.

     **How it was built:** the technical solutions, understandable even by someone who does not
     program, with the files where they live (`scripts/...`). Numbers only if really measured.

     **Testing and outcome:** how it was checked (test bench, autotest, screenshots) and,
     if he has already tried the version, what Stefano thought of it.
     ```
   - If Stefano has tried an earlier version, add his verdict to that entry.
2. **[README.md](../README.md)**
   - The version badge at the top.
   - "In 30 seconds" (number of versions and days), "What's in the game", "How it is built,
     in short", "How it changed" and "Repository structure" if they have changed.
   - The screenshots if the game now looks different.
3. **[docs/TECHNICAL.md](TECHNICAL.md)**: if the way something works changes (physics, circuits,
   graphics, audio, performance), update the right section. If the physics changes, run the test
   bench again at 30, 60 and 120 ticks and update the two tables.
4. **[CREDITS.md](../CREDITS.md) and `assets/LICENSES.md`**: every new asset recorded; if it is NC or
   from a real brand, added to the list "What could not be used".
5. **Screenshots**: in `docs/images/`, JPGs of at most 1280×720, quality about 80
   (under 400 KB each), with English file names. Images without a version in the name (`race-*.jpg`, `menu-*.jpg`,
   `panorama-*.jpg`) **always show the current version**: redo them when the game changes look,
   and keep the old ones with the version in the name (e.g. `v0.11-race-coast.jpg`) for the history.

## How to redo the screenshots

From the project folder, after `godot --headless --import` (`xvfb-run` is needed):

```bash
G="xvfb-run -a -s '-screen 0 1280x720x24' godot --rendering-driver opengl3 --resolution 1280x720"
# Starting garage (--reset-garage = as at first start, before choosing the car)
$G -- --reset-garage --menushot=out/garage.png
# START page and dealer (--panel=color or --panel=tune opens a panel, --dealercar=<id> picks the car)
$G -- --titleshot=out/start.png
$G res://scenes/dealer.tscn -- --dealershot=out/dealer.png --tab=tune   # --tab=mine|shop|tune, --panel=color
# Race: with --shots it also saves a picture of the loading page at every stage
# Race: 6 pictures during a race driven by the autopilot
$G res://scenes/main.tscn -- --autotest --level=desert --car=charger_1970 --shots=out/
# Panoramas of a circuit (fractions of the lap; "s" = panoramic view, "h" = from above)
$G --script tools/shot.gd -- desert out/ 0.15s 0.45s 0.3h
# Circuit maps
godot --headless --script tools/map_preview.gd -- out/
```

Rendering in a container without a GPU is slow: about 20 minutes per race.

## Writing rules

- In English, simple sentences, understandable by someone who does not program.
- Tell the true story: what Stefano asked for, what was done, what went wrong.
  Do not claim something was tested on the PC when it was not.
- The game, style and car decisions are Stefano's: write it that way.
- No names of sessions, threads or internal project paths; only public links
  (PRs, files in the repository).
- Do not add builds, zips or unused models to the repository.

## Where to find the information

- The session's pull requests (title and description).
- `git log` of the working branch.
- The project memory, where every session notes what Stefano asked for and what was done.
