extends Spatial

const PLAYER_SCENE = preload("res://scenes/player.tscn")
var traffic_cars = []
var pedestrians = []
var signal_sets = []
var signal_clock = 0.0
var player_node = null
var mission_marker = null
var mission_label = null
var mission_distance_label = null
var minimap = null
var mission_index = 0
var missions_completed = 0
var mission_targets = [
    {"name": "CITY CENTRE", "brief": "Reach the City Centre", "position": Vector3(0, 0, -38)},
    {"name": "CENTRAL PARK", "brief": "Visit VALORIA Central Park", "position": Vector3(0, 0, 62)},
    {"name": "GRAND MALL", "brief": "Head to the VALORIA Grand Mall", "position": Vector3(70, 0, 0)},
    {"name": "FOOTBALL GROUND", "brief": "Visit the Westside football ground", "position": Vector3(-29, 0, -2)},
    {"name": "HIGH HILLS", "brief": "Explore the High Hills district", "position": Vector3(-49, 0, -58)},
    {"name": "DOWNTOWN", "brief": "Reach the Downtown district", "position": Vector3(49, 0, -58)},
    {"name": "INDUSTRIAL PORT", "brief": "Explore the Industrial Port district", "position": Vector3(-49, 0, 58)},
    {"name": "SUNSET BEACH", "brief": "Visit the Sunset Beach district", "position": Vector3(49, 0, 58)}
]

func _ready():
    # Keep rendering predictable on older integrated and entry-level GPUs.
    Engine.target_fps = 30
    _create_environment()
    _create_ground()
    _create_roads()
    _create_buildings()
    _create_props()
    _create_city_expansion()
    _create_city_details()
    _create_traffic()
    _create_drivable_car()
    _create_pedestrians()
    _create_traffic_lights()
    player_node = PLAYER_SCENE.instance()
    player_node.translation = Vector3(0, 0.15, 8)
    add_child(player_node)
    _load_mission_progress()
    _create_mission_marker()
    _create_hud()
    _update_mission_hud()
    print("MANSOURI_CITY_RUNTIME_OK | traffic=%d | pedestrians=%d" % [traffic_cars.size(), pedestrians.size()])

func _process(delta):
    signal_clock += delta
    _update_mission_system(delta)
    for car_data in traffic_cars:
        var car = car_data["node"]
        if car_data["axis"] == "z":
            car.translation.z += car_data["speed"] * delta
            if car.translation.z > 48:
                car.translation.z = -48
            elif car.translation.z < -48:
                car.translation.z = 48
        else:
            car.translation.x += car_data["speed"] * delta
            if car.translation.x > 48:
                car.translation.x = -48
            elif car.translation.x < -48:
                car.translation.x = 48

    for ped_data in pedestrians:
        var ped = ped_data["node"]
        ped.translation.z += ped_data["direction"] * ped_data["speed"] * delta
        if ped.translation.z > ped_data["max_z"]:
            ped_data["direction"] = -1.0
        elif ped.translation.z < ped_data["min_z"]:
            ped_data["direction"] = 1.0
        ped.rotation.y = 0.0 if ped_data["direction"] > 0 else PI

    if signal_clock >= 8.0:
        signal_clock = 0.0
        for signal_data in signal_sets:
            signal_data["green"].visible = not signal_data["green"].visible
            signal_data["red"].visible = not signal_data["red"].visible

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

func _mesh_box(parent, name, size, pos, color):
    var visual = MeshInstance.new()
    visual.name = name
    var mesh = CubeMesh.new()
    mesh.size = size
    visual.mesh = mesh
    visual.material_override = _material(color, 0.55)
    visual.translation = pos
    parent.add_child(visual)
    return visual

func _create_environment():
    var env = Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.48, 0.62, 0.72)
    env.ambient_light_color = Color(0.70, 0.73, 0.76)
    env.ambient_light_energy = 0.8
    env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
    env.fog_enabled = false
    var world_env = WorldEnvironment.new()
    world_env.environment = env
    add_child(world_env)

    var sun = DirectionalLight.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.15
    sun.shadow_enabled = false
    add_child(sun)

func _create_ground():
    _box(self, "WESTSIDE_Ground", Vector3(220, 1, 220), Vector3(0, -0.6, 0), Color(0.20, 0.28, 0.23))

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
        _mesh_box(self, "House_Door_%02d" % i, Vector3(1.35, 2.0, 0.12), positions[i] + Vector3(0, 1.0, -4.58), Color(0.10, 0.12, 0.14))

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
        _box(self, "Street_Light", Vector3(0.18, 7, 0.18), Vector3(x, 3.5, -12), Color(0.18, 0.19, 0.2))
        _box(self, "Street_Light_Arm", Vector3(1.5, 0.15, 0.15), Vector3(x + 0.65, 6.7, -12), Color(0.18, 0.19, 0.2))

