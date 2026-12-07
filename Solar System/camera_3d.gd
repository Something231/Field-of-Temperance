extends Camera3D

@export var move_speed: float = 20.0
@export var zoom_speed: float = 5.0
@export var rotation_sensitivity: float = 0.005

var rotating := false

func _input(event):

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_RIGHT:
			rotating = event.pressed

		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			position += -global_transform.basis.z * zoom_speed

		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			position += global_transform.basis.z * zoom_speed

	if event is InputEventMouseMotion and rotating:

		rotate_y(-event.relative.x * rotation_sensitivity)
		rotate_object_local(
			Vector3.RIGHT,
			-event.relative.y * rotation_sensitivity
		)


func _process(delta):

	var direction := Vector3.ZERO

	if Input.is_key_pressed(KEY_W):
		direction -= global_transform.basis.z

	if Input.is_key_pressed(KEY_S):
		direction += global_transform.basis.z

	if Input.is_key_pressed(KEY_A):
		direction -= global_transform.basis.x

	if Input.is_key_pressed(KEY_D):
		direction += global_transform.basis.x

	if Input.is_key_pressed(KEY_SPACE):
		direction += Vector3.UP

	if Input.is_key_pressed(KEY_CTRL):
		direction -= Vector3.UP

	if direction != Vector3.ZERO:
		global_position += direction.normalized() * move_speed * delta
