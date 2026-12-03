class_name Slow
extends Powerup


func apply(session: Session) -> void:
	session.tick_seconds_multiplier = 1.5
