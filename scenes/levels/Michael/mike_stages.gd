extends RefCounted

## Authored courses for Mike's first four Sephiroth.
## Each route keeps wide landings, readable gaps, and a separate optional line
## so the player can see the next jump instead of a pile of overlapping ledges.



static func course_for(level: int) -> Dictionary:
	match level:
		1:
			return _malkuth()
		2:
			return _yesod()
		3:
			return _hod()
		4:
			return _netzach()
		_:
			return {}


static func _malkuth() -> Dictionary:
	# A winding earth course with wide gaps and clear headroom. Mike climbs
	# right, turns left across the ridge, then takes the canopy or the low road.
	return {
		"width": 3900.0,
		"death_y": 700.0,
		"goal": Vector2(3720, 268),
		"floors": [
			Rect2(24, 595, 512, 48),
			Rect2(1968, 595, 364, 48),
			Rect2(2748, 595, 324, 48),
			Rect2(3528, 555, 348, 44),
		],
		"walls": [],
		"platforms": [
			# Opening climb, right and up from the start floor.
			Rect2(640, 518, 170, 20),
			Rect2(1060, 408, 210, 20),
			Rect2(1520, 310, 165, 18),
			# Ridge reverse: the high road turns left.
			Rect2(1080, 220, 160, 18),
			Rect2(640, 200, 160, 18),
			Rect2(250, 200, 155, 18),
			# Canopy run back to the right, kept well below the mystery blocks.
			Rect2(1520, 200, 160, 18),
			Rect2(1940, 200, 205, 18),
			Rect2(2380, 248, 160, 18),
			# Drop shaft down and right into the basin.
			Rect2(2740, 348, 160, 18),
			Rect2(3040, 438, 165, 20),
			# Low recovery road with wide landings.
			Rect2(1080, 530, 170, 20),
			Rect2(1520, 500, 165, 20),
			Rect2(1960, 530, 165, 20),
			Rect2(2380, 500, 210, 20),
			Rect2(2820, 530, 165, 20),
			# Goal stair.
			Rect2(3280, 468, 165, 20),
			Rect2(3540, 368, 160, 20),
			Rect2(3660, 268, 190, 20),
		],
		"enemies": [
			{"type": "earth_dragon", "at": Vector2(1165, 408), "patrol": 62.0},
			{"type": "earth_dragon", "at": Vector2(2042, 200), "patrol": 60.0},
			{"type": "earth_dragon", "at": Vector2(2485, 500), "patrol": 62.0},
			{"type": "sorcerer", "at": Vector2(3620, 368), "patrol": 64.0},
		],
		"hearts": [
			Vector2(1160, 488),
			Vector2(1600, 380),
			Vector2(327, 168),
			Vector2(2040, 168),
			Vector2(2820, 316),
			Vector2(3120, 406),
		],
		"marks": [
			{"at": Vector2(660, 478), "text": "CLIMB RIGHT"},
			{"at": Vector2(660, 160), "text": "TURN LEFT  •  RIDGE"},
			{"at": Vector2(1540, 160), "text": "CANOPY RUN  •  RIGHT AGAIN"},
			{"at": Vector2(1540, 460), "text": "LOW ROAD  •  WIDE GAPS"},
			{"at": Vector2(2740, 308), "text": "DROP SHAFT"},
			{"at": Vector2(3280, 428), "text": "GOAL STAIR"},
			{"at": Vector2(250, 160), "text": "SECRET CACHE"},
		],
		"mystery_blocks": [Vector2(327, 68), Vector2(720, 64), Vector2(1600, 64), Vector2(2040, 68), Vector2(3755, 78)],
		"beacons": [
			{"at": Vector2(327, 168), "label": "SECRET CACHE", "kind": "secret"},
			{"at": Vector2(1600, 168), "label": "CANOPY RUN", "kind": "route"},
		],
	}


