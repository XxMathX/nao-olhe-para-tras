extends Node3D

var collected_keys := 0
var game_over := false
var player: CharacterBody3D
var monster: CharacterBody3D
var status: Label
var overlay: ColorRect
var message: Label
var key_nodes: Array[Area3D] = []
var touch_buttons: Dictionary = {}
var look_touch := -1
var last_touch := Vector2.ZERO

func _ready() -> void:
    add_to_group("game")
    setup_input()
    build_world()
    build_player()
    build_monster()
    build_hud()
    # Mouse capture is desktop-only. Mobile look is handled by touch drag.

func setup_input() -> void:
    var actions := {"move_forward": KEY_W, "move_back": KEY_S, "move_left": KEY_A, "move_right": KEY_D, "run": KEY_SHIFT}
    for action in actions:
        if not InputMap.has_action(action): InputMap.add_action(action)
        var ev := InputEventKey.new()
        ev.keycode = actions[action]
        InputMap.action_add_event(action, ev)
    for pair in [["move_forward", KEY_UP], ["move_back", KEY_DOWN], ["move_left", KEY_LEFT], ["move_right", KEY_RIGHT]]:
        var ev := InputEventKey.new(); ev.keycode = pair[1]; InputMap.action_add_event(pair[0], ev)

func mat(color: Color, roughness := 0.9) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func box(parent: Node3D, name: String, pos: Vector3, size: Vector3, material: Material, collision := true) -> MeshInstance3D:
    var body: StaticBody3D
    if collision:
        body = StaticBody3D.new()
        body.name = name
        body.position = pos
        parent.add_child(body)
        var shape := CollisionShape3D.new()
        var box_shape := BoxShape3D.new()
        box_shape.size = size
        shape.shape = box_shape
        body.add_child(shape)
        var mesh := MeshInstance3D.new()
        var bm := BoxMesh.new()
        bm.size = size
        mesh.mesh = bm
        mesh.material_override = material
        body.add_child(mesh)
        return mesh
    var mesh := MeshInstance3D.new()
    mesh.name = name
    var bm := BoxMesh.new()
    bm.size = size
    mesh.mesh = bm
    mesh.material_override = material
    mesh.position = pos
    parent.add_child(mesh)
    return mesh

func build_world() -> void:
    var world := Node3D.new()
    world.name = "World"
    add_child(world)
    var floor_mat := mat(Color(0.19, 0.21, 0.19))
    var wall_mat := mat(Color(0.39, 0.42, 0.37))
    var dark_mat := mat(Color(0.09, 0.12, 0.10))
    var desk_mat := mat(Color(0.24, 0.16, 0.10))
    box(world, "Piso", Vector3(0,-0.2,0), Vector3(34,0.4,34), floor_mat)
    box(world, "Teto", Vector3(0,3.5,0), Vector3(34,0.3,34), dark_mat)
    for x in [-17.0,17.0]: box(world,"Parede lateral",Vector3(x,1.6,0),Vector3(.35,3.2,34),wall_mat)
    for z in [-17.0,17.0]: box(world,"Parede externa",Vector3(0,1.6,z),Vector3(34,3.2,.35),wall_mat)
    for z in [-10.0,-4.0,4.0,10.0]:
        for x in [-12.0,-6.0,0.0,6.0,12.0]:
            box(world,"Divisória",Vector3(x,1.5,z),Vector3(0.22,3.0,5.0),wall_mat)
    for x in [-8.5,8.5]:
        box(world,"Parede corredor",Vector3(x,1.5,0),Vector3(.25,3.0,27.0),wall_mat)
    for side in [-1,1]:
        for i in range(8):
            var z := -13.0 + i*3.6
            box(world,"Armário",Vector3(side*15.7,1.0,z),Vector3(1.0,2.0,1.1),dark_mat)
        for room_x in [-13.0,-4.5,4.5,13.0]:
            for row in range(2):
                for col in range(3):
                    var p := Vector3(room_x + (col-1)*1.25,0.55, (row-0.5)*2.0)
                    box(world,"Carteira",p,Vector3(.9,.12,.65),desk_mat,false)
                    box(world,"Pé da carteira",p+Vector3(0,-.27,0),Vector3(.07,.5,.07),dark_mat,false)
            box(world,"Quadro",Vector3(room_x,2.0,-2.35),Vector3(3.0,1.1,.08),dark_mat,false)
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_COLOR
    e.background_color = Color(0.008,0.012,0.01)
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color(0.24,0.29,0.24)
    e.ambient_light_energy = 0.22
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    env.environment = e
    add_child(env)
    for z in range(-14,15,4):
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(0,3.0,z)
        lamp.light_color = Color(0.65,0.75,0.62)
        lamp.light_energy = 0.35
        lamp.omni_range = 5.5
        world.add_child(lamp)
    var gate_mat := mat(Color(0.35,0.22,0.12),0.65)
    var gate := Node3D.new()
    gate.name = "ExitDoor"
    gate.position = Vector3(0,0,15.2)
    world.add_child(gate)
    box(gate,"Portão",Vector3(0,1.4,0),Vector3(3.5,2.8,.25),gate_mat,false)
    for i in range(3):
        var bar := MeshInstance3D.new()
        var bm := BoxMesh.new(); bm.size=Vector3(.12,2.7,.3); bar.mesh=bm; bar.material_override=dark_mat
        bar.position=Vector3(-1.4+i*1.4,1.4,-.02); gate.add_child(bar)
    gate.add_to_group("exit")
    gate.set_meta("is_exit",true)
    for i in range(3):
        var k := Area3D.new()
        k.name = "Chave_%d" % (i+1)
        k.position = [Vector3(-12,0.9,-12),Vector3(12,0.9,1),Vector3(-12,0.9,12)][i]
        var sm := SphereMesh.new(); sm.radius=.18; sm.height=.36
        var visual := MeshInstance3D.new(); visual.mesh=sm; visual.material_override=mat(Color(1.0,.72,.16),.35); k.add_child(visual)
        var cs := CollisionShape3D.new(); var ss := SphereShape3D.new(); ss.radius=.8; cs.shape=ss; k.add_child(cs)
        k.set_meta("key_number",i+1)
        k.body_entered.connect(_on_key_body.bind(k))
        world.add_child(k); key_nodes.append(k)

