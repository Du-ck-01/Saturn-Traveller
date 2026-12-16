class_name LeafNode extends RefCounted

var _body: CelestialBody

## Sets the tracked body to this new body.
func setBody(b: CelestialBody) -> void:
	_body = b
