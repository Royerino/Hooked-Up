class_name GunPickup extends Area2D


const PICKUP_LINES: Array[String] = [
	"¡Anda, mi primer invento! ¡La pistola gancho!",
	"Sabía que tirarla a la basura era buena idea.",
]
const PICKUP_LINES_DELAY := 0.4

var time := 0.0

@onready var gun_sprite: Sprite2D = $Sprite2D
@onready var pickup_sound: AudioStreamPlayer = $PickupSound
@onready var light: PointLight2D = $Light


func _process(delta: float) -> void:
	time += delta
	
	# Animar la pistola arriba y abajo.
	gun_sprite.position.y = sin(time * 3.0) * 2.0
	
	# Animar el giro de la pistola.
	gun_sprite.scale.x = cos(time * 2.0)
	
	# Animar el brillo de la pistola.
	light.energy = 1.8 + sin(time * 3.0) * 0.6


func _on_body_entered(body: Node2D) -> void:
	if body is Ganchez:
		body.set_has_gun(true)
		body.say(PICKUP_LINES, PICKUP_LINES_DELAY)
		gun_sprite.visible = false
		light.visible = false
		set_deferred("monitoring", false)
		pickup_sound.play()
		await pickup_sound.finished
		queue_free()
