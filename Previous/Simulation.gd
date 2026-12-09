extends Node

const G: float = 6.67428e-11
const Au: float = 149597870700
const invAu: float = 1.0/Au
var all_bodies: Array[GravityBody] = []
var all_players: Array[GravityPlayer] = []
var all_gravity:Array = []
@export var arb: float = 1
var run_speed: float 
@onready var player: GravityPlayer = $"../Player"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	all_bodies.clear()
	var gravitational_parameter: float = 0
	var total_mass: float = 0
	for body in get_tree().get_nodes_in_group("Gravity_Affected"):
		all_gravity.append(body)
		if body is GravityBody:
			all_bodies.append(body)
			total_mass += body.mass * 10**body.mass_mult
	gravitational_parameter = total_mass * G
	print(all_bodies)
	for i in all_bodies.size():
		var b : GravityBody = all_bodies[i]
		if b.circular_start:
			if b.star_system == 1:
				b.initial_velocity = Vector3(0, 0, b.direction * sqrt(G * b.sunmass / b.unscaled_position.length()))
				b.velocity = b.initial_velocity
			elif b.star_system == 2:
				var next: GravityBody = all_bodies[(i+1) % all_bodies.size()]
				b.initial_velocity = Vector3(0, 0, b.direction * (next.mass * pow(10, next.mass_mult) / total_mass) * sqrt(gravitational_parameter * (2/(b.unscaled_position - next.unscaled_position).length() - 1/(b.semi_major_axis_au*Au))))
				b.velocity = b.initial_velocity
	for b in all_bodies:
		b.position = (b.unscaled_position-player.unscaled_position) * 4696000 * invAu
	player.global_position = Vector3.ZERO
	player.velocity = $"../Bodies/Earth".velocity
	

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
		b.position = (b.unscaled_position-player.unscaled_position) * 4696000 * invAu
		
		print("Player global: ", player.global_position)
		print("Player local: ", player.position)
		print("Earth global: ", $"../Bodies/Earth".global_position)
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
