## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

var board: Board
var dragon: Dragon

var food: Vector2i
var score := 0
var rng := RandomNumberGenerator.new()

var started := false
var ended := false

var powerups := {
	"fast": Fast.new(),
	"slow": Slow.new(),
	"normal": Normal.new(),
}
var active_powerup := ""
var tick_seconds_multiplier := 1.0


func activate_powerup(name: String) -> void:
	if not powerups.has(name):
		return
	active_powerup = name
	powerups[name].apply(self)


func _init(grid_size: Vector2i) -> void:
	_setup(Board.bordered(grid_size))


static func new_level(path: String) -> Session:
	var session := Session.new(Vector2i(4, 4))
	session._setup(Board.from_file(path))
	return session


func _setup(b: Board) -> void:
	board = b
	dragon = Dragon.new(board.size)
	rng.seed = 12345
	food = _random_food_cell()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	if not started or ended:
		return

	var next_head := dragon.body[0] + dragon.next_heading()

	if board.is_solid(next_head):
		ended = true
		return

	var eating := next_head == food

	if next_head in dragon.body:
		if eating or next_head != dragon.body.back():
			ended = true
			return

	dragon.tick(eating)

	if eating:
		score += 1
		food = _random_food_cell()


func _random_food_cell() -> Vector2i:
	for _attempt in 1000:
		var cell := Vector2i(
			rng.randi_range(1, board.size.x - 2), rng.randi_range(1, board.size.y - 2)
		)
		if board.is_solid(cell):
			continue
		if cell in dragon.body:
			continue
		return cell
	return Vector2i.ZERO


func turn(direction: Vector2i) -> void:
	if ended:
		return

	dragon.turn(direction)
	started = true
