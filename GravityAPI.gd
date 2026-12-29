extends Node

## The gravitational constant.
const G = 6.6743 * pow(10, -7.5)

## Minimum quotient required to recurse down in the octree when calculating gravity.
const theta = 0.5

## Maximum distance a celestial body can be from a point to still influence it.
## 
## Not realistic to real life.
const MAX_INFLUENCE_DISTANCE = 500000.00

const MIN_INFLUENCE_DISTANCE = 0.00001

## Repository of all celestial bodies in a given scene.
var _bodies: Array[CelestialBody]

var tree: Octree

var tracked_area: float = 500

## Array of threads used by the batch
var batch_line_threads: Array[Thread]

## Bounds that the gravity api cares about for the tree.
## NOTE: Set this to a definitive value later.
var tree_bounds: AABB = AABB(Vector3.ONE * (-tracked_area / 2), Vector3.ONE * tracked_area)

func _ready() -> void:
	tree = Octree.new(tree_bounds)
	tree.rebuild()
	
	initialize_calculation_threads()

func initialize_calculation_threads() -> void:
	for i in range(4):
		batch_line_threads.append(Thread.new())
## Adds a new body to track the gravitational pull of.
func add_body(b: CelestialBody) -> void:
	print("Adding new body to scene.")
	_bodies.append(b)
	tree.add_body(b)
	tree.rebuild()

## Gets the current influence of gravity for a given point and its current velocity.

func get_acceleration(position: Vector3) -> Vector3:
	var influence: Vector3 = Vector3()
	
	for b in _bodies:
		influence += _calc_acc_from_body(b, position)
	
	#influence = _get_accel_octree(position, tree.root)
	
	return influence

func _get_accel_octree(from_pos: Vector3, node: OctreeNode) -> Vector3:
	var ret_vec: Vector3 = Vector3()
	if node is LeafNode:
		ret_vec += _calc_acc_from_body(node.get_body(), from_pos)
	elif node is InternalNode:
		var s = node.bounds.size.x # Side length of that area
		var d = from_pos.distance_to(node.center_of_mass)
		if (s / d) < theta:
			ret_vec += _calc_acc(node.center_of_mass, node.sum_mass, from_pos)
		else:
			for c in node.get_children():
				ret_vec += _get_accel_octree(from_pos, c)
	return ret_vec

func _calc_acc_from_body(body: CelestialBody, position: Vector3) -> Vector3:
	return _calc_acc(body.global_position, body.mass, position)

## Calculates the effect of a single body on a single position in space.
func _calc_acc(body_position: Vector3, body_mass: float, position: Vector3) -> Vector3:
	var offset: Vector3 = body_position - position
	var r: float = offset.length()
	if r > MAX_INFLUENCE_DISTANCE or r < MIN_INFLUENCE_DISTANCE: return Vector3.ZERO
	var m: float = body_mass
	return offset / r * (G * m) / (r * r)
	

## Returns a new vector with one frame of gravity applied to it
## Will not work correctly long term if called perpetually in anything other than a custom integration.
func apply_gravity(velocity: Vector3, point: Vector3, delta: float) -> Vector3:
	return velocity + get_acceleration(point) * delta

## Predicts the path that the given initial posiiton and velocity will lead to. Will 
func calculate_line(initial_position: Vector3, initial_velocity: Vector3, iterations: int, max_distance: float = 0) -> Curve3D:
	var refinement: float = Engine.physics_ticks_per_second # Cannot lower refinement without the matching stopping
	var curve: Curve3D = Curve3D.new() #
	var current_position = initial_position #
	var current_velocity = initial_velocity #
	var delta: float = 1.0 / refinement #
	for i in range(iterations):
		## Terminating early if it gets close to an intersection with a body
		for b in _bodies: #Possible candidate for optimization
			if current_position.distance_to(b.global_position) < b.radius: return curve
			
		curve.add_point(current_position) #
		current_velocity = apply_gravity(current_velocity, current_position, delta)
		current_position += current_velocity * delta
		if(current_position - initial_position).length() > max_distance and max_distance > 0: break
	return curve

#func batch_calculate_line(initial_position: Vector3, initial_velocity: Vector3, iterations_per_line: int, arc_start: float, arc_end: float, max_sl_distance: float = 0) -> Array[Curve3D]:
	#
	#pass