func _create_city_expansion():
    var district_names = ["HIGH HILLS", "DOWNTOWN", "INDUSTRIAL PORT", "SUNSET BEACH"]
    var district_colors = [Color(0.50, 0.49, 0.42), Color(0.34, 0.43, 0.50), Color(0.42, 0.40, 0.37), Color(0.68, 0.48, 0.35)]
    var district_positions = [Vector3(-58, 0, -58), Vector3(58, 0, -58), Vector3(-58, 0, 58), Vector3(58, 0, 58)]
    for d in range(district_names.size()):
        var origin = district_positions[d]
        _box(self, district_names[d].replace(" ", "_") + "_Plaza", Vector3(30, 0.18, 30), Vector3(origin.x, 0.0, origin.z), Color(0.25, 0.29, 0.28))
        for i in range(9):
            var grid_x = float(i % 3) - 1.0
            var grid_z = float(int(i / 3)) - 1.0
            var h = 8.0 + float((i + d) % 4) * 4.0
            if d == 0:
                h = 7.0 + float(i % 3) * 2.0
            elif d == 1:
                h = 18.0 + float(i % 4) * 4.0
            elif d == 2:
                h = 9.0 + float(i % 3) * 3.0
            else:
                h = 6.0 + float(i % 3) * 1.5
            var offset = Vector3(grid_x * 18.0, h * 0.5, grid_z * 18.0)
            var size = Vector3(7.0 + float(i % 2), h, 7.0 + float((i + 1) % 2))
            _box(self, district_names[d].replace(" ", "_") + "_Building_" + str(i), size, origin + offset, district_colors[d])
            _add_windows(origin + offset - Vector3(0, h * 0.5, 0), size.x, h)
            _mesh_box(self, district_names[d].replace(" ", "_") + "_Entrance_" + str(i), Vector3(1.5, 2.2, 0.14), origin + offset + Vector3(0, -h * 0.5 + 1.1, -size.z * 0.5 - 0.08), Color(0.09, 0.12, 0.15))


func _create_city_details():
    # A low-poly civic park with a fountain, paths and benches.
    _box(self, "VALORIA_Central_Park", Vector3(28, 0.16, 22), Vector3(0, 0.02, 62), Color(0.16, 0.34, 0.20))
    _box(self, "Park_Path_Long", Vector3(3.0, 0.05, 21), Vector3(0, 0.13, 62), Color(0.58, 0.53, 0.42))
    _box(self, "Park_Path_Cross", Vector3(27, 0.05, 3.0), Vector3(0, 0.14, 62), Color(0.58, 0.53, 0.42))
    var fountain = MeshInstance.new()
    var fountain_mesh = CylinderMesh.new()
    fountain_mesh.top_radius = 2.2
    fountain_mesh.bottom_radius = 2.5
    fountain_mesh.height = 0.8
    fountain.mesh = fountain_mesh
    fountain.translation = Vector3(0, 0.55, 62)
    fountain.material_override = _material(Color(0.40, 0.55, 0.61), 0.3)
    add_child(fountain)
    var water = MeshInstance.new()
    var water_mesh = CylinderMesh.new()
    water_mesh.top_radius = 1.8
    water_mesh.bottom_radius = 1.8
    water_mesh.height = 0.08
    water.mesh = water_mesh
    water.translation = Vector3(0, 0.98, 62)
    water.material_override = _material(Color(0.12, 0.42, 0.62), 0.2)
    add_child(water)

    for i in range(8):
        var angle = float(i) * PI / 4.0
        var tree_pos = Vector3(cos(angle) * 12.0, 0, 62.0 + sin(angle) * 9.0)
        _create_tree("Park_Tree_%02d" % i, tree_pos)
    for i in range(4):
        var bench_x = -9.0 + float(i % 2) * 18.0
        var bench_z = 54.0 + float(int(i / 2)) * 16.0
        _box(self, "Park_Bench_Seat_%02d" % i, Vector3(2.4, 0.18, 0.65), Vector3(bench_x, 0.75, bench_z), Color(0.34, 0.20, 0.11))
        _box(self, "Park_Bench_Back_%02d" % i, Vector3(2.4, 0.85, 0.16), Vector3(bench_x, 1.15, bench_z + 0.28), Color(0.34, 0.20, 0.11))

    # Perimeter boulevard visually connects the outer neighborhoods.
    _box(self, "North_Boulevard", Vector3(210, 0.12, 9), Vector3(0, -0.02, -96), Color(0.10, 0.11, 0.12))
    _box(self, "South_Boulevard", Vector3(210, 0.12, 9), Vector3(0, -0.02, 96), Color(0.10, 0.11, 0.12))
    _box(self, "West_Boulevard", Vector3(9, 0.12, 210), Vector3(-96, -0.02, 0), Color(0.10, 0.11, 0.12))
    _box(self, "East_Boulevard", Vector3(9, 0.12, 210), Vector3(96, -0.02, 0), Color(0.10, 0.11, 0.12))

    # A compact commercial strip and transit stops add recognizable city landmarks.
    _box(self, "VALORIA_Mall", Vector3(24, 11, 16), Vector3(84, 5.5, 0), Color(0.34, 0.39, 0.43))
    _box(self, "Mall_Glass_Front", Vector3(20, 6, 0.18), Vector3(84, 5.2, -8.1), Color(0.10, 0.30, 0.38))
    _box(self, "Mall_Roof_Sign", Vector3(14, 1.1, 0.4), Vector3(84, 10.8, -8.4), Color(0.72, 0.18, 0.10))
    for stop_x in [-14.0, 14.0]:
        _box(self, "Bus_Stop_Roof", Vector3(4.0, 0.18, 2.0), Vector3(stop_x, 2.8, 14.0), Color(0.18, 0.28, 0.34))
        _box(self, "Bus_Stop_Post", Vector3(0.16, 2.8, 0.16), Vector3(stop_x - 1.7, 1.4, 14.0), Color(0.15, 0.17, 0.18))
        _box(self, "Bus_Stop_Post", Vector3(0.16, 2.8, 0.16), Vector3(stop_x + 1.7, 1.4, 14.0), Color(0.15, 0.17, 0.18))

