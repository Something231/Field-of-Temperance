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

var unscaled_position: Vector3 = Vector3.ZERO
var unscaled_position_rel: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO
var acceleration: Vector3 = Vector3.ZERO
var temp_force: Vector3 = Vector3.ZERO
var new_acceleration: Vector3 = Vector3.ZERO

var up: Vector3 = Vector3(0, 20, 0)
var on_ground: bool = false
@onready var earth: Node3D = $".."
var nv := Vector3.ZERO

func resolve_position(mult:float):
	unscaled_position_rel = unscaled_position_rel + velocity * mult + 0.5 * acceleration * (mult**2)
	position = unscaled_position_rel * 4696000 * invAu
	unscaled_position = unscaled_position_rel + earth.unscaled_position
	print(position)
	print(velocity)
	print(acceleration)

func resolve_force(bodies):
	for b in bodies:
		var magnitude:float = (b.unscaled_position-unscaled_position).length()
		if magnitude != 0:
			var grav:float = (G * (b.mass * 10**b.mass_mult * mass * 10**mass_mult)) / (magnitude**2)
			temp_force = temp_force + grav * ((b.unscaled_position-unscaled_position) / magnitude)

func resolve_velocity(mult:float):
	if not on_ground:
		new_acceleration = temp_force / (mass* 10**mass_mult)
		velocity = velocity + 0.5*(acceleration + new_acceleration)*mult
	else:
		new_acceleration = Vector3.ZERO
		velocity = Vector3.ZERO
	temp_force = Vector3.ZERO
	acceleration = new_acceleration
	#print(acceleration)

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
		if event.keycode == KEY_SPACE:
			print('jump') 
			unscaled_position_rel = unscaled_position_rel + Vector3(0, 0.5, 0) * Au / 4696000
			velocity = Vector3(0, 500.2, 0 )
			print(velocity)
			print("jkk")
			
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#print(position)
	#print("start")
	add_to_group("Gravity_Affected")
	unscaled_position_rel = position * Au / 4696000

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_player_entered(area: Area3D) -> void:
	#print('E')
	on_ground = true

func _on_player_exited(area: Area3D) -> void:
	on_ground = false
