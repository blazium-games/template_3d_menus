extends Node3D

# Play yard for the pause menu. Not a game.
# Halt opens the pause scene over this node.

const SlotRules = preload("res://scripts/slot_rules.gd")
const PrefsRules = preload("res://scripts/prefs_rules.gd")
const HALT := "res://scenes/menus/halt_board.tscn"
# Menus open in front of the yard, not inside the deck. Their own camera moves with them.
const OVERLAY_SPOT := Vector3(0, 1.8, 6.5)

var slots: RefCounted
var prefs: RefCounted
var overlay: Node = null
var elapsed := 0.0

func _ready() -> void:
	slots = SlotRules.new()
	prefs = PrefsRules.new()
	prefs.recall_prefs()
	var guard: Node = get_node_or_null("/root/BootGuard")
	if guard != null:
		guard.set_loudness(prefs.loudness)
	elapsed = float(SlotRules.resume_seconds)
	SlotRules.resume_seconds = 0
	SlotRules.from_pause = false
	if get_tree().paused:
		get_tree().paused = false
	var eye : Node = get_node_or_null("RigEye")
	if eye is Camera3D:
		(eye as Camera3D).current = true
func _process(delta: float) -> void:
	elapsed += delta
	var readout : Node = get_node_or_null("SecondsReadout")
	if readout is Label3D:
		readout.text = "Seconds %d" % int(elapsed)
	_wiggle()

# Something moving so a frozen pause is easy to see. Replace with your game.
func _wiggle() -> void:
	var marker := get_node_or_null("Marker") as Node3D
	if marker != null:
		marker.rotation.y = elapsed * 1.2
		marker.position.y = 0.6 + absf(sin(elapsed * 2.4)) * 0.5
	var buddy := get_node_or_null("Buddy") as Node3D
	if buddy != null:
		buddy.position.y = 0.1 + absf(sin(elapsed * 3.1)) * 0.25
func played_seconds() -> int:
	return int(elapsed)

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("halt"):
		return
	if overlay != null and is_instance_valid(overlay):
		return
	SlotRules.from_pause = true
	SlotRules.return_scene = HALT
	open_overlay(HALT)
	get_viewport().set_input_as_handled()

func open_overlay(next_path: String) -> void:
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
		overlay = null
	overlay = load(next_path).instantiate()
	if overlay is Node3D:
		(overlay as Node3D).position = OVERLAY_SPOT
	add_child(overlay)
	_show_readout(false)
	if get_tree() != null:
		get_tree().paused = true

func close_overlay() -> void:
	if overlay != null and is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null
	_show_readout(true)
	SlotRules.from_pause = false
	if get_tree() != null:
		get_tree().paused = false

# The readout sits behind the menu column, so it hides while a menu is open.
func _show_readout(shown: bool) -> void:
	var readout : Node = get_node_or_null("SecondsReadout")
	if readout is Label3D:
		readout.visible = shown
