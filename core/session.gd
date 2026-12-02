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


func _init(grid_size: Vector2i) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)

	rng.seed = 12345
	food = _random_food_cell()


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	var next_head := dragon.body[0] + dragon.heading
	next_head = Vector2i(posmod(next_head.x, dragon.size.x), posmod(next_head.y, dragon.size.y))

	var eating := next_head == food

	dragon.tick(eating)

	if eating:
		score += 1
		food = _random_food_cell()


func _random_food_cell() -> Vector2i:
	while true:
		var cell := Vector2i(
			rng.randi_range(1, board.size.x - 2), rng.randi_range(1, board.size.y - 2)
		)

		if cell not in dragon.body:
			return cell

	return Vector2i.ZERO
