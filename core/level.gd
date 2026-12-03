class_name Level
extends RefCounted

const LEGEND := {
	"#": "wall",
	".": "floor",
}


static func from_text(text: String) -> Board:
	var rows: Array[String] = []
	for raw in text.split("\n"):
		var line := raw.strip_edges(false, true)
		if line.is_empty() or line.begins_with(";"):
			continue
		rows.append(line)

	if rows.is_empty():
		return _error_board()

	var width := rows[0].length()
	for i in rows.size():
		if rows[i].length() != width:
			return _error_board()

	var board := Board.new()
	board.size = Vector2i(width, rows.size())
	for y in rows.size():
		for x in width:
			var ch := rows[y][x]
			if not LEGEND.has(ch):
				return _error_board()
			board.tiles[Vector2i(x, y)] = LEGEND[ch]
	return board


static func _error_board() -> Board:
	var board := Board.new()
	board.size = Vector2i(1, 1)
	board.tiles[Vector2i.ZERO] = "wall"
	return board
