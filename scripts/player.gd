extends CharacterBody3D

@export var walk_speed := 3.2
@export var run_speed := 5.2
@export var mouse_sensitivity := 0.0008
@onready var camera: Camera3D = $Camera3D
@onready var flashlight: SpotLight3D = $Camera3D/Flashlight
var touch_move := Vector2.ZERO
var look_delta := Vector2.ZERO
var crouching := false
var flashlight_on := true

func _ready() -> void:
    # Touchscreen: never capture the mouse, because Android can synthesize
    # mouse motion from touch events and cause continuous camera rotation.
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    else:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event: InputEvent) -> void:
    if OS.has_feature("mobile"):
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        camera.rotate_x(-event.relative.y * mouse_sensitivity)
        camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))
    if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    if look_delta.length() > 0.0:
        rotate_y(-look_delta.x * mouse_sensitivity * 2.0)
        camera.rotate_x(-look_delta.y * mouse_sensitivity * 2.0)
        camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-80), deg_to_rad(80))
        look_delta = Vector2.ZERO
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    input_dir += touch_move
    input_dir = input_dir.limit_length()
    var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
    var speed := run_speed if Input.is_action_pressed("run") and not crouching else walk_speed
    if crouching:
        speed *= 0.55
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= 18.0 * delta
    else:
        velocity.y = -0.1
    move_and_slide()

func set_touch_move(v: Vector2) -> void:
    touch_move = v.limit_length()

func add_look_delta(v: Vector2) -> void:
    look_delta += v

func toggle_flashlight() -> void:
    flashlight_on = not flashlight_on
    flashlight.visible = flashlight_on

func toggle_crouch() -> void:
    crouching = not crouching
    camera.position.y = 1.0 if crouching else 1.6
