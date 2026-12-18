extends Node3D

const HEROES = [
    {"name":"IRON MAN", "color":Color(0.85,0.12,0.08), "power":"RAYO REPULSOR"},
    {"name":"CAPITÁN", "color":Color(0.12,0.28,0.82), "power":"GOLPE DEL ESCUDO"},
    {"name":"THOR", "color":Color(0.48,0.55,0.68), "power":"TRUENO"},
    {"name":"HULK", "color":Color(0.12,0.62,0.18), "power":"GOLPE TITÁN"}
]
const BASE_HERO_MODEL_PATH := "res://assets/characters/man_base_character(2).glb"
# Rutas individuales: cada héroe podrá tener su propio GLB riggeado y texturizado.
# Mientras falte un modelo definitivo, se conserva el cuerpo base existente.
const HERO_MODEL_PATHS := [
    "res://assets/characters/iron_man.glb",
    "res://assets/characters/captain_america.glb",
    "res://assets/characters/thor.glb",
    "res://assets/characters/hulk.glb"
]

var hero_index := 0
var player
var enemies := []
var score := 0
var health := 100.0
var attack_cooldown := 0.0
var special_cooldown := 0.0
var move_vector := Vector2.ZERO
var joystick_touch := -1
var joystick_origin := Vector2.ZERO
var joystick_value := Vector2.ZERO
var hud: CanvasLayer
var status_label: Label
var hero_label: Label
var health_bar: ProgressBar
var score_label: Label
var attack_button: Button
var special_button: Button
var hero_button: Button
var joystick_area: Control

func _ready():
    _build_world()
    _create_player()
    _spawn_wave()
    _build_hud()
    _update_hud()

func _process(delta):
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    special_cooldown = maxf(0.0, special_cooldown - delta)
    if is_instance_valid(player):
        var cam = get_viewport().get_camera_3d()
        if cam:
            var target = player.global_position + Vector3(0, 3.2, 7.5)
            cam.global_position = cam.global_position.lerp(target, minf(delta * 4.0, 1.0))
            cam.look_at(player.global_position + Vector3(0, 1.0, 0), Vector3.UP)
    if enemies.is_empty():
        _spawn_wave()
    _update_hud()

func _physics_process(_delta):
    if not is_instance_valid(player):
        return
    var direction = Vector3(move_vector.x, 0, move_vector.y)
    if direction.length() > 0.08:
        player.velocity.x = direction.x * 6.0
        player.velocity.z = direction.z * 6.0
        player.look_at(player.global_position + direction, Vector3.UP)
    else:
        player.velocity.x = move_toward(player.velocity.x, 0.0, 25.0 * get_physics_process_delta_time())
        player.velocity.z = move_toward(player.velocity.z, 0.0, 25.0 * get_physics_process_delta_time())
    player.velocity.y -= 22.0 * get_physics_process_delta_time()
    player.move_and_slide()

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_SPACE: _attack()
        elif event.keycode == KEY_E: _special()
        elif event.keycode == KEY_TAB: _next_hero()
        elif event.keycode == KEY_W or event.keycode == KEY_UP: move_vector.y = -1
        elif event.keycode == KEY_S or event.keycode == KEY_DOWN: move_vector.y = 1
        elif event.keycode == KEY_A or event.keycode == KEY_LEFT: move_vector.x = -1
        elif event.keycode == KEY_D or event.keycode == KEY_RIGHT: move_vector.x = 1
    elif event is InputEventKey and not event.pressed:
        if event.keycode in [KEY_W, KEY_UP, KEY_S, KEY_DOWN]: move_vector.y = 0
        if event.keycode in [KEY_A, KEY_LEFT, KEY_D, KEY_RIGHT]: move_vector.x = 0

