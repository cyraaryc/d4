extends "res://tests/test_case.gd"


func _level_paths() -> Array[String]:
	var paths: Array[String] = []
	for name in DirAccess.get_files_at("levels/"):
		if name.ends_with(".txt"):
			paths.append("levels/" + name)
	paths.sort()
	return paths


func test_every_level_parses() -> void:
	var paths := _level_paths()
	assert_true(paths.size() >= 3)
	for path in paths:
		var board := Level.from_text(FileAccess.get_file_as_string(path))
		assert_true(board.size.x > 0 and board.size.y > 0)
		assert_true(board.is_solid(Vector2i(0, 0)))


func test_start_is_clear() -> void:
	for path in _level_paths():
		var board := Level.from_text(FileAccess.get_file_as_string(path))
		var start := board.size / 2
		assert_false(board.is_solid(start))


func test_food_never_in_wall() -> void:
	for path in _level_paths():
		var session := Session.new_level(path)
		for _attempt in 500:
			var cell := session._random_food_cell()
			assert_false(session.board.is_solid(cell))
