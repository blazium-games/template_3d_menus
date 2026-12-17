# Menus 3D

![Menus 3D](https://raw.githubusercontent.com/blazium-games/template_3d_menus/master/docs/media/header.png)

![Menus 3D screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_menus/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_menus/blob/master/docs/media/preview.mp4)

The same menus as lit 3D panels inside a small furnished room. Each menu has its own spot in the room, and the camera glides from one spot to the next when you change menus. Copy one board scene and its script. Slots and prefs match the 2D starter.

## What you get

- A main menu with Play, Continue, Save, Load, Settings, Credits, and Quit, each one a thick 3D panel in a lit room (sun through the window, lamps, a stove, dust in the light). The selected panel lifts toward you and glows purple. A refused choice shakes and plays a short error sound.
- Each menu stands at its own station in the room: main in the middle, settings by the stove, credits by the shelves, save by the cabinet, load by the bookshelf. The camera glides between them and leans a little toward the mouse.
- Pause opens over the play scene as panels on a dark glass plate.
- Quiet menu sounds for move, confirm, back, and refusal. They follow the loudness setting.
- A three-slot save and load. Load greys out empty slots. Saving over a used slot asks first.
- Settings for loudness (0.0 to 1.0 in steps of 0.1) and fullscreen, kept in `user://menu_prefs.cfg`.
- A small play yard with a seconds counter. Esc opens the pause menu in front of it and freezes the counter.
- A yes or no board before quitting and before an overwrite.
- When a choice is refused, a line under the panels says why: "No slot to continue.", "That slot cannot load.", "Loudness stays in range.".

## How to play

- W and S, the up and down arrows, or d-pad up and down move the selection. Pointing at a panel with the mouse also selects it.
- F, Enter, a left click on a panel, or gamepad X confirms.
- Esc (or gamepad Start) goes back. On the main menu it asks to quit. In the play yard it opens pause.

## Where to start editing

- `scripts/front_board.gd` and `scenes/menus/front_board.tscn`: the main menu. `CHOICES` lists the rows and `_activate` says what each row does.
- `scripts/slot_rules.gd`: save slots and the rules that refuse a save or a load.
- `scripts/prefs_rules.gd`: loudness and fullscreen.
- `scripts/board_stage.gd`: the Stage node in every board. Camera glide, panel lift and glow, mouse hover, shake on refusal, and sounds. Delete the Stage node and a board still works, only flat.
- `scenes/menus/diorama.tscn`: the room behind the menus. Each board instances it with the inverse of its station, so the room stays put while boards sit at different spots. `scenes/menus/room_sky.tres` is the shared lighting environment.
- `scripts/menu_chime.gd`: the menu sounds. Swap the four ogg files to change them.
- `scripts/play_yard.gd`: swap this scene for your game. Keep `open_overlay`, `close_overlay`, and `played_seconds` so pause and save still work.
- `tools/capture/capture.tscn`: the scripted run used for the preview. It also prints CHECK lines for each menu rule.

Follow-on scene: `scenes/play_yard.tscn`.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/menus/front_board.tscn`.

## Controls

Stride north and stride south (W, S, arrows, d-pad) move the selection. Primary (F, Enter, left click, gamepad X) confirms. Halt goes back. On the main menu, halt asks you to quit. On the play scene, halt opens the pause menu.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_menus, reset_menus, set_halt, exercise_menus`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Copy one menu

Copy one scene and its matching script. Save, load, pause, and confirm also need `scripts/slot_rules.gd`. Settings also needs `scripts/prefs_rules.gd`. For the 3D look also copy `scripts/board_stage.gd`, `scripts/menu_chime.gd`, `scripts/room_life.gd`, `scenes/menus/diorama.tscn`, `scenes/menus/room_sky.tres`, and the `assets/` folder, or delete the Stage and Diorama nodes from the copied board.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur` (the `@blazium-games/cli` package). The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Credits

Furniture, props, and trees are KayKit packs by Kay Lousberg, the font is monogram by datagoblin, and the menu sounds are Interface SFX by ObsydianX. All are CC0. The full list is in [assets/CREDITS.md](assets/CREDITS.md).


## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
