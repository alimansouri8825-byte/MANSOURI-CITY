extends KinematicBody

const ACCELERATION = 13.0
const MAX_FORWARD_SPEED = 25.0
const MAX_REVERSE_SPEED = 10.0
const STEERING_RATE = 1.45
const DRAG = 5.0

var speed = 0.0
var throttle = 0.0
var steering = 0.0
var braking = false

func _ready():
    add_to_group("drivable_vehicle")

func set_controls(new_throttle, new_steering, new_braking):
    throttle = clamp(new_throttle, -1.0, 1.0)
    steering = clamp(new_steering, -1.0, 1.0)
    braking = new_braking

func _physics_process(delta):
    if abs(throttle) > 0.01:
        speed = move_toward(speed, throttle * (MAX_FORWARD_SPEED if throttle > 0.0 else MAX_REVERSE_SPEED), ACCELERATION * delta)
    else:
        speed = move_toward(speed, 0.0, DRAG * delta)
    if braking:
        speed = move_toward(speed, 0.0, 24.0 * delta)
    if abs(speed) > 0.35:
        rotation.y += steering * STEERING_RATE * delta * clamp(abs(speed) / 7.0, 0.2, 1.0) * sign(speed)
    var motion = -global_transform.basis.z * speed
    motion.y = -0.15
    move_and_slide(motion, Vector3.UP)
