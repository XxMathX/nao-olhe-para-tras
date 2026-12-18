extends CharacterBody3D
@export var speed := 2.25
@export var detection_range := 13.0
@onready var player: Node3D = get_tree().get_first_node_in_group("player")
var patrol_origin := Vector3.ZERO
var patrol_phase := 0.0
func _ready() -> void:
    patrol_origin = global_position
func _physics_process(delta: float) -> void:
    if player == null:
        return
    var distance := global_position.distance_to(player.global_position)
    var target := patrol_origin + Vector3(sin(patrol_phase) * 3.0, 0, cos(patrol_phase * 0.7) * 2.0)
    var current_speed := speed
    if distance < detection_range:
        target = player.global_position
        current_speed = speed * 1.35
    else:
        patrol_phase += delta * 0.35
    var direction := target - global_position
    direction.y = 0
    if direction.length() > 0.2:
        velocity.x = direction.normalized().x * current_speed
        velocity.z = direction.normalized().z * current_speed
        look_at(Vector3(target.x, global_position.y, target.z), Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0, current_speed)
        velocity.z = move_toward(velocity.z, 0, current_speed)
    if not is_on_floor(): velocity.y -= 18.0 * delta
    else: velocity.y = -0.1
    move_and_slide()
    if distance < 1.15:
        get_tree().call_group("game", "caught")
