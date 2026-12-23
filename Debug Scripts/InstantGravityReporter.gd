extends RigidBody3D

var prediction_paths: Array[Path3D]
var prediction_single: Path3D
var apply_force: InputEventKey = null
@export var propulsion: float = 0.35
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(OS.get_processor_count())
	for i in range(20):
		var rot = deg_to_rad(i - 10)
		var new_curve: Curve3D = GravityApi.calculate_line(global_position, Vector3.RIGHT.rotated(basis.z, rot), 120)
		var path = Path3D.new()
		get_tree().current_scene.add_child.call_deferred(path)
		path.curve = new_curve
		prediction_paths.append(path)
	
	prediction_single = Path3D.new()
	get_tree().current_scene.add_child.call_deferred(prediction_single)
	prediction_single.curve = GravityApi.calculate_line(global_position, linear_velocity, 3000, 1000)
		
	
func _process(_delta: float) -> void:
	for i in range(prediction_paths.size()):
		var rot = deg_to_rad(i - 50)
		var new_curve: Curve3D = GravityApi.calculate_line(global_position, linear_velocity.rotated(basis.z, rot), 120)
		prediction_paths[i].curve = new_curve
	
	prediction_single.curve = GravityApi.calculate_line(global_position, linear_velocity, 300, 100)
	#print(linear_velocity)

func _unhandled_input(event: InputEvent) -> void:
	var permissible = [KEY_W, KEY_S, KEY_A, KEY_D, KEY_SPACE]
	if event is InputEventKey:
		if event.pressed and event.keycode in permissible:
			apply_force = event
		else:
			apply_force = null
		#apply_central_force(transform.basis.x * 1000)
	else:
		apply_force = null
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	#prediction_path.curve = GravityApi.calculate_line(global_position, linear_velocity, 1000)
	pass

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	var man_acc = propulsion
	var accel = GravityApi.get_acceleration(global_position)
	state.linear_velocity += accel * state.step
	global_position.z = 0.0
	var min_rot = -5.0
	var max_rot = 5.0
	state.angular_velocity = state.angular_velocity.clamp(Vector3.ONE * min_rot, Vector3.ONE * max_rot)
	if apply_force:
		match apply_force.keycode:
			KEY_W:
				state.linear_velocity += man_acc * global_transform.basis.y
			KEY_S:
				state.linear_velocity += man_acc * global_transform.basis.y * -1
		
		match  apply_force.keycode:
			KEY_A:
				state.linear_velocity += man_acc * global_transform.basis.x * -1
			KEY_D:
				state.linear_velocity += man_acc * global_transform.basis.x
		
		if apply_force.keycode == KEY_SPACE:
			state.angular_velocity = Vector3.ZERO
			state.linear_velocity += linear_velocity * -1 * 1.5
			
