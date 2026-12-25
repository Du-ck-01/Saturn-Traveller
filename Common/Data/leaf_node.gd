class_name LeafNode extends RefCounted

var _body: CelestialBody

## Sets the tracked body to this new body.
func set_body(b: CelestialBody) -> void:
	_body = b

func get_body_position() -> Vector3:
	return _body.global_position

func get_body_mass() -> float:
	return _body.mass

func has_body() -> bool:
	return _body != null

func get_body() -> CelestialBody:
	return _body