func _build_world():
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.42,0.48,0.62)
    environment.ambient_light_energy = 0.7
    env.environment = environment
    add_child(env)
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-52, -28, 0)
    sun.light_energy = 1.4
    add_child(sun)
    var floor = MeshInstance3D.new()
    var mesh = PlaneMesh.new()
    mesh.size = Vector2(36,36)
    floor.mesh = mesh
    floor.position.y = -0.12
    floor.material_override = _mat(Color(0.10,0.14,0.19), 0.85)
    add_child(floor)
    for i in range(12):
        var pillar = MeshInstance3D.new()
        var box = BoxMesh.new()
        box.size = Vector3(1.0, randf_range(2.0,5.0), 1.0)
        pillar.mesh = box
        pillar.position = Vector3(randf_range(-15,15), box.size.y/2-0.1, randf_range(-15,15))
        pillar.material_override = _mat(Color(0.16,0.21,0.29))
        add_child(pillar)
    var camera = Camera3D.new()
    camera.position = Vector3(0,7,11)
    camera.current = true
    camera.fov = 70
    add_child(camera)

func _mat(color: Color, roughness := 0.55):
    var m = StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    return m

func _make_fighter(color: Color, is_enemy := false, model_path: String = ""):
    var root = CharacterBody3D.new()
    # Si el modelo humano GLB está instalado, se usa para el héroe.
    # Los enemigos conservan su modelo provisional hasta tener sus propios recursos.
    if not is_enemy and _attach_base_glb(root, color, model_path):
        return root
    var body = MeshInstance3D.new()
    var capsule = CapsuleMesh.new()
    capsule.radius = 0.48 if not is_enemy else 0.42
    capsule.height = 1.65
    body.mesh = capsule
    body.position.y = 1.0
    body.material_override = _mat(color, 0.35)
    root.add_child(body)
    var head = MeshInstance3D.new()
    var sphere = SphereMesh.new()
    sphere.radius = 0.34
    head.mesh = sphere
    head.position.y = 2.08
    head.material_override = _mat(Color(0.88,0.72,0.58) if not is_enemy else Color(0.35,0.08,0.12))
    root.add_child(head)
    var marker = MeshInstance3D.new()
    var ring = CylinderMesh.new()
    ring.top_radius = 0.62
    ring.bottom_radius = 0.62
    ring.height = 0.06
    marker.mesh = ring
    marker.position.y = 0.04
    marker.material_override = _mat(Color(0.1,0.85,1.0) if not is_enemy else Color(1,0.12,0.08))
    root.add_child(marker)
    var collision = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 2.0
    collision.shape = shape
    collision.position.y = 1.0
    root.add_child(collision)
    return root

func _attach_base_glb(root: CharacterBody3D, tint: Color, model_path: String = "") -> bool:
    # Prioriza el modelo propio del héroe. El GLB humano base queda como respaldo
    # temporal hasta incorporar los cuatro modelos definitivos.
    var selected_path := model_path if not model_path.is_empty() and ResourceLoader.exists(model_path) else BASE_HERO_MODEL_PATH
    if not ResourceLoader.exists(selected_path):
        return false
    var packed := load(selected_path) as PackedScene
    if packed == null:
        push_warning("No se pudo cargar el modelo GLB: " + selected_path)
        return false
    var visual := packed.instantiate() as Node3D
    if visual == null:
        push_warning("La escena GLB no tiene un nodo 3D como raíz: " + selected_path)
        return false
    visual.name = "ImportedHeroVisual"
    root.add_child(visual)

    # Ajusta automáticamente el modelo importado a una altura de 1,9 m
    # y apoya los pies en el suelo, aunque el origen del GLB esté desplazado.
    var measured: Array = _measure_model_bounds(visual, Transform3D.IDENTITY, AABB(), false)
    if bool(measured[1]):
        var bounds: AABB = measured[0]
        var model_height := maxf(bounds.size.y, 0.01)
        var model_scale := 1.9 / model_height
        visual.scale = Vector3.ONE * model_scale
        var center := bounds.get_center()
        visual.position = Vector3(-center.x * model_scale, -bounds.position.y * model_scale, -center.z * model_scale)
    else:
        push_warning("El GLB no contiene mallas visibles: " + selected_path)

    _tint_imported_meshes(visual, tint)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.48
    shape.height = 2.0
    collision.shape = shape
    collision.position.y = 1.0
    root.add_child(collision)
    return true

