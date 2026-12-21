extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var health_label: Label = $UI/HUD/Health
@onready var info_label: Label = $UI/HUD/Info

func _ready() -> void:
    var hud := $UI/HUD
    hud.get_node("AttackButton").pressed.connect(player.perform_attack)
    hud.get_node("UpButton").button_down.connect(func(): player.set_touch_direction(Vector2.UP))
    hud.get_node("UpButton").button_up.connect(player.clear_touch_direction)
    hud.get_node("DownButton").button_down.connect(func(): player.set_touch_direction(Vector2.DOWN))
    hud.get_node("DownButton").button_up.connect(player.clear_touch_direction)
    hud.get_node("LeftButton").button_down.connect(func(): player.set_touch_direction(Vector2.LEFT))
    hud.get_node("LeftButton").button_up.connect(player.clear_touch_direction)
    hud.get_node("RightButton").button_down.connect(func(): player.set_touch_direction(Vector2.RIGHT))
    hud.get_node("RightButton").button_up.connect(player.clear_touch_direction)
    player.health_changed.connect(_on_health_changed)
    info_label.text = "WASD / buttons: Move     SPACE / ATTACK: Hit nearby bots"

func _on_health_changed(value: int) -> void:
    health_label.text = "HEALTH: %d" % value
