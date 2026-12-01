class_name CelestialBody extends Node3D

## The mass of the body, multiplied by 10^8
@export var _mass_pow_8: float = 0.33
var mass: float = 0
## The radius of the body. Will always assume the radius is the scale of the largest axis.
var radius: float = 1.0

func _ready() -> void:
	_mass_pow_8 = _mass_pow_8 * pow(10, 8)
	mass = _mass_pow_8
	radius = radius * max(scale.x, scale.y, scale.y) / 2.0
	GravityApi.add_body(self)
