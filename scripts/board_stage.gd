extends Node3D

# Stage for one menu board. Put it last under the board root, named Stage.
# It glides the board camera in from where the last board left it, lifts and
# lights the picked panel, shakes a refused one, and plays the menu sounds.
# A board works without it: the panels are then flat coloured boxes.

const ChimeScript = preload("res://scripts/menu_chime.gd")
const BASE := Color("231c37")
const ACCENT := Color("ad41de")
const GLIDE_TIME := 0.8
const LIFT := 0.18
const REFUSALS: PackedStringArray = ["No slot to continue.", "That slot cannot load.", "Loudness stays in range.", "Nothing to confirm."]

# Camera pose in room space when the last room board closed.
static var room_pose := Transform3D()
static var has_room_pose := false

var board: Node3D
var eye: Camera3D
var room: Node3D
var home := Transform3D()
var start := Transform3D()
var glide := 0.0
var clock := 0.0
var awake := false
var sway := Vector2.ZERO
var aim := Vector2.ZERO
var rests: Dictionary = {}
var punch: Dictionary = {}
var shake: Dictionary = {}
var paints: Dictionary = {}
var last_notice := ""
var notice_pop := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	board = get_parent() as Node3D
	eye = board.get_node_or_null("RigEye") as Camera3D
	room = board.get_node_or_null("Diorama") as Node3D
	_make_paints()
	for choice in board.CHOICES:
		var panel := board.get_node_or_null(choice) as Node3D
		if panel != null:
			rests[choice] = panel.transform
	if _is_overlay():
		_float_over_play()
	if eye != null:
		home = eye.transform
		start = _start_pose()
		eye.transform = start
	last_notice = String(board.notice)
	_add_chime()

# Pause and its sub menus open inside the play scene, so the room is dropped
# and a dark glass plate sits behind the panels instead.
func _is_overlay() -> bool:
	var host := board.get_parent()
	return host != null and host.has_method("open_overlay")

func _float_over_play() -> void:
	for spare in ["Diorama", "SkyFill", "SunLamp"]:
		var node := board.get_node_or_null(spare)
		if node != null:
			node.queue_free()
	room = null
	var plate := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(3.3, 3.2, 0.06)
	plate.mesh = box
	plate.position = Vector3(0, -0.45, -0.25)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(BASE, 0.72)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.2
	glass.emission_enabled = true
	glass.emission = ACCENT * 0.15
	plate.material_override = glass
	add_child(plate)

# Start where the last camera was, so a scene change reads as one camera move.
func _start_pose() -> Transform3D:
	var from := home.translated_local(Vector3(0.8, 0.9, 2.6))
	var live := get_viewport().get_camera_3d()
	if room == null and live != null and live != eye:
		from = board.global_transform.affine_inverse() * live.global_transform
	elif room != null and has_room_pose:
		from = board.global_transform.affine_inverse() * room.global_transform * room_pose
	if from.origin.distance_to(home.origin) < 0.05:
		from = home.translated_local(Vector3(-0.7, 0.25, 0.9))
	return from

func _add_chime() -> void:
	if get_tree().root.get_node_or_null("MenuChime") != null:
		return
	var chime := ChimeScript.new()
	chime.name = "MenuChime"
	get_tree().root.add_child.call_deferred(chime)

func _chime() -> Node:
	return get_tree().root.get_node_or_null("MenuChime")

func _process(delta: float) -> void:
	awake = true
	clock += delta
	_move_eye(delta)
	_move_panels(delta)
	_pop_notice(delta)

func _move_eye(delta: float) -> void:
	if eye == null:
		return
	glide = minf(glide + delta / GLIDE_TIME, 1.0)
	var t := ease(glide, -2.4)
	var pose := start.interpolate_with(home, t)
	# Parallax: the camera leans toward the mouse and drifts a little on its own.
	sway = sway.lerp(aim, 1.0 - exp(-4.0 * delta))
	var drift := Vector3(sin(clock * 0.45) * 0.08 + sway.x * 0.35, cos(clock * 0.37) * 0.05 - sway.y * 0.2, 0)
	eye.transform = pose.translated_local(drift).rotated_local(Vector3.UP, sway.x * 0.04)
	if room != null:
		room_pose = room.global_transform.affine_inverse() * eye.global_transform
		has_room_pose = true

