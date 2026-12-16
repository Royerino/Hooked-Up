class_name Checkpoint extends Area2D


signal activated(checkpoint: Checkpoint)

var is_activated := false

@onready var respawn_point: Marker2D = $RespawnPoint
@onready var flag: Node2D = $Flag
@onready var fabric: AnimatedSprite2D = $Flag/Fabric
@onready var activate_sound: AudioStreamPlayer2D = $ActivateSound
@onready var sparkles: CPUParticles2D = $Flag/Sparkles
@onready var message: Label = $Message


func get_respawn_position() -> Vector2:
	return respawn_point.global_position


func _on_body_entered(body: Node2D) -> void:
	if is_activated:
		return
		
	if not body is Ganchez:
		return
		
	is_activated = true
	activate_sound.play()
	flag.modulate.a = 1.0
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(fabric, "position:y", -19, 0.5)
	tween.tween_callback(sparkles.restart)
	fabric.play("wave")
	_show_message()
	activated.emit(self)


func _show_message() -> void:
	var final_y := message.position.y

	message.position.y = final_y + 12.0
	message.scale = Vector2.ZERO
	message.show()

	var tween := create_tween()
	tween.tween_property(message, "scale", Vector2.ONE * 1.8, 0.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(message, "position:y", final_y, 0.2) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(message, "scale", Vector2.ONE, 0.3) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_interval(1.0)
	tween.tween_property(message, "modulate:a", 0.0, 0.4)
	tween.tween_callback(message.hide)
