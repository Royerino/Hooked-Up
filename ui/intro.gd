extends Control


signal finished

const LINES: Array[String] = [
	"El Dr. Gánchez lleva meses trabajando en su gran obra: el megaexplosionador.",
	"Esta noche, por fin, impresionará a la Dra. Isabella con un espectáculo de fuego, luces y colores.",
	"Solo falta ajustar el descombobulador nitroplásico...",
	"Uy.",
]
const CHARACTERS_PER_SECOND := 30.0
const CHARACTERS_PER_TICK := 2
const LINE_PAUSE := 2.5
const ISABELLA_LINE := 1
const MISTAKE_LINE := 3
const SKIP_DELAY := 0.5

var current_line := 0
var last_tick_character := 0
var can_skip := false
var is_finished := false

@onready var text: Label = $Text
@onready var stage: Node2D = $Stage
@onready var isabella: AnimatedSprite2D = $Stage/Isabella
@onready var flash: ColorRect = $Flash
@onready var explosion_sound: AudioStreamPlayer = $ExplosionSound
@onready var music: AudioStreamPlayer = $Music
@onready var tick_sound: AudioStreamPlayer = $TickSound


func _ready() -> void:
	isabella.modulate.a = 0.0
	_show_line()
	# No se puede saltar hasta que termina la transición de entrada.
	create_tween().tween_callback(func(): can_skip = true).set_delay(SKIP_DELAY)


func _unhandled_input(event: InputEvent) -> void:
	if can_skip and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_finish()


func _process(_delta: float) -> void:
	_play_text_tick()


func _play_text_tick() -> void:
	var written := int(text.text.length() * text.visible_ratio)
	if written - last_tick_character < CHARACTERS_PER_TICK:
		return
	last_tick_character = written
	tick_sound.pitch_scale = randf_range(0.95, 1.05)
	tick_sound.play()


func _show_line() -> void:
	if current_line >= LINES.size():
		_explode()
		return

	if current_line == ISABELLA_LINE:
		create_tween().tween_property(isabella, "modulate:a", 1.0, 0.6)

	if current_line == MISTAKE_LINE:
		music.stop()

	text.text = LINES[current_line]
	text.visible_ratio = 0.0
	last_tick_character = 0

	var duration := text.text.length() / CHARACTERS_PER_SECOND
	var tween := create_tween()
	tween.tween_property(text, "visible_ratio", 1.0, duration)
	tween.tween_interval(LINE_PAUSE)
	tween.tween_callback(_next_line)


func _next_line() -> void:
	current_line += 1
	_show_line()


func _explode() -> void:
	var tween := create_tween()
	tween.tween_method(_shake, 0.0, 8.0, 0.8)
	tween.tween_callback(explosion_sound.play)
	tween.tween_property(flash, "color:a", 1.0, 0.1)
	tween.tween_interval(0.5)
	tween.tween_property(explosion_sound, "volume_db", -40.0, 1.8).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(_finish)


func _finish() -> void:
	if is_finished:
		return
	is_finished = true
	finished.emit()


func _shake(strength: float) -> void:
	stage.position = Vector2(
		randf_range(-strength, strength),
		randf_range(-strength, strength)
	)
