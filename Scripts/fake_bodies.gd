extends Node3D

@onready var fake_sun: Node3D = $Sun
@onready var fake_sun_mesh: MeshInstance3D = $Sun/MeshInstance3D
@onready var sun: GravityBody = $"../Bodies/Sun"
@onready var player: GravityBody = $"../Bodies/Earth"
const fake_distance = 900
const fake_radius = 300
const color: Color = Color.DARK_ORANGE

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var mesh: MeshInstance3D = $Sun/MeshInstance3D
	mesh.mesh = mesh.mesh.duplicate()
	mesh.mesh.radius = fake_radius
	mesh.mesh.height = fake_radius*2
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_color = color
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material_override = material

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player_to_sun: Vector3 = (sun.position-player.position).normalized()
	#print(player_to_sun)
	#print(player.position)
	position = player.position + player_to_sun * fake_distance
	#print(position)