func build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.position = Vector3(0,0.2,-14)
    player.add_to_group("player")
    var shape := CollisionShape3D.new(); var capsule := CapsuleShape3D.new(); capsule.radius=.32; capsule.height=1.8; shape.shape=capsule; shape.position.y=.9; player.add_child(shape)
    var camera := Camera3D.new(); camera.position.y=1.6; camera.current=true; camera.fov=82; player.add_child(camera)
    var flashlight := SpotLight3D.new(); flashlight.name="Flashlight"; flashlight.position=Vector3(0,0,0); flashlight.rotation_degrees.x=-4; flashlight.light_energy=3.2; flashlight.spot_range=19; flashlight.spot_angle=34; flashlight.shadow_enabled=false; camera.add_child(flashlight)
    player.set_script(load("res://scripts/player.gd"))
    add_child(player)

func build_monster() -> void:
    monster = CharacterBody3D.new()
    monster.name = "Criatura"
    monster.position = Vector3(0,0.15,12)
    var shape := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius=.42; cap.height=2.1; shape.shape=cap; shape.position.y=1.0; monster.add_child(shape)
    var body_mesh := MeshInstance3D.new(); var mesh := CapsuleMesh.new(); mesh.radius=.42; mesh.height=2.1; body_mesh.mesh=mesh
    var mm := mat(Color(.055,.065,.06)); body_mesh.material_override=mm; body_mesh.position.y=1.0; monster.add_child(body_mesh)
    var eye_mat := mat(Color(.85,.04,.025),.25)
    for x in [-.15,.15]:
        var eye := MeshInstance3D.new(); var em := SphereMesh.new(); em.radius=.045; em.height=.09; eye.mesh=em; eye.material_override=eye_mat; eye.position=Vector3(x,1.55,-.37); monster.add_child(eye)
    monster.set_script(load("res://scripts/monster.gd"))
    add_child(monster)