func _measure_model_bounds(node: Node, parent_transform: Transform3D, bounds: AABB, found: bool) -> Array:
    var current_transform := parent_transform
    if node is Node3D:
        current_transform = parent_transform * (node as Node3D).transform
    if node is MeshInstance3D:
        var mesh_instance := node as MeshInstance3D
        if mesh_instance.mesh != null:
            var local_bounds: AABB = mesh_instance.get_aabb()
            for x in [0, 1]:
                for y in [0, 1]:
                    for z in [0, 1]:
                        var corner := local_bounds.position + Vector3(
                            local_bounds.size.x * x,
                            local_bounds.size.y * y,
                            local_bounds.size.z * z
                        )
                        var point: Vector3 = current_transform * corner
                        if not found:
                            bounds = AABB(point, Vector3.ZERO)
                            found = true
                        else:
                            bounds = bounds.expand(point)
    for child in node.get_children():
        var result: Array = _measure_model_bounds(child, current_transform, bounds, found)
        bounds = result[0]
        found = result[1]
    return [bounds, found]

func _tint_imported_meshes(node: Node, tint: Color) -> void:
    if node is MeshInstance3D:
        var mesh_instance := node as MeshInstance3D
        if mesh_instance.mesh != null:
            for surface in range(mesh_instance.mesh.get_surface_count()):
                var source_material := mesh_instance.get_active_material(surface)
                if source_material is StandardMaterial3D:
                    var material := (source_material as StandardMaterial3D).duplicate() as StandardMaterial3D
                    material.albedo_color = material.albedo_color.lerp(tint, 0.18)
                    mesh_instance.set_surface_override_material(surface, material)
    for child in node.get_children():
        _tint_imported_meshes(child, tint)

func _create_player():
    player = _make_fighter(HEROES[hero_index].color, false, HERO_MODEL_PATHS[hero_index])
    player.position = Vector3(0,0,0)
    add_child(player)

func _spawn_wave():
    for i in range(4):
        var enemy = _make_fighter(Color(0.42,0.08,0.16), true)
        enemy.position = Vector3(randf_range(-8,8), 0, randf_range(-8,-3))
        enemy.set_meta("hp", 55.0)
        enemy.set_meta("hit_timer", 0.0)
        add_child(enemy)
        enemies.append(enemy)

func _attack():
    if attack_cooldown > 0: return
    attack_cooldown = 0.45
    _hit_enemies(2.5, 24.0, false)

func _special():
    if special_cooldown > 0: return
    special_cooldown = 4.0
    _hit_enemies(5.5, 65.0, true)
    status_label.text = HEROES[hero_index].power + "!"

func _hit_enemies(radius: float, damage: float, special: bool):
    for enemy in enemies.duplicate():
        if is_instance_valid(enemy) and player.global_position.distance_to(enemy.global_position) <= radius:
            enemy.set_meta("hp", float(enemy.get_meta("hp")) - damage)
            var push = (enemy.global_position - player.global_position).normalized()
            enemy.velocity += push * (9.0 if special else 4.0)
            if float(enemy.get_meta("hp")) <= 0:
                enemies.erase(enemy)
                enemy.queue_free()
                score += 100
    _update_hud()

