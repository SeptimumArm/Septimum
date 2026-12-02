extends Node3D
## Orbit rig: Q / E turn the view 90 degrees, T toggles top-down, mouse wheel zooms.

var yaw_index := 0
var top_down := false
var distance := 18.0
var camera: Camera3D

func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = 45
	add_child(camera)
	camera.current = true
	_apply(false)

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_Q: rotate_view(-1)
			KEY_E: rotate_view(1)
			KEY_T: toggle_top()
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = max(8.0, distance - 1.0); _apply(false)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = min(32.0, distance + 1.0); _apply(false)

func rotate_view(dir: int) -> void:
	yaw_index = (yaw_index + dir + 4) % 4
	_apply(true)

func toggle_top() -> void:
	top_down = not top_down
	_apply(true)

## The yaw the rig is turning to (radians). Units pick their sprite from it.
func yaw() -> float:
	return deg_to_rad(45.0 + 90.0 * yaw_index)

func _apply(animate: bool) -> void:
	var y := yaw()
	var pitch := deg_to_rad(-88.0 if top_down else -50.0)
	var target_rot := Vector3(pitch, y, 0)
	if animate and is_inside_tree():
		var tw := create_tween()
		# take the short way round
		var cur := rotation
		var dy := wrapf(target_rot.y - cur.y, -PI, PI)
		tw.tween_property(self, "rotation", Vector3(pitch, cur.y + dy, 0), 0.25)
	else:
		rotation = target_rot
	camera.position = Vector3(0, 0, distance)
