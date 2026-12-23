extends Node3D

var celestial_body_scene : PackedScene = preload("res://celestial_body.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for point in get_children():
		if point is Marker3D:
			var new_body: CelestialBody = celestial_body_scene.instantiate()
			add_child(new_body)
			new_body.global_position = point.global_position
			new_body._mass_pow_8 = 1200
			GravityApi.add_body(new_body)
