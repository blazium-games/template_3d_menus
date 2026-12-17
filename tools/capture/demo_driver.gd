extends Node

# Demo driver for the preview video. Not part of the menus.
# It opens the main menu and presses keys and the mouse on a timer,
# then prints CHECK lines so a run also tests the menus.
# Slot files and prefs it touches are put back the way they were at the end.
# Record: blazium --path . res://tools/capture/capture.tscn --write-movie out.avi --fixed-fps 30

const SlotRules = preload("res://scripts/slot_rules.gd")
const PrefsRules = preload("res://scripts/prefs_rules.gd")
const FRONT := "res://scenes/menus/front_board.tscn"
const GAP := 10

# Each row is [action, value]. "key" sends one key, "click" clicks a panel,
# "check" compares something on screen, "wait" holds for value frames.
var script_rows: Array = [
	["wait", 20],
	["key", KEY_S], ["key", KEY_F],
	["check", "notice:No slot to continue."],
	["wait", 24],
	["key", KEY_S], ["key", KEY_F],
	["check", "scene:KeepBoard"],
	["key", KEY_F],
	["check", "notice:Slot 1 kept."],
	["key", KEY_F],
	["check", "scene:ConfirmBoard"],
	["check", "notice:Overwrite slot 1?"],
	["key", KEY_F],
	["check", "scene:KeepBoard"],
	["key", KEY_ESCAPE],
	["check", "scene:FrontBoard"],
	["key", KEY_S], ["key", KEY_S], ["key", KEY_S], ["key", KEY_S], ["key", KEY_F],
	["check", "scene:PrefsBoard"],
	["key", KEY_S], ["key", KEY_F], ["key", KEY_F], ["key", KEY_F],
	["check", "notice:Loudness stays in range."],
	["check", "loudness:1.0"],
	["wait", 16],
	["key", KEY_ESCAPE],
	["wait", 18],
	["click", "Credits"],
	["check", "scene:ThanksBoard"],
	["wait", 45],
	["key", KEY_ESCAPE],
	["wait", 18],
	["click", "Load"],
	["check", "scene:RecallBoard"],
	["check", "blocked:Slot2"],
	["key", KEY_S],
	["check", "picked:Back"],
	["key", KEY_W], ["key", KEY_F],
	["check", "scene:PlayYard"],
	["wait", 30],
	["key", KEY_ESCAPE],
	["check", "paused:true"],
	["key", KEY_S], ["key", KEY_S], ["key", KEY_F],
	["key", KEY_S], ["key", KEY_F],
	["check", "notice:Slot 2 kept."],
	["key", KEY_ESCAPE],
	["key", KEY_S], ["key", KEY_S], ["key", KEY_S], ["key", KEY_F],
	["check", "notice:Quit this starter?"],
	["key", KEY_S], ["key", KEY_F],
	["check", "scene:HaltBoard"],
	["key", KEY_F],
	["check", "paused:false"],
	["wait", 30],
	["done", 0],
]
var row := 0
var hold := 0
var held_key := 0
var failures := 0
var kept_files: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Engine.is_editor_hint():
		return
	_stash_files()
	_start.call_deferred()

func _start() -> void:
	# Step out of current_scene so the menus can swap scenes under the driver.
	get_tree().current_scene = null
	get_tree().change_scene_to_file(FRONT)

func _process(_delta: float) -> void:
	if held_key != 0:
		_send_key(held_key, false)
		held_key = 0
	if hold > 0:
		hold -= 1
		return
	if row >= script_rows.size():
		return
	var step: Array = script_rows[row]
	row += 1
	var action: String = step[0]
	if action == "wait":
		hold = int(step[1])
	elif action == "key":
		_send_key(int(step[1]), true)
		held_key = int(step[1])
		hold = GAP
	elif action == "click":
		_click_panel(String(step[1]))
		hold = GAP
	elif action == "check":
		_check(String(step[1]))
	elif action == "done":
		print("DEMO done failures=%d" % failures)
		_restore_files()
		get_tree().quit()

func _send_key(code: int, down: bool) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)

func _click_panel(panel_name: String) -> void:
	var board := _board()
	var cam := get_viewport().get_camera_3d()
	if board == null or cam == null:
		return
	var panel: Node = board.get_node_or_null(panel_name)
	if not (panel is Node3D):
		return
	var point := cam.unproject_position((panel as Node3D).global_position)
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = point
		ev.global_position = point
		ev.pressed = down
		Input.parse_input_event(ev)

# The board on screen: the pause overlay when one is open, else the scene.
func _board() -> Node:
	var scene := get_tree().current_scene
	if scene != null and "overlay" in scene and is_instance_valid(scene.overlay):
		return scene.overlay
	return scene

func _check(spec: String) -> void:
	var parts := spec.split(":", true, 1)
	var board := _board()
	var got := ""
	if board == null:
		got = "<none>"
	elif parts[0] == "scene":
		got = board.name
	elif parts[0] == "notice":
		got = String(board.notice)
	elif parts[0] == "loudness":
		got = "%.1f" % float(board.prefs.loudness)
	elif parts[0] == "blocked":
		got = parts[1] if board._row_disabled(parts[1]) else "open"
	elif parts[0] == "picked":
		got = board.CHOICES[board.index]
	elif parts[0] == "paused":
		got = str(get_tree().paused)
	var ok := got == parts[1]
	if not ok:
		failures += 1
	print("CHECK %s %s (got %s)" % ["ok" if ok else "FAIL", spec, got])

func _demo_paths() -> PackedStringArray:
	var slots := SlotRules.new()
	var paths := PackedStringArray([PrefsRules.new().prefs_path])
	for i in range(SlotRules.SLOT_MIN, SlotRules.SLOT_MAX + 1):
		paths.append(slots.slot_path(i))
	return paths

# Remember the player's real slots and prefs, then start the demo from empty.
func _stash_files() -> void:
	for path in _demo_paths():
		if FileAccess.file_exists(path):
			kept_files[path] = FileAccess.get_file_as_string(path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _restore_files() -> void:
	for path in _demo_paths():
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		if kept_files.has(path):
			var file := FileAccess.open(path, FileAccess.WRITE)
			if file != null:
				file.store_string(kept_files[path])
				file.close()