func _create_tree(tree_name, pos):
    var trunk = MeshInstance.new()
    trunk.name = tree_name + "_Trunk"
    var trunk_mesh = CylinderMesh.new()
    trunk_mesh.top_radius = 0.22
    trunk_mesh.bottom_radius = 0.30
    trunk_mesh.height = 2.2
    trunk.mesh = trunk_mesh
    trunk.translation = pos + Vector3(0, 1.1, 0)
    trunk.material_override = _material(Color(0.28, 0.17, 0.10))
    add_child(trunk)
    var crown = MeshInstance.new()
    crown.name = tree_name + "_Crown"
    var crown_mesh = SphereMesh.new()
    crown_mesh.radius = 1.45
    crown.mesh = crown_mesh
    crown.translation = pos + Vector3(0, 2.8, 0)
    crown.material_override = _material(Color(0.10, 0.29, 0.15))
    add_child(crown)

func _create_car(index, position, axis, speed, color):
    var car = Spatial.new()
    car.name = "Traffic_Car_%02d" % index
    car.translation = position
    add_child(car)
    _mesh_box(car, "Body", Vector3(2.0, 0.75, 4.0), Vector3(0, 0.75, 0), color)
    _mesh_box(car, "Cabin", Vector3(1.55, 0.65, 1.8), Vector3(0, 1.35, -0.15), Color(0.12, 0.18, 0.22))
    _mesh_box(car, "Front_Bumper", Vector3(1.9, 0.2, 0.18), Vector3(0, 0.45, -2.05), Color(0.08, 0.08, 0.08))
    _mesh_box(car, "Rear_Bumper", Vector3(1.9, 0.2, 0.18), Vector3(0, 0.45, 2.05), Color(0.08, 0.08, 0.08))
    for side in [-1, 1]:
        for end in [-1, 1]:
            _mesh_box(car, "Wheel", Vector3(0.28, 0.62, 0.62), Vector3(float(side) * 1.05, 0.42, float(end) * 1.25), Color(0.035, 0.035, 0.04))
    if axis == "x":
        car.rotation.y = PI * 0.5
    traffic_cars.append({"node": car, "axis": axis, "speed": speed})

