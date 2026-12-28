extends Spatial

const PLAYER_SCENE = preload("res://scenes/player.tscn")

func _ready():
    _create_environment()
    _create_ground()
    _create_roads()
    _create_buildings()
    _create_props()
    var player = PLAYER_SCENE.instance()
    player.translation = Vector3(0, 0.15, 8)
    add_child(player)
    _create_hud()

func _material(color, roughness = 0.9):
    var mat = SpatialMaterial.new()
    mat.albedo_color = color
    mat.roughness = roughness
    return mat

func _box(parent, name, size, pos, color):
    var body = StaticBody.new()
    body.name = name
    body.translation = pos
    var mesh_instance = MeshInstance.new()
    var mesh = CubeMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = _material(color)
    body.add_child(mesh_instance)
    var collision = CollisionShape.new()
    var shape = BoxShape.new()
    shape.extents = size * 0.5
    collision.shape = shape
    body.add_child(collision)
    parent.add_child(body)
    return body

func _create_environment():
    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.background_sky = ProceduralSky.new()
    env.ambient_light_color = Color(0.58, 0.62, 0.68)
    env.ambient_light_energy = 0.65
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.fog_enabled = true
    env.fog_color = Color(0.55, 0.63, 0.68)
    env.fog_depth_begin = 55.0
    env.fog_depth_end = 190.0
    var world_env = WorldEnvironment.new()
    world_env.environment = env
    add_child(world_env)

    var sun = DirectionalLight.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = true
    add_child(sun)

func _create_ground():
    _box(self, "WESTSIDE_Ground", Vector3(150, 1, 150), Vector3(0, -0.6, 0), Color(0.20, 0.28, 0.23))

func _create_roads():
    _box(self, "Main_Road", Vector3(16, 0.12, 100), Vector3(0, -0.02, 0), Color(0.105, 0.115, 0.12))
    _box(self, "Side_Road", Vector3(100, 0.12, 12), Vector3(0, -0.015, -28), Color(0.105, 0.115, 0.12))
    var line_mat = _material(Color(0.88, 0.78, 0.42))
    for z in range(-44, 49, 8):
        var line = MeshInstance.new()
        var mesh = CubeMesh.new()
        mesh.size = Vector3(0.18, 0.025, 3.2)
        line.mesh = mesh
        line.material_override = line_mat
        line.translation = Vector3(0, 0.055, z)
        add_child(line)
    _box(self, "Westside_Sidewalk_Left", Vector3(3.2, 0.22, 100), Vector3(-9.7, 0.04, 0), Color(0.42, 0.43, 0.40))
    _box(self, "Westside_Sidewalk_Right", Vector3(3.2, 0.22, 100), Vector3(9.7, 0.04, 0), Color(0.42, 0.43, 0.40))

func _create_buildings():
    var colors = [
        Color(0.55, 0.38, 0.29),
        Color(0.64, 0.58, 0.46),
        Color(0.37, 0.43, 0.45),
        Color(0.67, 0.48, 0.34)
    ]
    var positions = [
        Vector3(-18, 0, -34), Vector3(-20, 0, -12), Vector3(-19, 0, 18),
        Vector3(19, 0, -40), Vector3(20, 0, -17), Vector3(19, 0, 12),
        Vector3(-34, 0, -42), Vector3(34, 0, -36), Vector3(-34, 0, 5),
        Vector3(34, 0, 8), Vector3(-30, 0, 38), Vector3(30, 0, 39)
    ]
    for i in range(positions.size()):
        var h = 5.5 + float((i * 7) % 5)
        var w = 8.0 + float(i % 3) * 1.5
        _box(self, "WESTSIDE_House_%02d" % i, Vector3(w, h, 9.0), positions[i] + Vector3(0, h * 0.5, 0), colors[i % colors.size()])
        _add_windows(positions[i], w, h)

func _add_windows(origin, width, height):
    var window_mat = _material(Color(0.12, 0.23, 0.28), 0.35)
    for level in range(1, int(height / 2.2)):
        for side in [-1, 1]:
            var win = MeshInstance.new()
            var mesh = CubeMesh.new()
            mesh.size = Vector3(1.15, 0.85, 0.08)
            win.mesh = mesh
            win.material_override = window_mat
            win.translation = origin + Vector3(float(side) * width * 0.22, float(level) * 2.1, -4.56)
            add_child(win)

func _create_props():
    _box(self, "Garage", Vector3(9, 4.2, 7), Vector3(-24, 2.1, 25), Color(0.28, 0.31, 0.32))
    _box(self, "Garage_Door", Vector3(4.5, 2.8, 0.12), Vector3(-24, 1.5, 21.42), Color(0.12, 0.14, 0.15))
    _box(self, "Corner_Shop", Vector3(8, 4.5, 7), Vector3(25, 2.25, 25), Color(0.48, 0.34, 0.25))
    _box(self, "Football_Field", Vector3(22, 0.15, 14), Vector3(-43, 0.02, -2), Color(0.12, 0.34, 0.18))
    _box(self, "Field_Line", Vector3(0.12, 0.03, 12), Vector3(-43, 0.12, -2), Color(0.85, 0.85, 0.78))

    for x in [-12, 12]:
        var pole = _box(self, "Street_Light", Vector3(0.18, 7, 0.18), Vector3(x, 3.5, -12), Color(0.18, 0.19, 0.2))
        _box(self, "Street_Light_Arm", Vector3(1.5, 0.15, 0.15), Vector3(x + 0.65, 6.7, -12), Color(0.18, 0.19, 0.2))

func _create_hud():
    var layer = CanvasLayer.new()
    var label = Label.new()
    label.text = "MANSOURI CITY  |  WESTSIDE  |  VALORIA"
    label.rect_position = Vector2(22, 18)
    label.add_color_override("font_color", Color(0.88, 0.94, 0.92))
    label.add_color_override("font_color_shadow", Color(0, 0, 0))
    layer.add_child(label)

    var controls = Label.new()
    controls.text = "WASD: Move   SHIFT: Run   SPACE: Jump   MOUSE: Camera   ESC: Release Mouse"
    controls.rect_position = Vector2(22, 48)
    controls.add_color_override("font_color", Color(0.82, 0.86, 0.84))
    layer.add_child(controls)
    add_child(layer)

    print("MANSOURI_CITY_RUNTIME_OK")
