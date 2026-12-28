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
    # Keep the desktop cursor available until the player clicks inside the game.
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    _create_character_look()

func _create_character_look():
    var shirt = SpatialMaterial.new()
    shirt.albedo_color = Color(0.92, 0.92, 0.86)
    shirt.roughness = 0.95
    $Body.material_override = shirt

    var jeans = SpatialMaterial.new()
    jeans.albedo_color = Color(0.10, 0.22, 0.48)
    jeans.roughness = 1.0
    _add_box("Left_Jeans", Vector3(0.27, 0.72, 0.34), Vector3(-0.19, 0.38, 0), jeans)
    _add_box("Right_Jeans", Vector3(0.27, 0.72, 0.34), Vector3(0.19, 0.38, 0), jeans)

    var shoes = SpatialMaterial.new()
    shoes.albedo_color = Color(0.12, 0.13, 0.14)
    _add_box("Left_Sneaker", Vector3(0.30, 0.16, 0.48), Vector3(-0.19, 0.09, -0.05), shoes)
    _add_box("Right_Sneaker", Vector3(0.30, 0.16, 0.48), Vector3(0.19, 0.09, -0.05), shoes)

    var skin = SpatialMaterial.new()
    skin.albedo_color = Color(0.66, 0.43, 0.30)
    var head = MeshInstance.new()
    head.name = "Head"
    var head_mesh = SphereMesh.new()
    head_mesh.radius = 0.23
    head_mesh.height = 0.46
    head.mesh = head_mesh
    head.translation = Vector3(0, 1.91, 0)
    head.material_override = skin
    add_child(head)

    var hair = SpatialMaterial.new()
    hair.albedo_color = Color(0.035, 0.028, 0.025)
    var hair_mesh = SphereMesh.new()
    hair_mesh.radius = 0.235
    hair_mesh.height = 0.25
    var hair_node = MeshInstance.new()
    hair_node.name = "Short_Black_Hair"
    hair_node.mesh = hair_mesh
    hair_node.translation = Vector3(0, 2.04, 0.015)
    hair_node.material_override = hair
    add_child(hair_node)

func _add_box(node_name, size, pos, material):
    var visual = MeshInstance.new()
    visual.name = node_name
    var mesh = CubeMesh.new()
    mesh.size = size
    visual.mesh = mesh
    visual.translation = pos
    visual.material_override = material
    add_child(visual)

func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
        camera_pitch = clamp(camera_pitch - event.relative.y * MOUSE_SENSITIVITY, -1.0, 0.45)
        camera_pivot.rotation.x = camera_pitch
    elif event is InputEventKey and event.pressed and event.scancode == KEY_ESCAPE:
        Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    elif event is InputEventMouseButton and event.pressed and Input.get_mouse_mode() == Input.MOUSE_MODE_VISIBLE:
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
    var direction = global_transform.basis.xform(input_dir).normalized()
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
