class_name Octree extends RefCounted
## Array holding all nodes currently in the octree
var _nodes: Array[Variant] = []

## Bounds of the area the octree will consider
## NOTE: This will need to be changed to an array of 8 points or an equivalent
## Data type if this system is going to work in a 3D sense.
@export var tracked_boundary: Rect2
