extends Control

var player_world = Vector3.ZERO
var target_world = Vector3.ZERO

func set_map_state(player_position, target_position):
    player_world = player_position
    target_world = target_position
    update()

func _world_to_map(point):
    var offset = Vector2(point.x - player_world.x, point.z - player_world.z) * 0.72
    return Vector2(rect_size.x * 0.5, rect_size.y * 0.5) + Vector2(clamp(offset.x, -68.0, 68.0), clamp(offset.y, -68.0, 68.0))

func _draw():
    var bounds = Rect2(Vector2.ZERO, rect_size)
    draw_rect(bounds, Color(0.025, 0.04, 0.05, 0.88), true)
    draw_rect(bounds, Color(0.25, 0.85, 0.55, 0.95), false, 2.0)
    var center = rect_size * 0.5
    draw_rect(Rect2(Vector2(center.x - 7, 8), Vector2(14, rect_size.y - 16)), Color(0.22, 0.25, 0.27), true)
    draw_rect(Rect2(Vector2(8, center.y - 7), Vector2(rect_size.x - 16, 14)), Color(0.22, 0.25, 0.27), true)
    draw_rect(Rect2(Vector2(8, center.y - 36), Vector2(rect_size.x - 16, 9)), Color(0.17, 0.20, 0.22), true)
    var target_point = _world_to_map(target_world)
    draw_circle(target_point, 7.0, Color(0.20, 1.0, 0.42))
    draw_circle(center, 5.5, Color(0.22, 0.72, 1.0))
    draw_circle(center, 9.0, Color(0.22, 0.72, 1.0, 0.25))
