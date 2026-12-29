class_name Octree extends RefCounted
## Array holding all bodies currently in the octree
var _bodies: Array[CelestialBody] = []

## Bounds of the area the octree will consider

var root: InternalNode = InternalNode.new()

func _init(bounds: AABB) -> void:
	root.bounds = bounds


## Rebuilds the tree from the bodies it has currently been given.
func rebuild() -> void:
	for b in _bodies:
		root.add_child_body(b)
	
	print("Current octree size: %d" % get_size(root, 0))
	root.update_center_of_mass()
	print("Found root center of mass at %s" % root.center_of_mass)
		
func add_body(b) -> void:
	root.add_child_body(b)

func get_size(node: OctreeNode, current_size: int = 0) -> int:
	if node is LeafNode:
		return current_size + 1
	if node is InternalNode:
		for c in node.get_children():
			current_size += get_size(c)
		return current_size
	
	return 0
