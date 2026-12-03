## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const GRID := Vector2i(48, 48)  # your call: bigger grids make the dragon feel finer
const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}

var session := Session.new_level("levels/1.txt")
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var food_mesh := MeshInstance3D.new()
var game_over_label := Label.new()
var score_label := Label.new()
var score_layer := CanvasLayer.new()
var camera := Camera3D.new()
var button_layer := CanvasLayer.new()
var button_box := VBoxContainer.new()
var _clock := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	_build_stage()

	food_mesh.mesh = meshes["food"]
	add_child(food_mesh)

	score_layer.layer = 1
	add_child(score_layer)

	score_label.text = "Score: 0"
	score_label.position = Vector2(24, 24)
	score_label.add_theme_font_size_override("font_size", 20)

	score_layer.add_child(score_label)

	game_over_label.text = ""
	game_over_label.visible = false
	game_over_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 32)
	game_over_label.add_theme_color_override("font_color", Color.WHITE)
	game_over_label.add_theme_color_override("font_outline_color", Color.BLACK)
	game_over_label.add_theme_constant_override("outline_size", 8)

	score_layer.add_child(game_over_label)

	_draw_dragon()
	_build_buttons()


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	if session.ended:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_R:
				_restart()
		return

	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.turn(DIRECTIONS[action])


func _process(delta: float) -> void:
	_clock += delta
	var tick_seconds := TICK_SECONDS * session.tick_seconds_multiplier
	while _clock >= tick_seconds:
		_clock -= tick_seconds
		session.tick()
		_draw_dragon()

		if session.ended:
			game_over_label.text = "GAME OVER\nScore: %d\nPress R to restart" % session.score
			game_over_label.visible = true

	_follow(delta)


## Sky, light, and tiles live in app/stage.gd; the camera follows the head.
func _build_stage() -> void:
	add_child(Stage.new(session.board.tiles, meshes))
	add_child(camera)
	camera.position = _center(session.dragon.body[0]) + CAMERA_OFFSET


## Ease toward the head each frame, so the camera glides while the dragon steps.
func _follow(delta: float) -> void:
	var target := _center(session.dragon.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_dragon() -> void:
	var body := session.dragon.body
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][1] * PI / 2

	food_mesh.position = _center(session.food)
	score_label.text = "Score: %d" % session.score


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)


func _restart() -> void:
	session = Session.new_level("levels/1.txt")

	_clock = 0.0

	game_over_label.visible = false

	_draw_dragon()


func _build_buttons() -> void:
	button_layer.layer = 2
	add_child(button_layer)

	button_box.position = Vector2(24, 120)
	button_box.add_theme_constant_override("separation", 6)
	button_layer.add_child(button_box)

	_add_powerup_button("Fast", "fast")
	_add_powerup_button("Slow", "slow")
	_add_powerup_button("Normal", "normal")

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 16)
	button_box.add_child(spacer)

	for path in _level_paths():
		_add_level_button(path)


func _add_powerup_button(label: String, powerup: String) -> void:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.text = label
	button.custom_minimum_size = Vector2(140, 36)
	button.pressed.connect(func() -> void: session.activate_powerup(powerup))
	button_box.add_child(button)


func _add_level_button(path: String) -> void:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.text = path.get_file().get_basename()
	button.custom_minimum_size = Vector2(140, 36)
	button.pressed.connect(func() -> void: _load_level(path))
	button_box.add_child(button)


func _load_level(path: String) -> void:
	for child in get_children():
		if child is Stage or child is Camera3D:
			child.queue_free()
	camera = Camera3D.new()
	session = Session.new_level(path)
	_clock = 0.0
	game_over_label.visible = false
	for segment in segments:
		segment.visible = false
	_build_stage()
	_draw_dragon()


func _level_paths() -> Array[String]:
	var paths: Array[String] = []
	for name in DirAccess.get_files_at("res://levels/"):
		if name.ends_with(".txt"):
			paths.append("res://levels/" + name)
	paths.sort()
	return paths