func build_hud() -> void:
    var layer := CanvasLayer.new(); layer.name="HUD"; add_child(layer)
    status=Label.new(); status.position=Vector2(20,16); status.add_theme_font_size_override("font_size",20); status.add_theme_color_override("font_color",Color(.9,.94,.84)); layer.add_child(status)
    var hint := Label.new(); hint.text="WASD / joystick • Arraste para olhar"; hint.position=Vector2(20,45); hint.add_theme_font_size_override("font_size",13); hint.add_theme_color_override("font_color",Color(.65,.7,.65)); layer.add_child(hint)
    var pad := Control.new(); pad.anchor_top=1.0; pad.anchor_bottom=1.0; pad.offset_left=24; pad.offset_top=-214; pad.offset_right=214; pad.offset_bottom=-24; layer.add_child(pad)
    var directions := {"CIMA":Vector2(65,0),"ESQUERDA":Vector2(0,65),"BAIXO":Vector2(65,65),"DIREITA":Vector2(130,65)}
    for label in directions:
        var b := Button.new(); b.text=label; b.position=directions[label]; b.size=Vector2(58,54); b.add_theme_font_size_override("font_size",12); pad.add_child(b)
        b.button_down.connect(_touch_direction.bind(label,true))
        b.button_up.connect(_touch_direction.bind(label,false))
    var actions := Control.new(); actions.anchor_left=1; actions.anchor_right=1; actions.anchor_top=1; actions.anchor_bottom=1; actions.offset_left=-174; actions.offset_right=-18; actions.offset_top=-194; actions.offset_bottom=-18; layer.add_child(actions)
    var flash := Button.new(); flash.text="LANTERNA"; flash.position=Vector2(0,0); flash.size=Vector2(150,48); actions.add_child(flash); flash.pressed.connect(func(): player.toggle_flashlight())
    var crouch := Button.new(); crouch.text="AGACHAR"; crouch.position=Vector2(0,58); crouch.size=Vector2(150,48); actions.add_child(crouch); crouch.pressed.connect(func(): player.toggle_crouch())
    var run_btn := Button.new(); run_btn.text="CORRER"; run_btn.position=Vector2(0,116); run_btn.size=Vector2(150,48); actions.add_child(run_btn); run_btn.button_down.connect(func(): Input.action_press("run")); run_btn.button_up.connect(func(): Input.action_release("run"))
    overlay=ColorRect.new(); overlay.color=Color(0,0,0,.86); overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); overlay.visible=false; layer.add_child(overlay)
    message=Label.new(); message.set_anchors_and_offsets_preset(Control.PRESET_CENTER); message.position=Vector2(-240,-55); message.size=Vector2(480,110); message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; message.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; message.add_theme_font_size_override("font_size",25); overlay.add_child(message)
    var retry := Button.new(); retry.text="RECOMEÇAR"; retry.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); retry.position=Vector2(-85,-75); retry.size=Vector2(170,52); overlay.add_child(retry); retry.pressed.connect(func(): get_tree().reload_current_scene())
    var look_area := Control.new(); look_area.anchor_left=.42; look_area.anchor_right=1.0; look_area.anchor_top=0.0; look_area.anchor_bottom=.60; look_area.mouse_filter=Control.MOUSE_FILTER_STOP; layer.add_child(look_area)
    look_area.gui_input.connect(_on_look_input)

func _touch_direction(label: String, pressed: bool) -> void:
    var v := Vector2.ZERO
    if touch_buttons.has(label): touch_buttons.erase(label)
    if pressed: touch_buttons[label]=true
    if touch_buttons.has("ESQUERDA"): v.x-=1
    if touch_buttons.has("DIREITA"): v.x+=1
    if touch_buttons.has("CIMA"): v.y-=1
    if touch_buttons.has("BAIXO"): v.y+=1
    player.set_touch_move(v)

func _on_look_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed: look_touch=event.index; last_touch=event.position
        elif event.index==look_touch: look_touch=-1
    elif event is InputEventScreenDrag and event.index==look_touch:
        player.add_look_delta(event.relative)
    elif event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
        pass

func _on_key_body(body: Node3D, key: Area3D) -> void:
    if body != player or key.is_queued_for_deletion() or game_over: return
    collected_keys += 1
    key.queue_free()
    status.text="CHAVES: %d/3  •  %s" % [collected_keys,"PORTÃO DESTRANCADO" if collected_keys==3 else "ENCONTRE AS OUTRAS"]

func _process(_delta: float) -> void:
    if game_over: return
    var d := player.global_position.distance_to(monster.global_position)
    if d < 1.1:
        game_over=true; overlay.visible=true; message.text="VOCÊ FOI ENCONTRADO\nA criatura alcançou você."
    if collected_keys>=3 and player.global_position.distance_to(Vector3(0,0,15.2))<2.0:
        game_over=true; overlay.visible=true; message.text="VOCÊ ESCAPOU!\nVocê conseguiu sair da escola."
    if d<5.0:
        status.text="ELA ESTÁ PERTO!  •  CHAVES: %d/3" % collected_keys
