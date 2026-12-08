class_name GravityBody
extends Node3D
const G: float = 6.67428e-11
const Au: float = 149597870700
const invAu: float = 1.0/Au
const sunmass: float = 1.989e30

@export_group("Physical Properties")
@export var mass: float = 1.0
@export var mass_mult: float = 1.0
@export var radius: float = 1.0
@export var initial_velocity: Vector3 = Vector3.ZERO
@export var circular_start: bool = false
@export_enum("N/A", "Solar", "Centauri") var star_system: int = 1
@export var semi_major_axis_au: float = 0 
@export var direction: int = 1
@export var velocity: Vector3 = Vector3.ZERO
@export var acceleration: Vector3 = Vector3.ZERO
var temp_force: Vector3 = Vector3.ZERO
var unscaled_position: Vector3 = Vector3.ZERO

@export_group("Visual Properties")
@export var body_color: Color = Color.ORANGE_RED

func resolve_position(mult:float):
	unscaled_position = unscaled_position + velocity * mult + 0.5 * acceleration * (mult**2)
	position = unscaled_position * 4696000 * invAu
	#print(position)

func resolve_force(bodies):
	for b in bodies:
		var magnitude:float = (b.unscaled_position-unscaled_position).length()
		if magnitude != 0:
			var grav:float = (G * (b.mass * 10**b.mass_mult * mass * 10**mass_mult)) / (magnitude**2)
			temp_force = temp_force + grav * ((b.unscaled_position-unscaled_position) / magnitude)

func resolve_velocity(mult:float):
	var new_acceleration = temp_force / (mass* 10**mass_mult)
	velocity = velocity + 0.5*(acceleration + new_acceleration)*mult
	temp_force = Vector3.ZERO
	acceleration = new_acceleration

func _ready():
	add_to_group("Gravity_Affected")
	unscaled_position = position * Au / 4696000
	velocity = initial_velocity
	var mesh: MeshInstance3D = $MeshInstance3D
	var collision: CollisionShape3D = $Area3D/CollisionShape3D
	mesh.mesh = mesh.mesh.duplicate()
	mesh.mesh.radius = radius
	mesh.mesh.height = radius*2
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = body_color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = material
	collision.shape.radius = radius