func _create_drivable_car():
    var car = KinematicBody.new()
    car.name = "Player_Drivable_Car"
    car.set_script(load("res://scripts/vehicle.gd"))
    car.translation = Vector3(4.0, 0.0, 8.0)
    var collision = CollisionShape.new()
    var shape = BoxShape.new()
    shape.extents = Vector3(1.05, 0.65, 2.1)
    collision.shape = shape
    collision.translation = Vector3(0, 0.72, 0)
    car.add_child(collision)
    _mesh_box(car, "Car_Body", Vector3(2.0, 0.75, 4.0), Vector3(0, 0.75, 0), Color(0.72, 0.10, 0.08))
    _mesh_box(car, "Car_Cabin", Vector3(1.55, 0.72, 1.85), Vector3(0, 1.38, -0.12), Color(0.10, 0.19, 0.25))
    _mesh_box(car, "Front_Bumper", Vector3(1.9, 0.18, 0.16), Vector3(0, 0.43, -2.05), Color(0.08, 0.08, 0.08))
    _mesh_box(car, "Rear_Bumper", Vector3(1.9, 0.18, 0.16), Vector3(0, 0.43, 2.05), Color(0.08, 0.08, 0.08))
    for side in [-1, 1]:
        for end in [-1, 1]:
            _mesh_box(car, "Wheel", Vector3(0.28, 0.62, 0.62), Vector3(float(side) * 1.05, 0.42, float(end) * 1.25), Color(0.025, 0.025, 0.03))
    add_child(car)

func _create_traffic():
    var car_colors = [Color(0.72, 0.12, 0.10), Color(0.12, 0.28, 0.62), Color(0.75, 0.72, 0.62), Color(0.12, 0.13, 0.14), Color(0.62, 0.48, 0.12)]
    for i in range(6):
        var lane_x = -4.2 if i % 2 == 0 else 4.2
        var z = -42.0 + float(i) * 15.0
        var speed = 5.0 + float(i % 3) * 1.4
        if i % 2 == 1:
            speed = -speed
        _create_car(i, Vector3(lane_x, 0, z), "z", speed, car_colors[i % car_colors.size()])
    for i in range(4):
        var x = -42.0 + float(i) * 27.0
        _create_car(i + 6, Vector3(x, 0, -31.0), "x", 5.5 + float(i % 2) * 1.5, car_colors[(i + 2) % car_colors.size()])

func _create_pedestrians():
    var skin_colors = [Color(0.68, 0.46, 0.34), Color(0.48, 0.31, 0.23), Color(0.82, 0.65, 0.48)]
    var shirt_colors = [Color(0.12, 0.32, 0.62), Color(0.65, 0.16, 0.12), Color(0.18, 0.45, 0.28), Color(0.7, 0.62, 0.38)]
    for i in range(32):
        var side = -1.0 if i < 16 else 1.0
        var ped = Spatial.new()
        ped.name = "City_Pedestrian_%02d" % i
        ped.translation = Vector3(side * 9.7, 0.18, -45.0 + float(i % 16) * 6.0)
        add_child(ped)
        var torso = MeshInstance.new()
        var torso_mesh = CapsuleMesh.new()
        torso_mesh.radius = 0.24
        torso_mesh.mid_height = 0.7
        torso.mesh = torso_mesh
        torso.translation = Vector3(0, 0.72, 0)
        torso.material_override = _material(shirt_colors[i % shirt_colors.size()])
        ped.add_child(torso)
        var head = MeshInstance.new()
        var head_mesh = SphereMesh.new()
        head_mesh.radius = 0.18
        head.mesh = head_mesh
        head.translation = Vector3(0, 1.28, 0)
        head.material_override = _material(skin_colors[i % skin_colors.size()])
        ped.add_child(head)
        pedestrians.append({"node": ped, "speed": 1.0 + float(i % 4) * 0.18, "direction": 1.0 if i % 2 == 0 else -1.0, "min_z": -48.0, "max_z": 48.0})

func _create_traffic_lights():
    for x in [-10.0, 10.0]:
        var pole = _box(self, "Traffic_Light_Pole", Vector3(0.18, 5.0, 0.18), Vector3(x, 2.5, -20.0), Color(0.12, 0.13, 0.14))
        _box(self, "Traffic_Light_Housing", Vector3(0.65, 1.8, 0.5), Vector3(x, 4.7, -20.0), Color(0.06, 0.06, 0.065))
        var red = MeshInstance.new()
        var red_mesh = SphereMesh.new()
        red_mesh.radius = 0.2
        red.mesh = red_mesh
        red.translation = Vector3(x, 5.2, -19.72)
        red.material_override = _material(Color(0.95, 0.08, 0.04), 0.3)
        add_child(red)
        var green = MeshInstance.new()
        var green_mesh = SphereMesh.new()
        green_mesh.radius = 0.2
        green.mesh = green_mesh
        green.translation = Vector3(x, 4.2, -19.72)
        green.material_override = _material(Color(0.08, 0.85, 0.24), 0.3)
        green.visible = false
        add_child(green)
        signal_sets.append({"red": red, "green": green})


