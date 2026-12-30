extends Node3D

@onready var player: GravityPlayer = $"../Player"
const fake_distance = 900
const initial_radius = 300
var all_bodies: Array[GravityBody] = []
var all_gravity:Array = []
var fake_bodies: Array = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	all_bodies.clear()

	for body in get_tree().get_nodes_in_group("Gravity_Affected"):
		all_gravity.append(body)
		if body is GravityBody:
			all_bodies.append(body)
	
	for b in all_bodies:
		var mesh: MeshInstance3D = MeshInstance3D.new()
		var sphere := SphereMesh.new()
		mesh.mesh = sphere
		mesh.name = b.name + "fake"
		mesh.mesh = mesh.mesh.duplicate()
		mesh.mesh.radius = initial_radius
		mesh.mesh.height = initial_radius*2
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.albedo_color = b.body_color
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mesh.material_override = material
		add_child(mesh)
		fake_bodies.append(mesh)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	for i in all_bodies.size():
		var player_to_sun: Vector3 = (all_bodies[i].position-player.position).normalized()
		fake_bodies[i].position = player.position + player_to_sun * fake_distance
