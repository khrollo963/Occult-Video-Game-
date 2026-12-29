extends RefCounted

## Authored courses for Mike's first three Sephiroth.
## Stage rectangles are world-space top-left/size. Traversal uses Mike's
## double-jump; generous main-path steps are paired with optional risk/reward ledges.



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
	# Earth fractures into a low causeway and a high shortcut. The low road
	# teaches wide landings; the high road skips the basin snakes. Both rejoin
	# at the switchback stair that climbs to the goal terrace.
	return {
		"width": 2520.0,
		"death_y": 700.0,
		"goal": Vector2(2280, 318),
		"floors": [
			Rect2(50, 595, 340, 42),
			Rect2(1080, 595, 220, 42),
			Rect2(1980, 595, 480, 42),
		],
		"walls": [],
		"platforms": [
			# Low road: spaced landings over the broken earth.
			Rect2(430, 525, 145, 20), Rect2(700, 488, 145, 20),
			Rect2(940, 528, 140, 20), Rect2(1360, 512, 145, 20),
			Rect2(1640, 478, 145, 20), Rect2(1860, 522, 140, 20),
			# High road: committed jumps with open air between steps.
			Rect2(400, 400, 125, 18), Rect2(690, 308, 125, 18),
			Rect2(990, 228, 125, 18), Rect2(1290, 302, 125, 18),
			Rect2(1590, 214, 125, 18), Rect2(1850, 328, 130, 18),
			# Rejoin stair and goal terrace.
			Rect2(2060, 424, 155, 20), Rect2(2200, 352, 155, 20),
			Rect2(2220, 318, 200, 20),
			# Sparse secret perches for the high mystery blocks.
			Rect2(270, 338, 125, 18), Rect2(1480, 138, 125, 18),
		],
		"enemies": [
			{"type": "snake", "at": Vector2(760, 456), "patrol": 48.0},
			{"type": "snake", "at": Vector2(1420, 480), "patrol": 48.0},
			{"type": "goblinsmasher", "at": Vector2(2120, 386), "patrol": 42.0},
		],
		"marks": [
			{"at": Vector2(450, 478), "text": "LOW ROAD  •  WIDE LANDINGS"},
			{"at": Vector2(700, 258), "text": "HIGH ROAD  •  SHORTCUT"},
			{"at": Vector2(1280, 255), "text": "THE SWITCHBACK"},
			{"at": Vector2(2060, 372), "text": "BOTH ROADS REJOIN"},
			{"at": Vector2(2220, 268), "text": "GOAL TERRACE"},
			{"at": Vector2(280, 298), "text": "SECRET CACHE"},
		],
		"mystery_blocks": [Vector2(330, 168), Vector2(750, 138), Vector2(1540, 64), Vector2(2260, 148)],
		"beacons": [
			{"at": Vector2(330, 300), "label": "SECRET CACHE", "kind": "secret"},
			{"at": Vector2(1040, 175), "label": "SHORTCUT", "kind": "route"},
		],
	}


static func _yesod() -> Dictionary:
	# A moonlit undercroft feeds a seal wall that cannot be walked through.
	# The intended route climbs the moon-steps, crosses above the seal, then
	# drops onto the foundation terrace that holds the goal.
	return {
		"width": 2620.0,
		"death_y": 700.0,
		"goal": Vector2(2360, 515),
		"floors": [
			Rect2(50, 595, 400, 40),
			Rect2(1220, 595, 240, 40),
			Rect2(2160, 555, 400, 36),
		],
		"walls": [Rect2(1788, 150, 46, 490)],
		"platforms": [
			# Undercroft approach with open gaps over the basin.
			Rect2(490, 528, 145, 20), Rect2(760, 482, 145, 20),
			Rect2(1040, 522, 145, 20),
			# Ascending moon-steps sit left of the seal wall.
			Rect2(1460, 428, 145, 18), Rect2(1585, 308, 140, 18),
			Rect2(1535, 188, 145, 18), Rect2(1740, 145, 180, 18),
			# Drop route back to the foundation.
			Rect2(1960, 228, 145, 18), Rect2(2140, 338, 150, 18),
			Rect2(2260, 468, 155, 20), Rect2(2300, 515, 190, 20),
			# Sparse optional ledges, kept off the main jump line.
			Rect2(390, 398, 125, 18), Rect2(900, 352, 130, 18),
			Rect2(1280, 272, 125, 18), Rect2(1880, 168, 130, 18),
		],
		"enemies": [
			{"type": "snake", "at": Vector2(280, 560), "patrol": 80.0},
			{"type": "snake", "at": Vector2(1100, 488), "patrol": 48.0},
			{"type": "goblinsmasher", "at": Vector2(1640, 268), "patrol": 36.0},
			{"type": "sorcerer", "at": Vector2(1805, 108), "patrol": 32.0},
			{"type": "snake", "at": Vector2(2200, 300), "patrol": 42.0},
		],
		"marks": [
			{"at": Vector2(500, 478), "text": "THE UNDERCROFT"},
			{"at": Vector2(1460, 378), "text": "MOON-STEPS"},
			{"at": Vector2(1605, 138), "text": "SEALED BELOW  •  PASS ABOVE"},
			{"at": Vector2(2060, 188), "text": "DROP TO THE FOUNDATION"},
			{"at": Vector2(2280, 465), "text": "GOAL TERRACE"},
			{"at": Vector2(1885, 128), "text": "OVER THE SEAL"},
		],
		"mystery_blocks": [Vector2(450, 228), Vector2(960, 182), Vector2(1600, 64), Vector2(2185, 168)],
		"beacons": [
			{"at": Vector2(450, 358), "label": "HIDDEN LEDGE", "kind": "secret"},
			{"at": Vector2(1840, 85), "label": "ABOVE THE SEAL", "kind": "route"},
		],
	}


