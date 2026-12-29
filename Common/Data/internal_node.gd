class_name InternalNode extends OctreeNode

## Children of this internal node. Should only be internal nodes or tree nodes
var _children: Array[OctreeNode] = [null, null, null, null, null, null, null, null]

var parent: InternalNode = null

## Sum of all childrens mass
var center_of_mass: Vector3 = Vector3.ZERO

var sum_mass: float = 0

## Represents the positions of the 8 quadrants in the children array
enum quadrant {
	NWF = 1, NEF = 0, SWF = 2, SEF = 3,#F = front -> z *= -1
	NWB = 5, NEB = 4, SWB = 6, SEB = 7 #B = back -> z *= 1
}

## Bounds that this internal node covers
var bounds: AABB = AABB(Vector3.ZERO, Vector3.ZERO)

func add_child_leaf(b: LeafNode) -> bool:
	print("Adding new leaf node.")
	return _add_child(b)

func add_child_body(b: CelestialBody) -> bool:
	var new_leaf: LeafNode = LeafNode.new()
	new_leaf.set_body(b)
	print("Casting celestial body to leaf node and adding...")
	return _add_child(new_leaf)
	# Check overlaps in the 4 quadrants
	# Case 1: No overlaps
		# Add it into the slot
	# Case 2: Overlaps with other leaf node
		# store the other overlapper
		# Create a new Internalnode covering the area of that quadrant
		# run add child on that new node with the first body (which will always add it)
		# run add child with the second body, which could either add it or create another internal node
	# Case 3: Overlaps with an internal node
		# Run add child on the internal node it overlaps with.

func _add_child(b: LeafNode) -> bool:
	## Bounds are default set to false, cannot add children with incorrect bounds.
	if not bounds:
		printerr("Bounds set to 0! Cannot add children to octree.")
		return false
	
	if not b.has_body():
		return false
	
	## An eigth of the AABB
	var transform: Transform3D = Transform3D.IDENTITY.scaled(Vector3.ONE * 0.5)
	
	var quadrant_bounds: AABB = AABB(bounds) * transform
	
	var q_offset: Vector3 = Vector3(bounds.size.x / 2, bounds.size.x / 2, bounds.size.x / 2)
	
	for quad in quadrant:
		var new_offset: Vector3 = q_offset
		# Applys transformation to new_offset per quadrant
		match quadrant[quad]:
			quadrant.NWF:
				new_offset.x = 0
				new_offset.z = 0
			quadrant.NWB:
				new_offset.x = 0
			quadrant.NEF:
				new_offset.z = 0
			quadrant.NEB:
				pass
			quadrant.SWF:
				new_offset.x = 0
				new_offset.y = 0
				new_offset.z = 0
			quadrant.SWB:
				new_offset.x = 0
				new_offset.y = 0
			quadrant.SEF:
				new_offset.y = 0
				new_offset.z = 0
			quadrant.SEB:
				new_offset.y = 0
			
		if _add_by_quadrant(quadrant[quad], new_offset, b, quadrant_bounds):
			print("Adding new node to quadrant %s" % quad)
			return true
	
	printerr("Failed to add new node at position %s!" % b.get_body_position())
	return false

## Tries to add a leaf based off of the given quadrant. Returns if the addition was successful
func _add_by_quadrant(addition_index: int, quadrant_offset: Vector3, leaf: LeafNode, current_quadrant: AABB) -> bool:
	var internal: InternalNode
	
	current_quadrant.position = bounds.position + quadrant_offset
	
	if current_quadrant.has_point(leaf.get_body_position()):
		if _children[addition_index] == null:
			print("Adding leaf %d as child." % leaf.get_instance_id())
			_children[addition_index] = leaf
			return true
		else:
			if _children[addition_index] is InternalNode:
				
				return (_children[addition_index] as InternalNode).add_child_leaf(leaf)
				
			elif _children[addition_index] is LeafNode:
				
				print("Creating new internal node as %s and %s occupy the same quadrant." % [leaf.get_instance_id(), _children[addition_index].get_instance_id()])
				
				internal = InternalNode.new()
				internal.parent = self
				internal.bounds = current_quadrant
				var temp = _children[addition_index]
				_children[addition_index] = internal
				var added = internal.add_child_leaf(temp) && internal.add_child_leaf(leaf)
				return added
	return false

## Maybe not needed, probably can just rebuild the tree
#func remove_child(n: Variant) -> void:
	#if(n is not LeafNode):
		#printerr("Tried to remove a non leaf node, cancelled.")
		#return
	#if(not(n in _children)): 
		#printerr("Tried to remove a leaf node not in this internal node.")
		#return
	#
	#_children[_children.find(n)] = null
	#var remaining: int = 0
	#var stored_child : LeafNode = null
	#for c in _children: 
		#if c!= null: 
			#remaining += 1
			#stored_child = c
	#
	#if remaining == 1 and parent != null:
		#print("Internal node deleted a child and has only one child remaining. \n Replacing internal node with remaining child in parent.")
		#parent.remove_child(self)
		#parent.add_child_leaf(stored_child)

## Updates the sum mass. Occurs automatically after any node is added or removed.
func update_center_of_mass() -> void:
	update_sum_mass()
	center_of_mass = Vector3.ZERO
	var numerator: Vector3 = Vector3.ZERO
	var denominator: float = 0
	for c in _children:
		if c is InternalNode:
			c.update_center_of_mass()
			numerator += c.center_of_mass * c.center_of_mass
			denominator += c.sum_mass
			
		if c is LeafNode:
			numerator += c.get_body_mass() * c.get_body_position()
			denominator += c.get_body_mass()
	if (not numerator) and (not denominator):
		#printerr("Found no masses in this internal node.")
		center_of_mass = Vector3.ZERO
		return
	
	center_of_mass = center_of_mass + (numerator / denominator)
	
	print("Center of mass updated to %s" % center_of_mass)

## Updates the sum mass of all descendants of this internal node.
func update_sum_mass() -> void:
	sum_mass = 0
	for c in _children:
		if c is InternalNode:
			c.update_sum_mass()
			sum_mass += c.sum_mass
		if c is LeafNode:
			sum_mass += c.get_body_mass()

func get_children() -> Array[OctreeNode]:
	return _children
