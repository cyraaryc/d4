extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.turn(Vector2i.RIGHT)
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_eating_food_grows_the_dragon_and_increases_score() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.food = Vector2i(6, 5)
	session.turn(Vector2i.RIGHT)

	var old_length := session.dragon.body.size()
	session.tick()

	assert_eq(session.dragon.body.size(), old_length + 1)
	assert_eq(session.score, 1)


func test_food_never_spawns_on_the_dragon() -> void:
	var session := Session.new(Vector2i(10, 10))

	for _i in 100:
		assert_true(session.food not in session.dragon.body)
		session.food = session._random_food_cell()


func test_the_dragon_does_not_move_before_the_first_turn() -> void:
	var session := Session.new(Vector2i(10, 10))
	var old_body := session.dragon.body.duplicate()

	session.tick()

	assert_eq(session.dragon.body, old_body)
	assert_true(not session.started)


func test_hitting_a_wall_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))

	session.dragon.body.clear()
	session.dragon.body.append(Vector2i(8, 5))
	session.dragon.body.append(Vector2i(7, 5))
	session.dragon.body.append(Vector2i(6, 5))
	session.dragon.body.append(Vector2i(5, 5))
	session.food = Vector2i(2, 2)

	session.turn(Vector2i.RIGHT)
	session.tick()

	assert_true(session.ended)
	assert_eq(session.dragon.body[0], Vector2i(8, 5))


func test_biting_the_body_ends_the_run() -> void:
	var session := Session.new(Vector2i(10, 10))

	session.dragon.body.clear()
	session.dragon.body.append(Vector2i(4, 4))
	session.dragon.body.append(Vector2i(4, 5))
	session.dragon.body.append(Vector2i(5, 4))
	session.dragon.body.append(Vector2i(5, 5))
	session.food = Vector2i(2, 2)

	session.turn(Vector2i.RIGHT)
	session.tick()

	assert_true(session.ended)
	assert_eq(session.dragon.body[0], Vector2i(4, 4))


func test_moving_into_the_departing_tail_is_safe() -> void:
	var session := Session.new(Vector2i(10, 10))

	session.dragon.body.clear()
	session.dragon.body.append(Vector2i(4, 4))
	session.dragon.body.append(Vector2i(4, 5))
	session.dragon.body.append(Vector2i(5, 5))
	session.dragon.body.append(Vector2i(5, 4))
	session.food = Vector2i(2, 2)

	session.turn(Vector2i.RIGHT)
	session.tick()

	assert_true(not session.ended)
	assert_eq(session.dragon.body[0], Vector2i(5, 4))
