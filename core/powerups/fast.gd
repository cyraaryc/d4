class_name Fast
extends Powerup


func apply(session: Session) -> void:
	session.tick_seconds_multiplier = 0.5
