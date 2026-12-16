extends Node2D


signal finished
signal main_menu_requested

const RESPAWN_TIME := 0.6
const START_LINES_DELAY := 1.0

var is_finished := false
var is_respawning := false
var play_zone_rect: Rect2

@export var start_lines: Array[String]

@onready var player: CharacterBody2D = $PlayZone/Ganchez
@onready var respawn_point: Marker2D = $PlayZone/Respawn
@onready var zone_shape: CollisionShape2D = $PlayZone/CollisionShape2D
@onready var checkpoints: Node2D = $PlayZone/Checkpoints
@onready var death_sound: AudioStreamPlayer = $DeathSound
@onready var death_particles: CPUParticles2D = $DeathParticles


func _ready() -> void:
	_place_player()
	_connect_checkpoints()
	var shape := zone_shape.shape as RectangleShape2D
	var size: Vector2 = shape.size * zone_shape.global_scale
	play_zone_rect = Rect2(zone_shape.global_position - size / 2.0, size)
	player.set_camera_limits(play_zone_rect)
	if not start_lines.is_empty():
		player.say(start_lines, START_LINES_DELAY)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("reset"):
		_restart_level()


func _restart_level() -> void:
	if is_finished or is_respawning:
		return
	_place_player()


func _place_player() -> void:
	player.respawn_at(respawn_point.global_position)
	get_tree().call_group("restartable", "restart")


func _kill_player() -> void:
	is_respawning = true
	death_sound.play()
	death_particles.global_position = Vector2(player.global_position.x, play_zone_rect.end.y)
	death_particles.restart()
	player.set_controllable(false)
	await get_tree().create_timer(RESPAWN_TIME).timeout
	_place_player()
	is_respawning = false


func _on_play_zone_body_exited(body: Node2D) -> void:
	if body != player or is_finished or is_respawning:
		return
	_kill_player()
	

func _connect_checkpoints() -> void:
	for checkpoint: Checkpoint in checkpoints.get_children():
		checkpoint.activated.connect(_on_checkpoint_activated)


func _on_checkpoint_activated(checkpoint: Checkpoint) -> void:
	respawn_point.global_position = checkpoint.get_respawn_position()


func _on_goal_reached() -> void:
	if is_finished:
		return
	is_finished = true
	finished.emit()


func _on_pause_menu_restart_requested() -> void:
	_restart_level()


func _on_pause_menu_main_menu_requested() -> void:
	main_menu_requested.emit()
