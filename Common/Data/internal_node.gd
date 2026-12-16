class_name InternalNode extends RefCounted

## Children of this internal node. Should only be internal nodes or tree nodes
var _children: Array[Variant] = [null, null, null, null]

## Represents the positions of the 4 quadrants in the children array
enum quadrant {
	NW = 1, NE = 0, SW = 2, SE = 3
}

## Bounds that this internal node covers
var bounds: Rect2
