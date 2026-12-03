extends Node
const CENTRAL_CONTROL = preload(
	"res://scenes/sectors/central_control/central_control.tscn"
)

const TRANSITION_TEST = preload(
	"res://testing/transition_test.tscn"
)

func _ready() -> void:
	SceneManager.setup(
		$Game/World,
		$Game/Player,
		$TransitionUI/FadeRect
	)
	
	await SceneManager.change_sector(CENTRAL_CONTROL)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			if event.physical_keycode == KEY_T:
				if SceneManager.is_transitioning:
					return
				
				if SceneManager.active_sector.scene_file_path == CENTRAL_CONTROL.resource_path:
					SceneManager.change_sector(TRANSITION_TEST)
				else:
					SceneManager.change_sector(CENTRAL_CONTROL)