func _build_hud():
    hud = CanvasLayer.new()
    add_child(hud)
    var panel = Panel.new()
    panel.position = Vector2(18,16)
    panel.size = Vector2(300,112)
    panel.modulate = Color(1,1,1,0.88)
    hud.add_child(panel)
    hero_label = Label.new()
    hero_label.position = Vector2(30,20)
    hero_label.add_theme_font_size_override("font_size", 22)
    hud.add_child(hero_label)
    health_bar = ProgressBar.new()
    health_bar.position = Vector2(30,55)
    health_bar.size = Vector2(260,20)
    health_bar.max_value = 100
    health_bar.show_percentage = false
    hud.add_child(health_bar)
    score_label = Label.new()
    score_label.position = Vector2(30,82)
    score_label.add_theme_font_size_override("font_size", 17)
    hud.add_child(score_label)
    status_label = Label.new()
    status_label.anchor_left = 0.5
    status_label.anchor_right = 0.5
    status_label.position = Vector2(-160,20)
    status_label.size = Vector2(320,40)
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_font_size_override("font_size", 22)
    hud.add_child(status_label)
    var help = Label.new()
    help.text = "Mover: WASD / joystick    Ataque: ESPACIO    Especial: E    Cambiar héroe: TAB"
    help.anchor_top = 1
    help.position = Vector2(18,-34)
    help.add_theme_font_size_override("font_size", 14)
    hud.add_child(help)
    attack_button = _make_button("ATACAR", Vector2(-190,-115), Vector2(160,70))
    special_button = _make_button("PODER", Vector2(-190,-195), Vector2(160,65))
    hero_button = _make_button("HÉROE", Vector2(-365,-115), Vector2(145,60))
    attack_button.pressed.connect(_attack)
    special_button.pressed.connect(_special)
    hero_button.pressed.connect(_next_hero)
    _create_joystick()

func _make_button(caption: String, offset: Vector2, dimensions: Vector2):
    var b = Button.new()
    b.text = caption
    b.anchor_left = 1
    b.anchor_right = 1
    b.anchor_top = 1
    b.anchor_bottom = 1
    b.position = offset
    b.size = dimensions
    b.add_theme_font_size_override("font_size", 20)
    hud.add_child(b)
    return b

func _create_joystick():
    joystick_area = Control.new()
    joystick_area.anchor_top = 1
    joystick_area.anchor_bottom = 1
    joystick_area.position = Vector2(25,-220)
    joystick_area.size = Vector2(190,190)
    joystick_area.mouse_filter = Control.MOUSE_FILTER_STOP
    hud.add_child(joystick_area)
    joystick_area.draw.connect(_draw_joystick)
    joystick_area.gui_input.connect(_joystick_input)

func _draw_joystick():
    var center = Vector2(95,95)
    joystick_area.draw_circle(center, 78, Color(0.2,0.3,0.42,0.35))
    joystick_area.draw_circle(center + joystick_value * 52, 31, Color(0.3,0.75,1,0.72))

func _joystick_input(event):
    if event is InputEventScreenTouch:
        if event.pressed:
            joystick_touch = event.index
            _set_joystick(event.position)
        elif event.index == joystick_touch:
            joystick_touch = -1
            joystick_value = Vector2.ZERO
            move_vector = Vector2.ZERO
            joystick_area.queue_redraw()
    elif event is InputEventScreenDrag and event.index == joystick_touch:
        _set_joystick(event.position)

func _set_joystick(pos: Vector2):
    joystick_value = ((pos - Vector2(95,95)) / 65.0).limit_length(1.0)
    move_vector = joystick_value
    joystick_area.queue_redraw()

func _next_hero():
    hero_index = (hero_index + 1) % HEROES.size()
    if is_instance_valid(player):
        var old_position = player.position
        player.queue_free()
        player = _make_fighter(HEROES[hero_index].color, false, HERO_MODEL_PATHS[hero_index])
        player.position = old_position
        add_child(player)
    _update_hud()

func _update_hud():
    if not is_instance_valid(hud): return
    hero_label.text = HEROES[hero_index].name
    health_bar.value = health
    score_label.text = "PUNTAJE: " + str(score) + "   ENEMIGOS: " + str(enemies.size())
    if status_label.text == "":
        status_label.text = "¡DEFENDÉ LA ARENA!"
