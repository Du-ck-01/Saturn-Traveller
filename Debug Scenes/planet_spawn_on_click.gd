extends Camera3D

var planet: CelestialBody

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	planet._mass_pow_8 = 1200
	

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
			var mouse_pos: Vector2 = event.global_position
			var new_planet = planet
