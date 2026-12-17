extends Node3D

# The room behind the menus. Flickers the stove and breathes the lamps a little.
# Pure decoration: menus never read anything from here.

var clock := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	clock += delta
	var stove := get_node_or_null("Lights/StoveGlow") as OmniLight3D
	if stove != null:
		stove.light_energy = 1.5 + sin(clock * 9.0) * 0.15 + sin(clock * 23.0) * 0.1
	var lamp := get_node_or_null("Lights/LampGlowLeft") as OmniLight3D
	if lamp != null:
		lamp.light_energy = 1.4 + sin(clock * 1.3) * 0.05
