extends Node

# Menu sounds. The stage adds one of these under the tree root, so a sound
# keeps playing after the board that asked for it changes the scene.
# It plays on the Master bus, so the loudness setting applies.

const SOUNDS := {
	"move": preload("res://assets/obsydianx_interface_sfx/cursor_style_5.ogg"),
	"press": preload("res://assets/obsydianx_interface_sfx/confirm_style_2_001.ogg"),
	"back": preload("res://assets/obsydianx_interface_sfx/back_style_2_001.ogg"),
	"reject": preload("res://assets/obsydianx_interface_sfx/error_style_2_001.ogg"),
}
const QUIET_DB := -14.0

var players: Dictionary = {}
var pending := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for kind in SOUNDS:
		var player := AudioStreamPlayer.new()
		player.stream = SOUNDS[kind]
		player.volume_db = QUIET_DB
		add_child(player)
		players[kind] = player

# A press waits until the end of the frame: if the board refuses the choice
# in the same frame, only the reject sound plays.
func cue(kind: String) -> void:
	if kind == "press" or kind == "back":
		pending = kind
		_flush.call_deferred()
		return
	if kind == "reject":
		pending = ""
	_play(kind)

func _flush() -> void:
	if pending != "":
		_play(pending)
	pending = ""

func _play(kind: String) -> void:
	var player: AudioStreamPlayer = players.get(kind)
	if player != null:
		player.play()