func _move_panels(delta: float) -> void:
	var picked: String = board.CHOICES[board.index]
	var k := 1.0 - exp(-12.0 * delta)
	var i := 0
	for choice in rests:
		var panel := board.get_node_or_null(choice) as Node3D
		i += 1
		if panel == null:
			continue
		var rest: Transform3D = rests[choice]
		var lift := 0.0
		var grow := 1.0
		var tilt := 0.0
		if choice == picked:
			lift = LIFT
			grow = 1.06
			tilt = sin(clock * 2.2) * 0.05
		elif board._row_disabled(choice):
			lift = -0.08
		punch[choice] = maxf(float(punch.get(choice, 0.0)) - delta * 3.0, 0.0)
		shake[choice] = maxf(float(shake.get(choice, 0.0)) - delta * 2.5, 0.0)
		grow += float(punch[choice]) * 0.18
		var jolt := sin(clock * 55.0) * float(shake[choice]) * 0.12
		var bob := sin(clock * 1.4 + i * 0.9) * 0.02
		var goal := rest.translated(Vector3(jolt, bob, lift))
		goal.basis = rest.basis.rotated(Vector3.UP, tilt).scaled(Vector3.ONE * grow)
		panel.transform = panel.transform.interpolate_with(goal, k)

func _pop_notice(delta: float) -> void:
	var note := board.get_node_or_null("Notice") as Label3D
	if note == null:
		return
	notice_pop = maxf(notice_pop - delta * 3.0, 0.0)
	note.scale = Vector3.ONE * (1.0 + notice_pop * 0.25)

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseMotion):
		return
	var size := get_viewport().get_visible_rect().size
	var point: Vector2 = event.position
	aim = (point / size - Vector2(0.5, 0.5)) * 2.0
	var hit := pick(point)
	if hit >= 0 and hit != board.index:
		board.index = hit
		board._refresh()
		cue("move")

# Index of the panel under a screen point, or -1. Disabled panels never match.
func pick(point: Vector2) -> int:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return -1
	for i in board.CHOICES.size():
		var choice: String = board.CHOICES[i]
		if board._row_disabled(choice):
			continue
		var panel := board.get_node_or_null(choice) as MeshInstance3D
		if panel == null or panel.mesh == null:
			continue
		if _screen_rect(cam, panel).has_point(point):
			return i
	return -1

func _screen_rect(cam: Camera3D, panel: MeshInstance3D) -> Rect2:
	var box := panel.mesh.get_aabb()
	var rect := Rect2()
	for corner in 8:
		var spot := panel.global_transform * box.get_endpoint(corner)
		if cam.is_position_behind(spot):
			return Rect2()
		var flat := cam.unproject_position(spot)
		rect = Rect2(flat, Vector2.ZERO) if corner == 0 else rect.expand(flat)
	return rect

func _make_paints() -> void:
	var idle := StandardMaterial3D.new()
	idle.albedo_color = BASE.lightened(0.18)
	idle.roughness = 0.45
	idle.metallic = 0.2
	idle.rim_enabled = true
	idle.rim = 0.4
	var lit := StandardMaterial3D.new()
	lit.albedo_color = ACCENT.darkened(0.15)
	lit.roughness = 0.3
	lit.emission_enabled = true
	lit.emission = ACCENT
	lit.emission_energy_multiplier = 0.45
	var dull := StandardMaterial3D.new()
	dull.albedo_color = Color(0.17, 0.16, 0.19)
	dull.roughness = 0.9
	paints = {"idle": idle, "lit": lit, "dull": dull}

func paint(panel: MeshInstance3D, active: bool, blocked: bool) -> void:
	var kind := "idle"
	if blocked:
		kind = "dull"
	elif active:
		kind = "lit"
	panel.material_override = paints[kind]
	var label := panel.get_node_or_null("Caption") as Label3D
	if label != null:
		label.modulate = Color(0.5, 0.5, 0.55) if blocked else Color.WHITE

# Board events: "move", "press", "back", and "note" after the notice changed.
func cue(kind: String) -> void:
	if kind == "note":
		_note()
		return
	if not awake:
		return
	var picked: String = board.CHOICES[board.index]
	var chime := _chime()
	if kind == "press":
		punch[picked] = 1.0
		if picked in ["Back", "No", "Resume"]:
			kind = "back"
	if chime != null:
		chime.cue(kind)

func _note() -> void:
	var text := String(board.notice)
	var note := board.get_node_or_null("Notice") as Label3D
	var refused := _is_refusal(text)
	if note != null:
		note.modulate = Color(1.0, 0.45, 0.5) if refused else Color(0.85, 0.95, 1.0)
	if text == last_notice:
		return
	last_notice = text
	notice_pop = 1.0
	if not refused or not awake:
		return
	shake[board.CHOICES[board.index]] = 1.0
	var chime := _chime()
	if chime != null:
		chime.cue("reject")

func _is_refusal(text: String) -> bool:
	return text in REFUSALS or text.begins_with("bad_") or text.begins_with("needs_")
