extends "res://tests/test_case.gd"


func test_fast_speeds_up() -> void:
	var s := Session.new(Vector2i(20, 20))
	assert_eq(s.tick_seconds_multiplier, 1.0)
	s.activate_powerup("fast")
	assert_eq(s.tick_seconds_multiplier, 0.5)


func test_slow_slows_down() -> void:
	var s := Session.new(Vector2i(20, 20))
	s.activate_powerup("slow")
	assert_eq(s.tick_seconds_multiplier, 1.5)


func test_normal_time_normals_time() -> void:
	var s := Session.new(Vector2i(20, 20))
	s.activate_powerup("normal")
	assert_eq(s.tick_seconds_multiplier, 1)


class CountingPowerup:
	extends Powerup
	var calls := 0

	func apply(_session: Session) -> void:
		calls += 1


func test_fourth_powerup_needs_only_registration() -> void:
	var s := Session.new(Vector2i(20, 20))
	var counter := CountingPowerup.new()
	s.powerups["counting"] = counter
	s.activate_powerup("counting")
	assert_eq(counter.calls, 1)
