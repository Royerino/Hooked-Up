class_name SpeechLabel extends Label


const CHARACTERS_PER_SECOND := 30.0
const CHARACTERS_PER_TICK := 2
const LINE_PAUSE := 2.0
const FADE_TIME := 0.3

var last_tick_character := 0
var tween: Tween

@onready var tick_sound: AudioStreamPlayer = $TickSound


func _ready() -> void:
	hide()


func _process(_delta: float) -> void:
	if visible:
		_play_text_tick()


func say(lines: Array[String], delay := 0.0) -> void:
	if tween:
		tween.kill()
	hide()

	tween = create_tween()
	tween.tween_interval(delay)
	for line in lines:
		tween.tween_callback(_start_line.bind(line))
		tween.tween_property(self, "visible_ratio", 1.0, line.length() / CHARACTERS_PER_SECOND)
		tween.tween_interval(LINE_PAUSE)
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(hide)


func _start_line(line: String) -> void:
	text = line
	visible_ratio = 0.0
	last_tick_character = 0
	modulate.a = 1.0
	show()


func _play_text_tick() -> void:
	var written := int(text.length() * visible_ratio)
	if written - last_tick_character < CHARACTERS_PER_TICK:
		return
	last_tick_character = written
	tick_sound.pitch_scale = randf_range(0.95, 1.05)
	tick_sound.play()
