# Building Mesopotamania

## What you need

- **Godot 4.8, standard version.** The .NET version can't export Godot 4 projects to the web, and this project is all GDScript anyway.
- **Export templates for 4.8**, if you want to make a build. In Godot, open Editor > Manage Export Templates and click Download and Install.

There are no plugins or packages to install.

## Run it from source

```
git clone https://github.com/saedarm/Mesopotamania.git
```

Open Godot, click Import, choose `project.godot`, then press F5. The first import takes a few seconds.

To open one level directly, open its `.tscn` file in `levels/` and press F6. That works for looking around, but the game will think you're on the first level for saving and cards. For real testing, go through the map.

## Web build

In Godot: Project > Export > Web > Export Project. Save it as `build/web/index.html`.

From a terminal, with `godot` being your Godot 4.8 program:

```
mkdir -p build/web
godot --headless --import
godot --headless --export-release Web
```

In Windows PowerShell, use `mkdir build\web` for the first line.

Double-clicking `index.html` won't work, because browsers block the game files when they're opened from disk. Serve the folder instead:

```
python -m http.server 8000 --directory build/web
```

Then open http://localhost:8000. You can also skip all this and press the Remote Debug button at the top right of the Godot editor, which builds the game and opens it in your browser.

The export is single-threaded, so the web host doesn't need any special headers.

## Windows build

In Godot: Project > Export > Windows > Export Project. From a terminal:

```
mkdir -p build/windows
godot --headless --import
godot --headless --export-release Windows
```

You get one file, `build/windows/Mesopotamania.exe`, about 105 MB. It isn't signed, so Windows may warn people the first time they open it.

## The GitHub Pages copy

Every push to `main` rebuilds the web version and publishes it at https://saedarm.github.io/Mesopotamania/. The steps are in `.github/workflows/pages.yml`, and progress shows in the repo's Actions tab.

In a fork, first go to Settings > Pages and set Source to "GitHub Actions". When you move to a newer Godot, change both version lines at the top of that file.

## Put it on itch.io

1. Make the web build.
2. Zip the files inside `build/web`, so that `index.html` is at the top of the zip and not in a folder.
3. On itch.io, create a project and set Kind of project to HTML.
4. Upload the zip and tick "This file will be played in the browser".
5. Set the size to 1280 x 720 and turn on the fullscreen button.
6. Fill in the generative AI question. This game's code, writing and art were made with AI help.

## Where things are

| Where | What's in it |
|---|---|
| `game.gd` | Save file, level list, soldier options, sounds, button styles |
| `menu.gd` | Title, map, soldier, options, opening and ending pages |
| `hud.gd` | What's drawn over a level: goal, buttons, speech, bag, pause |
| `items.gd` | Every item: name, description and picture |
| `levels/level.gd` | The rules all levels share |
| `levels/fights.gd` | Waves, bosses, bullets and civilians |
| `levels/scenery.gd` | Drawing helpers for backgrounds |
| `levels/level_*.gd` | One file per level: people, puzzles and all its dialogue |
| `characters/` | People, the player and enemies. Bosses build on `boss.gd` |
| `minigames/` | One file each, built on `mini.gd` |

## Common changes

**Dialogue.** Search for the line in `levels/level_*.gd`. Each line is written as `[who, "words"]`.

**How it feels.** Run speed, jump height and reload time are at the top of `characters/player.gd`. How long gunmen aim is at the top of `characters/rifleman.gd`.

**Boss health.** Change `full` in `cart.gd`, `forklift.gd` or `thrower.gd`.

**Items.** Add the name and description to `ALL` in `items.gd`, and a drawing to `picture()` below it.

## Add a level

1. Copy `levels/level_camp.gd` and `levels/level_camp.tscn`, rename both, and point the new `.tscn` at the new script. Camp is the shortest level, so it's the easiest to start from.
2. Fill in the functions listed at the top of `levels/level.gd`. `_build()` places everything, `_paint_back()` draws the background, `goal()` and `hint()` tell the player what to do, and `give()` handles items.
3. In `game.gd`, add the level to `LEVELS` just before Camp, raise `CAMP` by one, and add one more `false` to `done` (it's set in two places).
4. In `menu.gd`, add a map position to `PINS` just before Camp's. In `_picture()`, add its two colors to `skies` in the same spot, draw its picture as case 3, and make Camp's case 4.

Story levels unlock in the order they're listed. The "What happened after" page opens after the last one.

Anything the player does that should be saved goes through `mark("some_name")`, and `has("some_name")` checks it later. To let a later level know about it, set it on `Game.story` in `remember()`.

## Saves

The save is a JSON file. On Windows it's `%APPDATA%\Godot\app_userdata\Mesopotamania\save.json`. In a browser it's kept in that browser's storage for the site.

If you change a level so much that a half-finished save would break it, raise `VERSION` in `game.gd`. Players keep their finished levels, cards and soldier, and only restart the level they were in.
