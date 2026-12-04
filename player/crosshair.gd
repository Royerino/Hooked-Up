extends CanvasLayer


var highlighted: HookPoint = null

@export var gun_raycast: RayCast2D
@export var grappling_hook: GrapplingHook
@export var texture_hookable: Texture2D
@export var texture_blocked: Texture2D


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN


func _process(_delta: float) -> void:
	$Sprite2D.position = get_viewport().get_mouse_position()

	var aimed: HookPoint = null
	if gun_raycast.is_colliding() and grappling_hook.is_hookable(gun_raycast.get_collider()):
		aimed = gun_raycast.get_collider()

	if aimed:
		$Sprite2D.texture = texture_hookable
	else:
		$Sprite2D.texture = texture_blocked

	if not visible:
		aimed = null

	_set_highlighted(aimed)


func _set_highlighted(hook_point: HookPoint) -> void:
	if hook_point == highlighted:
		return
	if is_instance_valid(highlighted):
		highlighted.modulate = Color.WHITE
	if hook_point:
		hook_point.modulate = Color(2, 2, 2)
	highlighted = hook_point


func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