static func _yesod() -> Dictionary:
	# A moonlit undercroft feeds a seal wall that cannot be walked through.
	# The intended route still climbs the moon-steps, crosses above the seal,
	# then drops onto the foundation terrace that holds the goal.
	return {
		"width": 2780.0,
		"death_y": 700.0,
		"goal": Vector2(2580, 515),
		"floors": [
			Rect2(24, 595, 462, 48),
			Rect2(1168, 595, 304, 48),
			Rect2(2304, 555, 452, 44),
		],
		"walls": [Rect2(1868, 150, 46, 490)],
		"platforms": [
			# Undercroft: staggered landings over the basin.
			Rect2(520, 528, 180, 20),
			Rect2(780, 462, 160, 20),
			Rect2(1020, 528, 175, 20),
			# Moon-steps zigzag left of the seal, then a wide crossing.
			Rect2(1288, 448, 170, 18),
			Rect2(1478, 358, 155, 18),
			Rect2(1360, 268, 160, 18),
			Rect2(1568, 188, 165, 18),
			Rect2(1748, 108, 220, 18),
			# Drop route with mixed widths back to the foundation.
			Rect2(2020, 198, 160, 18),
			Rect2(2200, 288, 155, 18),
			Rect2(2088, 378, 170, 18),
			Rect2(2320, 458, 175, 20),
			Rect2(2500, 515, 210, 20),
			# Optional ledges kept off the winning jump line.
			Rect2(300, 400, 130, 18),
			Rect2(860, 330, 145, 18),
			Rect2(1140, 248, 140, 18),
			Rect2(1688, 300, 130, 18),
			Rect2(1960, 330, 125, 18),
		],
		"enemies": [
			{"type": "ice_dragon", "at": Vector2(260, 595), "patrol": 88.0, "speed": 96.0},
			{"type": "ice_dragon", "at": Vector2(860, 462), "patrol": 42.0, "speed": 100.0},
			{"type": "shadow_dragon", "at": Vector2(1555, 358), "patrol": 40.0, "speed": 104.0},
			{"type": "sorcerer", "at": Vector2(2100, 198), "patrol": 36.0},
			{"type": "shadow_dragon", "at": Vector2(2173, 378), "patrol": 42.0, "speed": 104.0},
		],
		"hearts": [
			Vector2(610, 496),
			Vector2(860, 430),
			Vector2(1440, 416),
			Vector2(1858, 76),
			Vector2(2100, 166),
			Vector2(2410, 426),
		],
		"marks": [
			{"at": Vector2(540, 478), "text": "THE UNDERCROFT"},
			{"at": Vector2(1300, 398), "text": "MOON-STEPS"},
			{"at": Vector2(1760, 68), "text": "SEALED BELOW  •  PASS ABOVE"},
			{"at": Vector2(2030, 158), "text": "DROP TO THE FOUNDATION"},
			{"at": Vector2(2500, 465), "text": "GOAL TERRACE"},
			{"at": Vector2(300, 360), "text": "HIDDEN LEDGE"},
		],
		"mystery_blocks": [Vector2(365, 210), Vector2(932, 168), Vector2(1648, 64), Vector2(2100, 64)],
		"beacons": [
			{"at": Vector2(365, 360), "label": "HIDDEN LEDGE", "kind": "secret"},
			{"at": Vector2(1858, 68), "label": "ABOVE THE SEAL", "kind": "route"},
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
			Rect2(48, 595, 444, 48),
			Rect2(1088, 595, 304, 48),
			Rect2(1668, 595, 244, 48),
			Rect2(2048, 555, 364, 44),
		],
		"platforms": [
			# Courtyard approach, one step at a time.
			Rect2(560, 528, 160, 20),
			Rect2(820, 478, 160, 20),
			Rect2(1040, 428, 150, 20),
			# Seal dais and the climb to the gate overlook.
			Rect2(1280, 470, 240, 22),
			Rect2(1300, 360, 150, 18),
			Rect2(1400, 268, 145, 18),
			Rect2(1500, 148, 210, 18),
			# Lower bridge after the gate.
			Rect2(1680, 500, 160, 20),
			Rect2(1900, 455, 155, 20),
			Rect2(2100, 390, 200, 20),
			# High balcony bypass.
			Rect2(1700, 320, 145, 18),
			Rect2(1920, 250, 145, 18),
			Rect2(2140, 300, 140, 18),
			# Cache perches under the high mystery blocks.
			Rect2(640, 300, 125, 18),
			Rect2(1060, 250, 125, 18),
		],
		"gate": Rect2(1570, 180, 40, 460),
		"switch_at": Vector2(1400, 470),
		"enemies": [
			{"type": "fire_dragon", "at": Vector2(280, 560), "patrol": 90.0},
			{"type": "lightning_dragon", "at": Vector2(1180, 560), "patrol": 55.0},
			{"type": "sorcerer", "at": Vector2(1380, 438), "patrol": 48.0},
			{"type": "fire_dragon", "at": Vector2(1760, 468), "patrol": 48.0},
			{"type": "lightning_dragon", "at": Vector2(1980, 423), "patrol": 40.0},
		],
		"marks": [
			{"at": Vector2(580, 478), "text": "THE COURTYARD"},
			{"at": Vector2(1300, 420), "text": "TOUCH THE SEAL"},
			{"at": Vector2(1510, 108), "text": "GATE CLOSED"},
			{"at": Vector2(1700, 410), "text": "BRIDGE OR BALCONY"},
			{"at": Vector2(1920, 210), "text": "UPPER BYPASS"},
		],
		"mystery_blocks": [Vector2(702, 178), Vector2(1122, 132), Vector2(1760, 72), Vector2(2210, 88)],
		"beacons": [
			{"at": Vector2(702, 260), "label": "BALCONY CACHE", "kind": "secret"},
			{"at": Vector2(1990, 210), "label": "UPPER BYPASS", "kind": "route"},
		],
	}


