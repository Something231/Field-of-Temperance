extends Node

const G: float = 6.67428e-11
var all_bodies: Array[GravityBody] = []
var all_players: Array[GravityPlayer] = []
var all_gravity:Array = []
@export var arb: float = 1
var run_speed: float 
var unit: float
var inv_unit: float
@onready var player: GravityPlayer = $"../Player"
@onready var gaia: GravityBody = $"../Bodies/Gaia"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	all_bodies.clear()

	for body in get_tree().get_nodes_in_group("Gravity_Affected"):
		all_gravity.append(body)
		if body is GravityBody:
			all_bodies.append(body)
			unit = body.unit
	print(all_bodies)
	inv_unit = 1.0/unit
	
	player.unscaled_position = Vector3(0, 500, 0) + gaia.unscaled_position
	
	for b in all_bodies:
		b.position = (b.unscaled_position-player.unscaled_position) * inv_unit
	player.global_position = Vector3.ZERO
	player.velocity = $"../Bodies/Gaia".velocity

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	print("BEFORE UPDATE: ", player.global_position)

	run_speed = delta * arb * 60
	for b in all_gravity:
		if b is GravityBody:
			b.resolve_position(run_speed)
		else: 
			b.resolve_position(run_speed)
	for b in all_bodies:
		b.position = (b.unscaled_position-player.unscaled_position) * inv_unit
		
		print("Player global: ", player.global_position)
		print("Player local: ", player.position)
		#print("Earth global: ", $"../Bodies/Earth".global_position)
	for b in all_gravity:
		b.resolve_force(all_bodies)
	for b in all_gravity:
		if b is GravityBody:
			b.resolve_velocity(run_speed)
		else:
			b.resolve_velocity(run_speed) 
	#print((all_bodies[0].unscaled_position - all_bodies[1].unscaled_position).length()/Au)
	player.resolve_ground_collision()

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.keycode == KEY_1:
			arb = arb / 2
		elif event.keycode == KEY_2:
			arb = arb * 2
