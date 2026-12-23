class_name Octree extends RefCounted
## Array holding all bodies currently in the octree
var _bodies: Array[CelestialBody] = []

## Bounds of the area the octree will consider

var root: InternalNode = InternalNode.new()

func _init(bounds: AABB) -> void:
	root.bounds = bounds

func rebuild() -> void:
	for b in _bodies:
		root.add_child_body(b)
		
func add_body(b) -> void:
	root.add_child_body(b)
