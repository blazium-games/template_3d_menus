# Review: Menus 3D (phase 2)

## What was missing or weak

- **It did not look 3D.** Every board was a column of flat grey boxes with billboard labels on a dark blue clear colour, one directional light, no shadows, no scene. Apart from the camera it could have been a 2D menu.
- **No transitions.** Each menu change swapped the scene hard, so moving between menus had no sense of place.
- **Feedback.** The picked panel only changed colour (gold). A refused choice only changed a small line of text. No sound at all.
- **Mouse.** A click only counted within 90 pixels of a panel middle, and hovering did nothing.
- **Play yard.** A green box and a gold cube under a flat blue background.
- **Docs.** README media links were relative (broken in the release zip), no credits, no publishing section.

## What changed

- **Room diorama** (`scenes/menus/diorama.tscn`): a furnished room built from KayKit Furniture and Mixed Bag props, with a back window and KayKit Forest trees outside, ceiling beams, warm lamps with shadows, a flickering stove light (`scripts/room_life.gd`), and dust motes. A shared environment (`scenes/menus/room_sky.tres`) adds a dusk sky, SSAO, glow, filmic tonemapping, and volumetric fog, so the sun makes a visible shaft through the window.
- **Stations.** Every board instances the room with the inverse of its own station, so each menu stands at a different spot (main by the couch, settings by the stove, credits by the side shelves, save by the cabinet, load by the bookshelf, confirm closer in).
- **Stage node** (`scripts/board_stage.gd`) in each board: the camera glides in from the last board's camera pose (kept in room space across scene changes), drifts slowly, and leans toward the mouse for parallax. The picked panel lifts toward the camera, grows a little, and glows with the Hub accent. Disabled panels sink and go grey. A press gives a short punch. A refused choice shakes the panel, turns the notice red, and plays the error sound. Hovering a panel selects it, and clicks use the panel's on-screen outline.
- **Panels** are thicker (0.14 m) with the captions on their face in the monogram font, instead of billboards.
- **Pause** and its sub menus drop the room and float over the play yard on a dark glass plate. The camera glides in from the play camera.
- **Sounds** (`scripts/menu_chime.gd`): move, confirm, back, and error tones from ObsydianX Interface SFX at -14 dB on the Master bus (loudness setting applies). The player lives under the tree root so a confirm sound survives the scene change. A press that the board refuses plays only the error tone.
- **Play yard**: sky, fog, sun shadows, KayKit trees, rocks, grass, a hopping chicken plushie, a spinning marker, a bigger seconds readout and a pause hint. Everything freezes while paused.
- **Input**: arrow keys and Enter added next to W, S, and F.
- **Board scripts**: the shared block gained `_cue` and delegates `_paint` and click picking to the Stage when it exists. Rules, slots, prefs, node names, and the test contract are unchanged.
- **Capture driver**: waits for the camera glide before clicking, and holds on the credits board.
- **Docs**: absolute media URLs, header image, Publish on Blazium Games, Credits, `assets/CREDITS.md`, `docs/.gdignore`.

## Still left

- Boards are still copies of one shared script block (by design: copy one scene and one script). A change to shared behaviour has to be made in seven files.
- The gamepad left stick does not navigate (only the d-pad), because joystick motion events would repeat every frame without a small repeat timer.
- The four sound files are 6 seconds long with a silent tail. They are fine to play, but trimming them would save about 150 KB.
- When the camera glides between two distant stations it passes close to the new panels for a few frames. A real camera path (via a midpoint) would look calmer.
- The window light uses volumetric fog, which costs GPU time on weak machines. Turn off `volumetric_fog_enabled` in `room_sky.tres` if needed.
