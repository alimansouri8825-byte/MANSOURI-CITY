extends KinematicBody

const WALK_SPEED = 6.0
const RUN_SPEED = 9.0
const JUMP_SPEED = 7.0
const GRAVITY = 22.0
const MOUSE_SENSITIVITY = 0.0025

var velocity = Vector3.ZERO
var camera_pitch = -0.22
onready var camera_pivot = $CameraPivot

func _ready():
    Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
        camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, -1.0, 0.45)
        camera_pivot.rotation.x = camera_pitch
    elif event is InputEventKey and event.pressed and event.scancode == KEY_ESCAPE:
        Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    elif event is InputEventMouseButton and event.pressed:
        Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _physics_process(delta):
    var input_dir = Vector3.ZERO
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        input_dir.z -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        input_dir.z += 1.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        input_dir.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        input_dir.x += 1.0

    input_dir = input_dir.normalized()
    var direction = (global_transform.basis.xform(input_dir)).normalized()
    var speed = RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED

    velocity.x = direction.x * speed
    velocity.z = direction.z * speed

    if is_on_floor():
        if Input.is_key_pressed(KEY_SPACE):
            velocity.y = JUMP_SPEED
        else:
            velocity.y = -0.1
    else:
        velocity.y -= GRAVITY * delta

    velocity = move_and_slide(velocity, Vector3.UP)

func set_graphics_material(material):
    $Body.material_override = material
