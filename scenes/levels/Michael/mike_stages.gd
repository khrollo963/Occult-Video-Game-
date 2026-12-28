extends RefCounted

## Hand-built routes for Mike's first three Sephiroth.
## Jump reach used while spacing these: about 150px of height, and a running
## jump clears roughly 160px of gap when the landing is 80px higher.
## Rect2 position is the top-left of the solid. The player cannot cross a gap
## by walking the old full-width floor.


static func course_for(level: int) -> Dictionary:
	match level:
		1:
			return _malkuth()
		2:
			return _yesod()
		3:
			return _hod()
		_:
			return {}


static func _malkuth() -> Dictionary:
	# The floor ends. The low road is the snake's bridge. A narrower high road
	# crosses above him and rejoins the stair before the sigil.
	return {
		"width": 2380.0,
		"death_y": 700.0,
		"goal": Vector2(2130, 290),
		"floors": [
			Rect2(70, 595, 400, 42),
		],
		"walls": [],
		"platforms": [
			Rect2(560, 520, 220, 22),
			Rect2(860, 460, 180, 22),
			Rect2(1160, 530, 320, 22),
			Rect2(1480, 455, 200, 22),
			Rect2(1120, 390, 110, 18),
			Rect2(1760, 370, 170, 20),
			Rect2(2020, 290, 230, 22),
			Rect2(1300, 330, 110, 16),
			Rect2(150, 470, 120, 18),
			Rect2(420, 400, 130, 18),
			Rect2(1000, 260, 120, 18),
			Rect2(300, 470, 120, 18),
			Rect2(720, 390, 130, 18),
			Rect2(1000, 320, 120, 18),
			Rect2(1620, 400, 130, 18),
		],
		"enemies": [
			{"type": "snake", "at": Vector2(1320, 500), "patrol": 110.0},
			{"type": "snake", "at": Vector2(900, 430), "patrol": 80.0},
			{"type": "goblinsmasher", "at": Vector2(1800, 340), "patrol": 60.0},
		],
		"marks": [],
		"mystery_blocks": [Vector2(600, 330), Vector2(1200, 300)],
	}


static func _yesod() -> Dictionary:
	# The road climbs into a wall. The sigil is past that wall. The way through
	# is the platform directly above the dead end, then a step that clears the seal.
	return {
		"width": 2500.0,
		"death_y": 700.0,
		"goal": Vector2(2140, 555),
		"floors": [
			Rect2(70, 595, 520, 40),
			Rect2(1040, 595, 728, 40),
			Rect2(1880, 555, 480, 36),
		],
		"walls": [
			Rect2(1768, 180, 44, 460),
		],
		"platforms": [
			Rect2(660, 530, 150, 20),
			Rect2(860, 500, 140, 20),
			Rect2(1200, 520, 160, 20),
			Rect2(1400, 470, 180, 22),
			Rect2(1600, 380, 168, 20),
			Rect2(1590, 250, 130, 16),
			Rect2(1748, 155, 170, 16),
			Rect2(1960, 280, 120, 16),
			Rect2(420, 470, 130, 18),
			Rect2(900, 420, 140, 18),
			Rect2(1700, 320, 130, 18),
		],
		"enemies": [
			{"type": "snake", "at": Vector2(360, 560), "patrol": 140.0},
			{"type": "snake", "at": Vector2(1320, 560), "patrol": 160.0},
		],
		"marks": [
			{"at": Vector2(1668, 300), "text": "SEALED"},
		],
		"mystery_blocks": [Vector2(700, 340), Vector2(1450, 300)],
	}


static func _hod() -> Dictionary:
	# A gate on the courtyard floor blocks the bridge. The seal sits on the
	# pedestal with the goblin. Stepping on it removes the gate.
	return {
		"width": 2380.0,
		"death_y": 700.0,
		"goal": Vector2(2160, 410),
		"floors": [
			Rect2(70, 595, 480, 40),
			Rect2(1100, 595, 480, 40),
		],
		"walls": [],
		"platforms": [
			Rect2(640, 525, 160, 20),
			Rect2(880, 490, 150, 20),
			Rect2(1220, 470, 240, 22),
			Rect2(1680, 500, 280, 22),
			Rect2(2060, 410, 220, 22),
			Rect2(900, 420, 130, 18),
			Rect2(1450, 360, 140, 18),
		],
		"gate": Rect2(1540, 200, 40, 440),
		"switch_at": Vector2(1340, 470),
		"enemies": [
			{"type": "snake", "at": Vector2(1280, 560), "patrol": 80.0},
			{"type": "goblinsmasher", "at": Vector2(1340, 430), "patrol": 50.0},
			{"type": "snake", "at": Vector2(1820, 470), "patrol": 80.0},
		],
		"marks": [
			{"at": Vector2(1296, 418), "text": "SEAL"},
		],
		"mystery_blocks": [Vector2(700, 330), Vector2(1800, 310)],
	}