func _load_mission_progress():
    var save_data = ConfigFile.new()
    if save_data.load("user://valoria_save.cfg") == OK:
        mission_index = int(save_data.get_value("progress", "mission_index", 0)) % mission_targets.size()
        missions_completed = int(save_data.get_value("progress", "missions_completed", 0))

func _save_mission_progress():
    var save_data = ConfigFile.new()
    save_data.set_value("progress", "mission_index", mission_index)
    save_data.set_value("progress", "missions_completed", missions_completed)
    save_data.save("user://valoria_save.cfg")

func _current_mission_position():
    return mission_targets[mission_index]["position"]

func _create_mission_marker():
    mission_marker = Spatial.new()
    mission_marker.name = "Current_Mission_Marker"
    var beam = MeshInstance.new()
    var beam_mesh = CylinderMesh.new()
    beam_mesh.top_radius = 0.18
    beam_mesh.bottom_radius = 0.18
    beam_mesh.height = 3.8
    beam.mesh = beam_mesh
    beam.translation = Vector3(0, 2.2, 0)
    beam.material_override = _material(Color(0.10, 0.95, 0.38, 0.75), 0.25)
    mission_marker.add_child(beam)
    var beacon = MeshInstance.new()
    var beacon_mesh = SphereMesh.new()
    beacon_mesh.radius = 0.72
    beacon.mesh = beacon_mesh
    beacon.translation = Vector3(0, 4.35, 0)
    beacon.material_override = _material(Color(0.22, 1.0, 0.42), 0.2)
    mission_marker.add_child(beacon)
    add_child(mission_marker)
    mission_marker.translation = _current_mission_position()

func _update_mission_system(delta):
    if player_node == null or mission_marker == null:
        return
    mission_marker.translation = _current_mission_position()
    mission_marker.rotation.y += delta * 0.8
    var player_position = player_node.global_transform.origin
    var target_position = _current_mission_position()
    if player_position.distance_to(target_position) < 5.0:
        missions_completed += 1
        mission_index = (mission_index + 1) % mission_targets.size()
        _save_mission_progress()
        mission_marker.translation = _current_mission_position()
        _update_mission_hud()
    if mission_distance_label != null:
        var distance_left = player_position.distance_to(_current_mission_position())
        mission_distance_label.text = "OBJECTIVE DISTANCE: %d m" % int(distance_left)
    if minimap != null:
        minimap.set_map_state(player_position, _current_mission_position())

func _update_mission_hud():
    if mission_label == null:
        return
    var mission = mission_targets[mission_index]
    mission_label.text = "MISSION %d/%d  |  %s  |  Completed: %d" % [mission_index + 1, mission_targets.size(), mission["brief"], missions_completed]

func _create_hud():
    var layer = CanvasLayer.new()
    var label = Label.new()
    label.text = "MANSOURI CITY  |  WESTSIDE  |  VALORIA"
    label.rect_position = Vector2(22, 18)
    label.add_color_override("font_color", Color(0.88, 0.94, 0.92))
    label.add_color_override("font_color_shadow", Color(0, 0, 0))
    layer.add_child(label)

    var controls = Label.new()
    controls.text = "WASD: Move / Drive   SHIFT: Run   SPACE: Jump / Brake   E: Enter / Exit Car   MOUSE: Camera   ESC: Release"
    controls.rect_position = Vector2(22, 48)
    controls.add_color_override("font_color", Color(0.82, 0.86, 0.84))
    layer.add_child(controls)

    mission_label = Label.new()
    mission_label.text = "MISSION"
    mission_label.rect_position = Vector2(22, 78)
    mission_label.add_color_override("font_color", Color(0.22, 1.0, 0.48))
    layer.add_child(mission_label)

    mission_distance_label = Label.new()
    mission_distance_label.text = "OBJECTIVE DISTANCE"
    mission_distance_label.rect_position = Vector2(22, 102)
    mission_distance_label.add_color_override("font_color", Color(0.88, 0.91, 0.88))
    layer.add_child(mission_distance_label)

    var map_title = Label.new()
    map_title.text = "VALORIA MAP"
    map_title.rect_position = Vector2(756, 12)
    map_title.add_color_override("font_color", Color(0.22, 1.0, 0.48))
    layer.add_child(map_title)

    minimap = Control.new()
    minimap.set_script(load("res://scripts/minimap.gd"))
    minimap.rect_position = Vector2(750, 38)
    minimap.rect_size = Vector2(188, 188)
    layer.add_child(minimap)
    add_child(layer)