static func _netzach() -> Dictionary:
	# Endurance is a longer green ascent: a low vine road, a high canopy road,
	# then a guarded terrace where the verdant dragon circles the goal.
	return {
		"width": 2780.0,
		"death_y": 700.0,
		"goal": Vector2(2520, 338),
		"floors": [
			Rect2(24, 595, 412, 48),
			Rect2(1168, 595, 264, 48),
			Rect2(1748, 595, 244, 48),
			Rect2(2268, 555, 464, 44),
		],
		"walls": [],
		"platforms": [
			Rect2(500, 528, 160, 20),
			Rect2(780, 488, 160, 20),
			Rect2(1040, 528, 150, 20),
			Rect2(1500, 512, 160, 20),
			Rect2(2040, 498, 155, 20),
			Rect2(470, 392, 130, 18),
			Rect2(760, 308, 130, 18),
			Rect2(1060, 232, 130, 18),
			Rect2(1360, 308, 130, 18),
			Rect2(1660, 232, 130, 18),
			Rect2(1960, 318, 140, 18),
			Rect2(2300, 488, 155, 20),
			Rect2(2400, 412, 150, 20),
			Rect2(2460, 338, 200, 20),
			Rect2(250, 310, 125, 18),
			Rect2(1520, 200, 125, 18),
		],
		"enemies": [
			{"type": "poison_dragon", "at": Vector2(820, 456), "patrol": 48.0},
			{"type": "poison_dragon", "at": Vector2(1560, 480), "patrol": 48.0},
			{"type": "verdant_dragon", "at": Vector2(1120, 200), "patrol": 70.0},
			{"type": "sorcerer", "at": Vector2(2360, 436), "patrol": 40.0},
		],
		"marks": [
			{"at": Vector2(520, 478), "text": "VINE ROAD"},
			{"at": Vector2(770, 258), "text": "CANOPY ROAD"},
			{"at": Vector2(1360, 258), "text": "ENDURANCE CLIMB"},
			{"at": Vector2(2300, 418), "text": "BOTH ROADS REJOIN"},
			{"at": Vector2(2460, 288), "text": "GOAL TERRACE"},
			{"at": Vector2(250, 270), "text": "SECRET CACHE"},
		],
		"mystery_blocks": [Vector2(312, 168), Vector2(825, 148), Vector2(1582, 72), Vector2(2520, 148)],
		"beacons": [
			{"at": Vector2(312, 270), "label": "SECRET CACHE", "kind": "secret"},
			{"at": Vector2(1125, 182), "label": "CANOPY", "kind": "route"},
		],
	}
