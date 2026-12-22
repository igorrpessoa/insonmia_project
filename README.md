# Jogo de Terror (Godot 4)

A first-person horror game about a night-shift security guard. Visitors show up at the booth window,
and you decide who gets in by checking their ID card against the computer's database.
Code, comments and file names are in English; everything the player reads is in Portuguese.

## Running
1. Install Godot 4.3+ (https://godotengine.org).
2. In the Project Manager, click Import and pick `project.godot`.
3. Press F5.

## How to play
A visitor appears at the window (left) and leaves an ID card on the desk.
Click the **monitor** (or the card) to open the computer and check the ID against the database:
**ID, job title and photo** (the birth date is only in the database, not on the card). Then click **LIBERAR** (allow) or **NEGAR** (deny).
A red dot on the monitor means unread e-mail. There is no narration: after a decision the visitor just leaves,
and after the last visitor of the day the screen fades to black, a big "Dia X" shows the new day and the booth
fades back in (after the last day, back to the main menu). Fade and title timings: `scripts/day_transition.gd`.
The pauses are `DAY_START_PAUSE_SECONDS` and `DAY_END_PAUSE_SECONDS` in `scripts/game.gd`.

A document in the Documents app can be locked with a 5-digit password: add `"password": "12345"` to it in
`DOCUMENTS` (`scripts/data/game_data.gd`). Once the player opens it, it stays open until the end of the game.

The computer windows work like normal programs: drag the title bar to move, drag an edge or corner to
resize, and click the square button (or double-click the title bar) to maximize to the whole desktop and back.

### Reading dialogue
Every line break in a piece of dialogue starts a new sentence, and the text box starts over.
The sentence is typed out normally. **Press any button** (mouse or keyboard, except ESC) to show it
completely; press again to start the next sentence. While there is unread text, presses only advance the text,
so decisions only become possible after everything was read. A blinking arrow means "press to continue".

## Days and visitors
- **4 days** (`TOTAL_DAYS` in `scripts/data/game_data.gd`), from **20/04/2001** (`FIRST_DAY_DATE`). The date is shown
  on the computer taskbar and in the e-mails; each day is the next calendar day.
- **Day 1 is scripted** (`SCRIPTED_QUEUE`): Guarda Mike, then someone with a correct ID, then someone with exactly
  one flaw (ID or job title). The rest of the day is random.
- **Rules from the e-mails** (`RULES`): whoever breaks an active rule must be **denied even with a correct ID**.
  Day 2 on: Bruno Miller was fired (he always shows up on day 2). Day 3: only IT may enter (Analista de TI,
  Estagiária de TI, Técnico de Redes, Engenheiro de Dados). Day 4: nobody older than 30 (age on that day,
  from the birth date in the database). Each day someone breaks the active rule with a correct ID.
  The debug queue print shows `RULE: ...` next to them.
- Every day the **regulars** show up (people with `"regular": true`), everyone with a line for that day
  (see below), plus 2 to 4 random people from the rest of the roster.
- At the start of each day the whole queue is decided: who comes, who should be let in, and what is wrong with each forged ID.
- A person with `"threat": true` **always** has an incorrect field when they show up (they must be denied).
- Everyone else has a 50% chance of being valid. Someone who must be denied has 1 or 2 **flaws**:
  wrong ID, wrong job title or a different photo (`FLAW_TYPES`).
- Every day has at least one person who should enter and one who should not.
- **Fixed queue positions:** a person can have `"queue_position": {day: position}` (1 = first, 3 = third...).
  The guard is `{1: 1, 2: 1, 3: 1, 4: 1}`: first on every day. Days that are not listed keep the random order.
  A position past the end means "last"; if two people want the same spot, the one listed first in `game_data.gd`
  keeps it and the other takes the nearest free spot.
- Visitors **fade in** when they arrive (the dialogue starts once they are fully visible) and **fade out** when they
  leave: right after a decision, or when a talk-only visitor is dismissed. Decisions are blocked during the fade-in
  (`FADE_SECONDS` in `scripts/game.gd`).
- A person **without** `job_title`, `birth_date` and `photo` (like "Guarda Mike") has no ID card and is not in the
  database: they only talk, then leave when you press a button. They need no decision and do not count in the score.
- Dialogue (`"lines"`) is **by day**: `{"day_1": "...", "day_3": "..."}`. A person with a line for a day **always**
  shows up that day and says it. On days without a line they use a generic one (if they are drawn).
- IDs follow letter + 3 digits + 2 letters (e.g. `K482QX`) and are generated for every new game.
- In debug builds the day's queue is printed to the Output panel. `GameState.new_game(12345)` replays a game with a fixed seed.

## Menus and settings
The game opens on a main menu (New game, Settings, Quit). **ESC** in the booth opens the pause menu
(Continue, Settings, Quit to menu) and freezes the game. Inside the computer, ESC only closes the computer.
Settings: **Fullscreen** (F11 anywhere), **Window size** (exact multiples of 480x270 that fit your monitor) and
**Scaling** (*pixel perfect* or *fill the screen*). Choices are saved to `user://config.cfg`.

## Resolution and font
- The game runs at **480x270**. It lives in `scripts/screen.gd`; to change it, edit that file and
  Project Settings > Display > Window.
- The font is **Silkscreen** (`fonts/Silkscreen`), applied project-wide by `theme/game_theme.tres`
  (Project Settings > GUI > Theme > Custom). It must be used at size 8 or multiples of 8.
  Text drawn from code (`draw_string`) takes the font from `scripts/game_fonts.gd`.

## Art
- Character art: set `"sprite": "res://art/<file>.png"` on a person in `scripts/data/game_data.gd`. It is drawn at its
  real size, centered at the bottom of the booth window (250x180 px), and fades in/out like the silhouette. Without a
  sprite, a generic silhouette is drawn.
- `res://art/wallpaper.png`: computer wallpaper, screen sized (480x270; the bottom 16 px are under the taskbar).
- `res://art/pc.png`: the computer on the desk (120x100). Only the monitor is clickable; if you redraw it,
  update `MONITOR_RECT` and `MONITOR_GLASS_RECT` in `scripts/game.gd`.
- Lights: the booth is dark and lit by a ceiling lamp (it flickers, more every day), the monitor and the
  moonlight in the window (`scripts/booth_lighting.gd`). Their pixel-art textures are generated by code;
  to draw your own, save `res://art/light_lamp.png`, `light_monitor.png` or `light_window.png`
  (white = full light, black = none; the light is centered on the image).
- App icons: the path of each one is the `icon` field in `scripts/apps/registry.gd`. Any size works.
  Without the PNG, a colored square is shown. Use the **2D Pixel** import preset for PNGs.

## Adding an app
1. Copy `scripts/apps/app_template.gd` to `scripts/apps/app_<name>.gd` and build the content in `build(window_size)`.
   Lay it out with anchors, so it follows the window when the player resizes or maximizes it.
   (`refresh()` is optional and runs every time the computer opens.)
2. Add one entry to `APPS` in `scripts/apps/registry.gd` (id, icon, name, size, color, script; `min_size` is optional).
3. Put the icon in `res://art/` and set its path in the entry's `icon` field.

The icon appears by itself, and the window can already be moved, resized, maximized, overlapped and closed.

## Project structure
- `scripts/game.gd`: the booth (window, ID card, computer, buttons, input)
- `scripts/booth_lighting.gd`: darkness, lights and the lamp flicker
- `scripts/day_transition.gd`: fade to black between days and the big "Dia X" title
- `scripts/text_display.gd`: typewriter text box with sentence-by-sentence reading
- `scripts/game_state.gd`: autoload `GameState` (day, queue, visitors, e-mails, score)
- `scripts/generator.gd`: IDs, flaws and each day's queue (seeded)
- `scripts/data/game_data.gd`: configuration, roster, documents, e-mails and texts
- `scripts/computer.gd`, `scripts/app_window.gd`, `scripts/apps/`: the desktop, its windows and apps
- `scripts/portrait.gd`: ID photo drawn from code (placeholder)
- `scripts/main_menu.gd`, `scripts/pause_menu.gd`, `scripts/settings_panel.gd`: menus
- `scripts/pixel_button.gd`, `scripts/pixel_ui.gd`, `scripts/button_navigator.gd`: reusable menu pieces
- `scripts/game_settings.gd`: autoload `GameSettings` (fullscreen, window size, scaling)
- `scripts/screen.gd`, `scripts/game_fonts.gd`: resolution and fonts
