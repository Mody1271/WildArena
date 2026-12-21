extends CharacterBody3D

signal health_changed(value: int)

@export var move_speed: float = 6.0
@export var attack_range: float = 2.5
@export var attack_damage: int = 25
@export var max_health: int = 100

var health: int = 100
var touch_direction := Vector2.ZERO
var attack_cooldown := 0.0
@onready var camera_pivot: Node3D = $CameraPivot

func _ready() -> void:
    health = max_health
    health_changed.emit(health)
    camera_pivot.rotation_degrees.x = -12.0

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var input_dir := Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    if touch_direction.length() > 0.1:
        input_dir = touch_direction
    input_dir = input_dir.normalized()

    var cam_basis := camera_pivot.global_transform.basis
    var forward := -cam_basis.z
    var right := cam_basis.x
    var direction := (right * input_dir.x + forward * input_dir.y)
    direction.y = 0
    direction = direction.normalized()

    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= 20.0 * delta
    else:
        velocity.y = -0.5
    move_and_slide()

    if direction.length() > 0.1:
        var target_angle := atan2(direction.x, direction.z)
        rotation.y = lerp_angle(rotation.y, target_angle, 9.0 * delta)

    if Input.is_action_just_pressed("attack"):
        perform_attack()

func set_touch_direction(direction: Vector2) -> void:
    touch_direction = direction

func clear_touch_direction() -> void:
    touch_direction = Vector2.ZERO

func perform_attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.55
    var nearest: Node3D = null
    var nearest_distance := attack_range
    for enemy in get_tree().get_nodes_in_group("enemies"):
        if not is_instance_valid(enemy):
            continue
        var distance := global_position.distance_to(enemy.global_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest = enemy
    if nearest and nearest.has_method("take_damage"):
        nearest.take_damage(attack_damage)

func take_damage(amount: int) -> void:
    health = maxi(0, health - amount)
    health_changed.emit(health)
    if health <= 0:
        health = max_health
        global_position = Vector3(0, 0.2, 5)
        health_changed.emit(health)
