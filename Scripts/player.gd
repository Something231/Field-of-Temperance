extends Node3D
class_name GravityPlayer

@export var move_speed: float = 20.0
@export var zoom_speed: float = 5.0
@export var rotation_sensitivity: float = 0.005

var rotating := false

@onready var cam: Camera3D = $Camera3D

const mass: float = 2
const mass_mult: float = 0
const G: float = 6.67428e-11
const Au: float = 149597870700
const invAu: float = 1.0/Au
const walk_speed: float = 250 * 40

var unscaled_position: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO
var acceleration: Vector3 = Vector3.ZERO
var temp_force: Vector3 = Vector3.ZERO
var new_acceleration: Vector3 = Vector3.ZERO
var movement_velocity: Vector3 = Vector3.ZERO

var up: Vector3 = Vector3(0, 20, 0)
var on_ground: bool = false
@onready var earth: GravityBody = $"../Bodies/Earth"
var nv := Vector3.ZERO

func resolve_position(mult:float):
	unscaled_position = unscaled_position + velocity * mult + 0.5 * acceleration * (mult**2) + movement_velocity * mult
	#print(movement_velocity)
	movement_velocity = Vector3.ZERO
	print(global_position)
	#print(velocity)
	#print(acceleration)
	

func apply_normal_force(ground):
	var magnitude:float = (ground.unscaled_position-unscaled_position).length()
	if magnitude != 0:
		var grav:float = (G * (ground.mass * 10**ground.mass_mult * mass * 10**mass_mult)) / (magnitude**2)
		temp_force = temp_force - grav * ((ground.unscaled_position-unscaled_position) / magnitude)
	var normal: Vector3 = (unscaled_position - earth.unscaled_position).normalized()
	var inward_velocity: float = velocity.dot(normal)
	if inward_velocity < 0:
		velocity -= normal * inward_velocity

func resolve_force(bodies):
	for b in bodies:
		var magnitude:float = (b.unscaled_position-unscaled_position).length()
		if magnitude != 0: 
			var grav:float = (G * (b.mass * 10**b.mass_mult * mass * 10**mass_mult)) / (magnitude**2)
			temp_force = temp_force + grav * ((b.unscaled_position-unscaled_position) / magnitude)
	if on_ground:
		apply_normal_force(earth)

func resolve_velocity(mult:float):
	new_acceleration = temp_force / (mass* 10**mass_mult)
	velocity = velocity + 0.5*(acceleration + new_acceleration)*mult
	temp_force = Vector3.ZERO
	acceleration = new_acceleration
	#print(acceleration)

func resolve_ground_collision():
	var offset: Vector3 = unscaled_position - earth.unscaled_position
	var distance: float = offset.length()
	var normal: Vector3 = offset / distance
	var minimum_distance: float = (earth.radius + 1.0) * Au / 4696000
	if distance < minimum_distance:
		unscaled_position = earth.unscaled_position + normal * minimum_distance
		var inward_velocity: float = velocity.dot(normal)
		if inward_velocity < 0:
			velocity -= normal * inward_velocity


func _input(event):

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_RIGHT:
			rotating = event.pressed

	if event is InputEventMouseMotion and rotating:

		cam.rotate_y(-event.relative.x * rotation_sensitivity)
		cam.rotate_object_local(
			Vector3.RIGHT,
			-event.relative.y * rotation_sensitivity
		)
	
	if event is InputEventKey:
		if event.keycode == KEY_SPACE and on_ground:
			unscaled_position = unscaled_position + Vector3(0, 0.5, 0) * Au / 4696000
			velocity = velocity + Vector3(0, 750, 0 )

func get_cam_perpendicular_direction() -> Vector3:
		var ground_normal: Vector3 = (unscaled_position - earth.unscaled_position).normalized()
		var cam_direction: Vector3 = -cam.global_transform.basis.z
		var forward: Vector3 = (cam_direction - (cam_direction.dot(ground_normal)) * ground_normal).normalized()
		return forward

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#print(position)
	#print("start")
	add_to_group("Gravity_Affected")
	unscaled_position = position * Au / 4696000

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_W):
		movement_velocity = walk_speed * get_cam_perpendicular_direction()
	if Input.is_key_pressed(KEY_S):
		movement_velocity = -walk_speed * get_cam_perpendicular_direction()
	if Input.is_key_pressed(KEY_A):
		var ground_normal: Vector3 = (unscaled_position - earth.unscaled_position).normalized()
		movement_velocity = walk_speed * ground_normal.cross(get_cam_perpendicular_direction())
	if Input.is_key_pressed(KEY_D):
		var ground_normal: Vector3 = (unscaled_position - earth.unscaled_position).normalized()
		movement_velocity = -walk_speed * ground_normal.cross(get_cam_perpendicular_direction())


func _on_player_entered(_area: Area3D) -> void:
	on_ground = true

func _on_player_exited(_area: Area3D) -> void:
	on_ground = false
