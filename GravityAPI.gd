extends Node

## The gravitational constant.
const G = 6.6743 * pow(10, -7.5)

## Maximum distance a celestial body can be from a point to still influence it.
## 
## Not realistic to real life.
const MAX_INFLUENCE_DISTANCE = 500000.00

const MIN_INFLUENCE_DISTANCE = 0.00001

## Repository of all celestial bodies in a given scene.
var _bodies: Array[CelestialBody]

## Adds a new body to track the gravitational pull of.
func add_body(b: CelestialBody) -> void:
	if(b not in _bodies):
		_bodies.append(b)
	else:
		printerr("Attempted to add a body that is already in the repository!")
## Gets the current influence of gravity for a given point and its current velocity.

func get_acceleration(position: Vector3) -> Vector3:
	var influence: Vector3 = Vector3()
	for b in _bodies:
		var offset: Vector3 = b.global_position - position
		var r: float = offset.length()
		
		if r > MAX_INFLUENCE_DISTANCE or r < MIN_INFLUENCE_DISTANCE: continue
		var m: float = b.mass
		influence += offset / r * (G * m) / (r * r)
	return influence
	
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
