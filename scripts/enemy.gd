extends CharacterBody3D

@export var move_speed: float = 2.6
@export var max_health: int = 75
var health: int = 75
var attack_timer := 0.0
var wander_timer := 0.0
var wander_direction := Vector3.ZERO
var player: Node3D

func _ready() -> void:
    add_to_group("enemies")
    health = max_health
    player = get_tree().get_first_node_in_group("player")
    if not player:
        player = get_tree().current_scene.get_node_or_null("Player")
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.38, 0.55, 0.28)
    $Body.material_override = mat

func _physics_process(delta: float) -> void:
    attack_timer = maxf(0.0, attack_timer - delta)
    if not is_instance_valid(player):
        player = get_tree().current_scene.get_node_or_null("Player")
        return

    var to_player := player.global_position - global_position
    to_player.y = 0
    var distance := to_player.length()
    var direction := Vector3.ZERO

    if distance > 1.7 and distance < 14.0:
        direction = to_player.normalized()
    else:
        wander_timer -= delta
        if wander_timer <= 0.0:
            wander_timer = randf_range(1.2, 3.0)
            wander_direction = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized()
        direction = wander_direction * 0.45

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = -0.5
    move_and_slide()

    if direction.length() > 0.1:
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), 5.0 * delta)

    if distance < 1.8 and attack_timer <= 0.0:
        attack_timer = 1.4
        if player.has_method("take_damage"):
            player.take_damage(8)

func take_damage(amount: int) -> void:
    health -= amount
    if health <= 0:
        queue_free()