static func _hod() -> Dictionary:
	# The orange courtyard teaches a readable three-part puzzle: climb to the
	# guarded seal, touch it to retract the gate, then take either the bridge or
	# a high balcony to the finish terrace.
	return {
		"width": 2460.0,
		"death_y": 700.0,
		"goal": Vector2(2240, 390),
		"floors": [
			Rect2(70, 595, 470, 40), Rect2(1080, 595, 480, 40),
			Rect2(1640, 595, 250, 40), Rect2(2050, 555, 350, 36),
		],
		"platforms": [
			# Approach ramp and overlook above the courtyard.
			Rect2(610, 525, 170, 20), Rect2(835, 475, 165, 20),
			Rect2(1030, 420, 155, 20), Rect2(1190, 470, 250, 22),
			# Seal dais and upper route above the gate.
			Rect2(1270, 365, 155, 18), Rect2(1450, 305, 155, 18),
			Rect2(1650, 245, 160, 18), Rect2(1830, 315, 155, 18),
			# Rejoin paths around a final guarded stair.
			Rect2(1690, 485, 185, 20), Rect2(1900, 450, 180, 20),
			Rect2(2110, 390, 210, 20), Rect2(780, 385, 125, 18),
			Rect2(1080, 315, 120, 18), Rect2(1980, 260, 130, 18),
			Rect2(660, 360, 140, 18), Rect2(1640, 175, 135, 18),
			# Courtyard recovery and a longer balcony bypass.
			Rect2(900, 400, 130, 18), Rect2(1860, 195, 140, 18),
			Rect2(2040, 195, 135, 18), Rect2(1480, 200, 128, 18),
		],
		"gate": Rect2(1570, 180, 40, 460),
		"switch_at": Vector2(1340, 470),
		"enemies": [
			{"type": "snake", "at": Vector2(400, 560), "patrol": 105.0},
			{"type": "snake", "at": Vector2(1170, 560), "patrol": 65.0},
			{"type": "goblinsmasher", "at": Vector2(1340, 420), "patrol": 52.0},
			{"type": "snake", "at": Vector2(1780, 450), "patrol": 58.0},
			{"type": "goblinsmasher", "at": Vector2(1920, 412), "patrol": 44.0},
		],
		"marks": [
			{"at": Vector2(630, 475), "text": "THE COURTYARD"},
			{"at": Vector2(1280, 315), "text": "TOUCH THE SEAL"},
			{"at": Vector2(1605, 255), "text": "GATE CLOSED"},
			{"at": Vector2(1850, 265), "text": "BRIDGE OR BALCONY"},
			{"at": Vector2(1865, 155), "text": "UPPER BYPASS"},
		],
		"mystery_blocks": [Vector2(710, 178), Vector2(1120, 132), Vector2(1695, 64), Vector2(2105, 78)],
		"beacons": [{"at": Vector2(875, 320), "label": "BALCONY CACHE", "kind": "secret"}, {"at": Vector2(2000, 190), "label": "UPPER BYPASS", "kind": "route"}],
	}
