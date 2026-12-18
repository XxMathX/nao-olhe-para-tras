extends Area3D
@export var key_number := 1
var collected := false
func _ready() -> void:
    body_entered.connect(_on_body_entered)
func _process(delta: float) -> void:
    rotate_y(delta * 1.2)
func _on_body_entered(body: Node3D) -> void:
    if collected or not body.is_in_group("player"):
        return
    collected = true
    get_tree().call_group("game", "collect_key", key_number)
    queue_free()
