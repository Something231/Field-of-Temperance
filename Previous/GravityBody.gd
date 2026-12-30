class_name GravityBody
extends Node3D
const G: float = 6.67428e-11
const Au: float = 149597870700
const invAu: float = 1.0/Au

@export_group("Physical Properties")
var mass: float
var radius: float
var orbital_radius: float = 0.0

#@export var radius: float = 1.0
@export var r_radius: float = 1.0
@export var orbit_period: float = 15.0
@export var surface_grav: float = 1.0
@export var is_sun: bool = false

@export var initial_velocity: Vector3 = Vector3.ZERO
@export var circular_start: bool = false
var star_system: int = 1

@export var direction: int = 1
@export var velocity: Vector3 = Vector3.ZERO
@export var acceleration: Vector3 = Vector3.ZERO
var temp_force: Vector3 = Vector3.ZERO
var unscaled_position: Vector3 = Vector3.ZERO

@export_group("Visual Properties")
@export var body_color: Color = Color.ORANGE_RED

var earth_radius: float = sqrt(G * 6 * 10*23)
var unit: float = earth_radius / 2000
var sun_mass = ((23200 * unit)**3 * 4 * PI**2)/(G * (5 * 60)**2)

func resolve_position(mult:float):
	unscaled_position = unscaled_position + velocity * mult + 0.5 * acceleration * (mult**2)
	#print(global_position)

func resolve_force(bodies):
	for b in bodies:
		var magnitude:float = (b.unscaled_position-unscaled_position).length()
		if magnitude != 0:
			#@warning_ignore("shadowed_variable")
			var grav:float = (G * (b.mass * 10**b.mass_mult * mass)) / (magnitude**2)
			temp_force = temp_force + grav * ((b.unscaled_position-unscaled_position) / magnitude)

func resolve_velocity(mult:float):
	var new_acceleration = temp_force / (mass)
	velocity = velocity + 0.5*(acceleration + new_acceleration)*mult
	temp_force = Vector3.ZERO
	acceleration = new_acceleration

func _ready():
	if is_sun:
		mass = sun_mass
	else:
		mass = (surface_grav * (r_radius * earth_radius)**2) / G
	radius = r_radius * 200 * 10 #radius in units
	if not is_sun:
		orbital_radius = pow((G * sun_mass * orbit_period**2)/(4 * PI**2), 1.0/3.0)
		unscaled_position = Vector3(orbital_radius, 0, 0)
	else: 
		unscaled_position = Vector3.ZERO
	
	if circular_start:
		initial_velocity = Vector3(0, 0, direction * sqrt(G * sun_mass / position.length()))
	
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
