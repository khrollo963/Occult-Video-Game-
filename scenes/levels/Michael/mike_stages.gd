extends RefCounted

## Authored courses for Mike's first Sephiroth, including Netzach's sky parkour.
## Each route keeps wide landings, readable gaps, and a separate optional line
## so the player can see the next jump instead of a pile of overlapping ledges.



static func collectible_plan() -> Array[Dictionary]:
	return [
		{"level": 1, "name": "Malkuth", "count": 3, "sword_start": 0},
		{"level": 2, "name": "Yesod", "count": 3, "sword_start": 3},
		{"level": 3, "name": "Hod", "count": 3, "sword_start": 6},
		{"level": 4, "name": "Netzach", "count": 3, "sword_start": 9},
		{"level": 5, "name": "Paroketh", "count": 3, "sword_start": 12},
		{"level": 6, "name": "Tiphereth", "count": 3, "sword_start": 15},
		{"level": 7, "name": "Gevurah", "count": 3, "sword_start": 18},
		{"level": 8, "name": "Chesed", "count": 3, "sword_start": 21},
		{"level": 9, "name": "Abyss", "count": 0, "sword_start": -1},
		{"level": 10, "name": "Binah", "count": 3, "sword_start": 24},
		{"level": 11, "name": "Chokmah", "count": 3, "sword_start": 27},
		{"level": 12, "name": "Keter", "count": 0, "sword_start": -1},
	]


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
		5:
			return _paroketh()
		6:
			return _tiphereth()
		7:
			return _geburah()
		9:
			return _abyss()
		_:
			return {}


static func _malkuth() -> Dictionary:
	# Earth course built around three hidden swords: a sealed root alcove,
	# a cache mystery block, and the goal sorcerer's drop. The winning line
	# still climbs right, turns left across the ridge, then chooses canopy or low road.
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
			# Hidden root alcove behind the ridge door.
			Rect2(40, 200, 130, 18),
			Rect2(40, 318, 130, 18),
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
			{"type": "sorcerer", "at": Vector2(700, 200), "patrol": 52.0},
			{"type": "earth_dragon", "at": Vector2(2042, 200), "patrol": 60.0},
			{"type": "earth_dragon", "at": Vector2(2485, 500), "patrol": 62.0},
			{"type": "sorcerer", "at": Vector2(2040, 530), "patrol": 58.0},
			{"type": "sorcerer", "at": Vector2(3620, 368), "patrol": 64.0, "drops_collectible": 2},
		],
		"hearts": [
			Vector2(180, 560),
			Vector2(1145, 376),
			Vector2(320, 168),
			Vector2(2042, 168),
			Vector2(2465, 468),
			Vector2(3120, 406),
		],
		"marks": [
			{"at": Vector2(660, 478), "text": "CLIMB RIGHT"},
			{"at": Vector2(660, 160), "text": "TURN LEFT  •  RIDGE"},
			{"at": Vector2(1540, 160), "text": "CANOPY RUN  •  RIGHT AGAIN"},
			{"at": Vector2(1540, 460), "text": "LOW ROAD  •  WIDE GAPS"},
			{"at": Vector2(2740, 308), "text": "DROP SHAFT"},
			{"at": Vector2(3280, 428), "text": "GOAL STAIR"},
			{"at": Vector2(48, 160), "text": "ROOT ALCOVE"},
			{"at": Vector2(176, 278), "text": "ROOT SHAFT"},
			{"at": Vector2(1088, 368), "text": "TERRACE LADDER"},
			{"at": Vector2(1688, 270), "text": "CANOPY SHAFT"},
			{"at": Vector2(250, 160), "text": "SECRET CACHE"},
		],
		"mystery_blocks": [Vector2(327, 76), Vector2(720, 76), Vector2(1600, 76), Vector2(2040, 76), Vector2(3755, 88)],
		"collectibles": [
			{"id": 0, "source": "door"},
			{"id": 1, "source": "mystery", "block_index": 0},
			{"id": 2, "source": "enemy"},
		],
		"hidden_doors": [
			{"at": Vector2(214, 168), "size": Vector2(28, 96), "collectible_id": 0},
		],
		"beacons": [
			{"at": Vector2(105, 168), "label": "ROOT ALCOVE", "kind": "secret"},
			{"at": Vector2(1600, 168), "label": "CANOPY RUN", "kind": "route"},
		],
		"ladders": [
			{"at": Vector2(172, 318), "height": 277.0, "style": 0},
			{"at": Vector2(52, 200), "height": 118.0, "style": 2},
			{"at": Vector2(1092, 408), "height": 122.0, "style": 1},
			{"at": Vector2(1672, 310), "height": 190.0, "style": 4},
			{"at": Vector2(2754, 348), "height": 247.0, "style": 6},
		],
	}


static func _yesod() -> Dictionary:
	# Lunar foundation: a wide moon court, chapel ladders, a seal contraption
	# for the hidden sword, and walkable temple walls. The first fight waits
	# past the opening so Mike is not jumped on spawn.
	return {
		"width": 3240.0,
		"death_y": 700.0,
		"spawn": Vector2(200, 560),
		"goal": Vector2(2960, 500),
		"floors": [
			Rect2(24, 595, 900, 48),
			Rect2(1360, 595, 400, 48),
			Rect2(2000, 595, 300, 48),
			Rect2(2560, 555, 640, 44),
		],
		"walls": [
			Rect2(2188, 248, 92, 392),
		],
		"platforms": [
			# Spacious court, then the first climb well clear of spawn.
			Rect2(980, 530, 190, 20),
			Rect2(1240, 470, 190, 20),
			# Moon chapel wing, reached by ladders rather than a spawn pile.
			Rect2(70, 430, 180, 20),
			Rect2(310, 430, 180, 20),
			Rect2(70, 320, 180, 20),
			Rect2(310, 320, 180, 20),
			Rect2(540, 320, 170, 20),
			# Moon-steps and dream balconies.
			Rect2(1500, 520, 180, 20),
			Rect2(1740, 450, 180, 20),
			Rect2(1500, 370, 180, 20),
			Rect2(1740, 300, 180, 20),
			Rect2(1940, 230, 180, 20),
			Rect2(1220, 340, 170, 20),
			Rect2(1980, 370, 160, 20),
			# Walkable seal-wall crown and the drop back to foundation.
			Rect2(2188, 228, 140, 20),
			Rect2(2380, 280, 180, 20),
			Rect2(2600, 360, 180, 20),
			Rect2(2380, 450, 180, 20),
			Rect2(2640, 500, 200, 22),
			Rect2(2896, 500, 220, 22),
			Rect2(2860, 380, 160, 20),
		],
		"enemies": [
			{"type": "ice_dragon", "at": Vector2(1100, 470), "patrol": 52.0, "speed": 88.0},
			{"type": "ice_dragon", "at": Vector2(1600, 370), "patrol": 48.0, "speed": 92.0},
			{"type": "sorcerer", "at": Vector2(1820, 300), "patrol": 46.0},
			{"type": "shadow_dragon", "at": Vector2(2020, 230), "patrol": 40.0, "speed": 96.0},
			{"type": "sorcerer", "at": Vector2(2460, 280), "patrol": 42.0},
			{"type": "shadow_dragon", "at": Vector2(2720, 470), "patrol": 46.0, "speed": 96.0, "drops_collectible": 5},
			{"type": "sorcerer", "at": Vector2(2940, 500), "patrol": 54.0},
		],
		"hearts": [
			Vector2(240, 560),
			Vector2(1100, 438),
			Vector2(1580, 338),
			Vector2(2020, 198),
			Vector2(2250, 196),
			Vector2(2460, 248),
			Vector2(2920, 468),
		],
		"marks": [
			{"at": Vector2(80, 548), "text": "LUNAR COURT"},
			{"at": Vector2(80, 388), "text": "MOON CHAPEL"},
			{"at": Vector2(540, 278), "text": "MOON CONTRAPTION"},
			{"at": Vector2(1000, 488), "text": "FIRST CROSSING"},
			{"at": Vector2(1500, 328), "text": "MOON-STEPS"},
			{"at": Vector2(1940, 188), "text": "SEALED BELOW  •  PASS ABOVE"},
			{"at": Vector2(2188, 188), "text": "WALK THE WALL"},
			{"at": Vector2(2380, 238), "text": "DROP TO THE FOUNDATION"},
			{"at": Vector2(2880, 458), "text": "GOAL TERRACE"},
		],
		"mystery_blocks": [
			Vector2(160, 188),
			Vector2(1280, 198),
			Vector2(1820, 168),
			Vector2(2920, 198),
		],
		"collectibles": [
			{"id": 3, "source": "door"},
			{"id": 4, "source": "world", "at": Vector2(2020, 198)},
			{"id": 5, "source": "enemy"},
		],
		"hidden_doors": [
			{"at": Vector2(160, 288), "size": Vector2(28, 96), "collectible_id": 3, "locked": true},
		],
		"collectible_switch_at": Vector2(620, 320),
		"beacons": [
			{"at": Vector2(160, 288), "label": "MOON CHAPEL", "kind": "secret"},
			{"at": Vector2(2250, 196), "label": "WALK THE WALL", "kind": "route"},
		],
		"ladders": [
			{"at": Vector2(160, 430), "height": 165.0, "style": 0},
			{"at": Vector2(220, 320), "height": 110.0, "style": 2},
			{"at": Vector2(400, 320), "height": 110.0, "style": 1},
			{"at": Vector2(620, 320), "height": 275.0, "style": 3},
			{"at": Vector2(1288, 340), "height": 130.0, "style": 4},
			{"at": Vector2(1828, 300), "height": 150.0, "style": 5},
			{"at": Vector2(2256, 228), "height": 367.0, "style": 6},
			{"at": Vector2(2468, 280), "height": 170.0, "style": 0},
			{"at": Vector2(2936, 380), "height": 175.0, "style": 2},
		],
	}


static func _hod() -> Dictionary:
	# Mercurial Hod: a wide splendour court with ladder shafts, a seal gate,
	# and a readable bridge-or-balcony split. The opening stays clear so Mike
	# can climb the scriptorium before the first fight.
	return {
		"width": 3360.0,
		"death_y": 700.0,
		"spawn": Vector2(180, 560),
		"goal": Vector2(3120, 398),
		"floors": [
			Rect2(24, 595, 900, 48),
			Rect2(1180, 595, 400, 48),
			Rect2(1960, 595, 400, 48),
			Rect2(2680, 555, 640, 44),
		],
		"platforms": [
			# Scriptorium wing, climbed by one clear shaft from the court.
			Rect2(250, 500, 170, 20),
			Rect2(40, 390, 210, 20),
			Rect2(310, 390, 170, 20),
			# Courtyard climb into the seal dais.
			Rect2(980, 520, 180, 20),
			Rect2(1240, 450, 190, 20),
			Rect2(1500, 380, 220, 22),
			# Overlook of names, reached in two ladder rises.
			Rect2(1280, 340, 170, 20),
			Rect2(1520, 260, 190, 20),
			Rect2(1560, 180, 220, 20),
			# After the gate: low bridge.
			Rect2(2140, 520, 190, 20),
			Rect2(2420, 470, 180, 20),
			# After the gate: high balcony and signal tower.
			Rect2(1900, 360, 190, 20),
			Rect2(2180, 280, 200, 20),
			Rect2(2460, 340, 180, 20),
			# Goal approach.
			Rect2(2760, 470, 190, 20),
			Rect2(3000, 430, 220, 20),
		],
		"gate": Rect2(1820, 180, 40, 460),
		"switch_at": Vector2(1600, 380),
		"ladders": [
			{"at": Vector2(140, 390), "height": 205.0, "style": 2},
			{"at": Vector2(1320, 450), "height": 145.0, "style": 1},
			{"at": Vector2(1540, 380), "height": 215.0, "style": 3},
			{"at": Vector2(1600, 260), "height": 120.0, "style": 4},
			{"at": Vector2(1660, 180), "height": 80.0, "style": 5},
			{"at": Vector2(1980, 360), "height": 235.0, "style": 6},
			{"at": Vector2(2260, 280), "height": 240.0, "style": 0},
			{"at": Vector2(3100, 430), "height": 125.0, "style": 2},
		],
		"enemies": [
			{"type": "fire_dragon", "at": Vector2(1280, 560), "patrol": 64.0},
			{"type": "lightning_dragon", "at": Vector2(1360, 450), "patrol": 48.0},
			{"type": "sorcerer", "at": Vector2(1360, 340), "patrol": 42.0},
			{"type": "fire_dragon", "at": Vector2(2140, 560), "patrol": 58.0},
			{"type": "sorcerer", "at": Vector2(2260, 280), "patrol": 44.0},
			{"type": "lightning_dragon", "at": Vector2(3100, 430), "patrol": 46.0, "drops_collectible": 8},
		],
		"marks": [
			{"at": Vector2(48, 548), "text": "SPLENDOUR COURT"},
			{"at": Vector2(48, 348), "text": "SCRIPTORIUM"},
			{"at": Vector2(1240, 408), "text": "COURTYARD LADDER"},
			{"at": Vector2(1500, 338), "text": "TOUCH THE SEAL"},
			{"at": Vector2(1560, 138), "text": "OVERLOOK OF NAMES"},
			{"at": Vector2(1900, 318), "text": "BRIDGE OR BALCONY"},
			{"at": Vector2(2180, 238), "text": "SIGNAL TOWER"},
			{"at": Vector2(2760, 428), "text": "GOAL TERRACE"},
		],
		"mystery_blocks": [
			Vector2(160, 160),
			Vector2(1320, 160),
			Vector2(2260, 140),
			Vector2(3080, 160),
		],
		"collectibles": [
			{"id": 6, "source": "door"},
			{"id": 7, "source": "world", "at": Vector2(1660, 148)},
			{"id": 8, "source": "enemy"},
		],
		"hidden_doors": [
			{"at": Vector2(214, 358), "size": Vector2(28, 96), "collectible_id": 6},
		],
		"hearts": [
			Vector2(220, 560),
			Vector2(160, 358),
			Vector2(1320, 418),
			Vector2(1600, 348),
			Vector2(1660, 148),
			Vector2(1980, 328),
			Vector2(2260, 248),
			Vector2(2500, 438),
			Vector2(3100, 398),
		],
		"beacons": [
			{"at": Vector2(214, 358), "label": "SCRIPTORIUM", "kind": "secret"},
			{"at": Vector2(1660, 140), "label": "OVERLOOK", "kind": "route"},
		],
	}


static func _netzach() -> Dictionary:
	# Queen of Heaven: an emerald sky parkour. Moving terraces ferry Mike
	# left-right and up-down. Three unique swords sit in the rose shrine,
	# on the high Venus perch, and with the verdant wyrm. The opening ?
	# block stays a power-up for the first fight.
	return {
		"width": 2920.0,
		"death_y": 700.0,
		"goal": Vector2(2720, 330),
		"floors": [
			Rect2(24, 595, 500, 48),
			Rect2(1040, 595, 300, 48),
			Rect2(1760, 595, 280, 48),
			Rect2(2360, 555, 520, 44),
		],
		"walls": [],
		"platforms": [
			# Rose shrine, kept off the opening fight.
			Rect2(40, 400, 140, 20),
			Rect2(250, 400, 140, 20),
			Rect2(40, 510, 140, 20),
			# Garden climb into the sky.
			Rect2(580, 530, 160, 20),
			Rect2(820, 470, 160, 20),
			Rect2(1060, 410, 160, 20),
			Rect2(1280, 500, 140, 20),
			# High road of Venus.
			Rect2(1360, 360, 150, 20),
			Rect2(1600, 300, 150, 20),
			Rect2(1680, 200, 180, 20),
			Rect2(1960, 250, 150, 20),
			Rect2(1920, 430, 140, 20),
			Rect2(2160, 430, 140, 20),
			Rect2(2220, 310, 150, 20),
			Rect2(2460, 250, 150, 20),
			Rect2(2660, 330, 200, 20),
		],
		"moving_platforms": [
			{"at": Vector2(1290, 450), "size": Vector2(140, 20), "axis": "horizontal", "distance": 58.0, "period": 3.2},
			{"at": Vector2(1555, 400), "size": Vector2(128, 20), "axis": "vertical", "distance": 78.0, "period": 3.6},
			{"at": Vector2(2165, 285), "size": Vector2(130, 20), "axis": "horizontal", "distance": 42.0, "period": 3.0, "phase": 0.8},
			{"at": Vector2(2418, 380), "size": Vector2(130, 20), "axis": "vertical", "distance": 70.0, "period": 3.5, "phase": 1.2},
		],
		"enemies": [
			{"type": "poison_dragon", "at": Vector2(900, 438), "patrol": 48.0},
			{"type": "poison_dragon", "at": Vector2(1180, 563), "patrol": 50.0},
			{"type": "poison_dragon", "at": Vector2(1675, 268), "patrol": 44.0},
			{"type": "verdant_dragon", "at": Vector2(2295, 278), "patrol": 48.0, "drops_collectible": 11},
			{"type": "sorcerer", "at": Vector2(2740, 298), "patrol": 40.0},
		],
		"marks": [
			{"at": Vector2(600, 488), "text": "QUEEN OF HEAVEN"},
			{"at": Vector2(48, 360), "text": "ROSE SHRINE"},
			{"at": Vector2(1240, 408), "text": "FIRST CROSSING"},
			{"at": Vector2(1500, 318), "text": "VENUS ASCENT"},
			{"at": Vector2(1680, 158), "text": "EMERALD PERCH"},
			{"at": Vector2(2660, 288), "text": "GOAL TERRACE"},
		],
		"mystery_blocks": [Vector2(320, 168), Vector2(900, 148), Vector2(1770, 128), Vector2(2740, 148)],
		"collectibles": [
			{"id": 9, "source": "door"},
			{"id": 10, "source": "world", "at": Vector2(1770, 168)},
			{"id": 11, "source": "enemy"},
		],
		"hidden_doors": [
			{"at": Vector2(214, 368), "size": Vector2(28, 96), "collectible_id": 9},
		],
		"hearts": [
			Vector2(200, 560),
			Vector2(900, 438),
			Vector2(1435, 328),
			Vector2(1990, 218),
			Vector2(2230, 398),
			Vector2(2720, 298),
		],
		"beacons": [
			{"at": Vector2(110, 368), "label": "ROSE SHRINE", "kind": "secret"},
			{"at": Vector2(1290, 400), "label": "SKY FERRY", "kind": "route"},
		],
	}


static func _paroketh() -> Dictionary:
	# Rough veil draft after Netzach. Three swords sit in a side chapel,
	# a high mystery cache, and the veil sorcerer's drop.
	return {
		"width": 2680.0,
		"death_y": 700.0,
		"goal": Vector2(2460, 338),
		"floors": [
			Rect2(24, 595, 430, 48),
			Rect2(980, 595, 280, 48),
			Rect2(1680, 595, 260, 48),
			Rect2(2140, 555, 500, 44),
		],
		"walls": [],
		"platforms": [
			Rect2(500, 528, 160, 20),
			Rect2(760, 468, 160, 20),
			Rect2(1040, 408, 170, 20),
			Rect2(1320, 338, 170, 20),
			Rect2(1600, 268, 180, 20),
			Rect2(1880, 338, 160, 20),
			Rect2(2140, 418, 160, 20),
			Rect2(2320, 338, 200, 20),
			Rect2(250, 400, 130, 18),
			Rect2(40, 400, 130, 18),
			Rect2(1480, 168, 150, 18),
		],
		"enemies": [
			{"type": "shadow_dragon", "at": Vector2(840, 436), "patrol": 48.0},
			{"type": "shadow_dragon", "at": Vector2(1680, 236), "patrol": 50.0},
			{"type": "sorcerer", "at": Vector2(1960, 306), "patrol": 40.0},
			{"type": "sorcerer", "at": Vector2(2380, 306), "patrol": 42.0, "drops_collectible": 14},
		],
		"hearts": [
			Vector2(180, 560),
			Vector2(840, 436),
			Vector2(1400, 306),
			Vector2(1960, 306),
			Vector2(2400, 306),
		],
		"marks": [
			{"at": Vector2(520, 478), "text": "VEIL APPROACH"},
			{"at": Vector2(1320, 288), "text": "PAROKETH DRAFT"},
			{"at": Vector2(48, 360), "text": "SIDE CHAPEL"},
			{"at": Vector2(2320, 288), "text": "GOAL TERRACE"},
		],
		"mystery_blocks": [Vector2(312, 248), Vector2(1555, 128), Vector2(2460, 148)],
		"collectibles": [
			{"id": 12, "source": "door"},
			{"id": 13, "source": "mystery", "block_index": 0},
			{"id": 14, "source": "enemy"},
		],
		"hidden_doors": [
			{"at": Vector2(214, 368), "size": Vector2(28, 96), "collectible_id": 12},
		],
		"beacons": [
			{"at": Vector2(105, 368), "label": "SIDE CHAPEL", "kind": "secret"},
			{"at": Vector2(1600, 228), "label": "VEIL CLIMB", "kind": "route"},
		],
	}


static func _tiphereth() -> Dictionary:
	# Beauty / the Sun: a long stairway to heaven. Mike starts in the solar
	# court and climbs six gold chapters of ladders, boosts, and fights.
	# Three swords sit in the shrine, on the sun perch, and with the mid-spire wyrm.
	return {
		"width": 1480.0,
		"height": 4320.0,
		"death_y": 4300.0,
		"spawn": Vector2(160, 4160),
		"goal": Vector2(1260, 168),
		"floors": [
			Rect2(24, 4200, 520, 48),
			Rect2(980, 4196, 440, 48),
			Rect2(1040, 220, 400, 44),
		],
		"walls": [],
		"platforms": [
			# Solar shrine, kept off the opening fight.
			Rect2(40, 4020, 330, 20),
			Rect2(40, 4120, 140, 20),
			# Court stair into the first shaft.
			Rect2(600, 4110, 160, 20),
			Rect2(820, 4010, 170, 20),
			Rect2(1060, 3910, 170, 20),
			# Ladder of Light and the first fight terraces.
			Rect2(1180, 3580, 200, 20),
			Rect2(900, 3480, 190, 20),
			Rect2(640, 3380, 190, 20),
			Rect2(200, 3480, 180, 20),
			Rect2(360, 3280, 180, 20),
			Rect2(600, 3180, 200, 20),
			# Solar lift and the first boost rise.
			Rect2(200, 2760, 160, 20),
			Rect2(880, 2860, 200, 20),
			Rect2(1140, 2760, 180, 20),
			# Second shaft, sun perch, and mid-spire fights.
			Rect2(1100, 2440, 210, 20),
			Rect2(820, 2340, 190, 20),
			Rect2(1280, 2260, 160, 20),
			Rect2(200, 2340, 180, 20),
			Rect2(540, 2240, 190, 20),
			Rect2(280, 2140, 180, 20),
			Rect2(520, 2040, 200, 20),
			# Second boost rise into the high road.
			Rect2(800, 1940, 200, 20),
			Rect2(1080, 1620, 200, 20),
			# Third shaft and tribulation.
			Rect2(1040, 1300, 210, 20),
			Rect2(760, 1200, 190, 20),
			Rect2(480, 1100, 180, 20),
			Rect2(200, 1200, 180, 20),
			Rect2(720, 1000, 200, 20),
			Rect2(980, 900, 190, 20),
			# Final boost and heaven stair.
			Rect2(700, 800, 190, 20),
			Rect2(980, 500, 200, 20),
			Rect2(1220, 360, 200, 20),
			Rect2(960, 310, 180, 20),
		],
		"moving_platforms": [
			{"at": Vector2(520, 2680), "size": Vector2(140, 20), "axis": "vertical", "distance": 88.0, "period": 3.5},
		],
		"ladders": [
			{"at": Vector2(205, 4020), "height": 180.0, "style": 1},
			{"at": Vector2(1288, 3580), "height": 330.0, "style": 0},
			{"at": Vector2(1288, 2440), "height": 320.0, "style": 2},
			{"at": Vector2(1248, 1300), "height": 320.0, "style": 3},
			{"at": Vector2(1200, 360), "height": 140.0, "style": 5},
			{"at": Vector2(1368, 2260), "height": 180.0, "style": 4},
		],
		"boost_pads": [
			{"at": Vector2(680, 3180), "force": -920.0},
			{"at": Vector2(900, 2340), "force": -940.0},
			{"at": Vector2(880, 1940), "force": -920.0},
			{"at": Vector2(780, 800), "force": -910.0},
		],
		"enemies": [
			{"type": "fire_dragon", "at": Vector2(300, 4200), "patrol": 78.0},
			{"type": "fire_dragon", "at": Vector2(980, 3480), "patrol": 50.0},
			{"type": "sorcerer", "at": Vector2(680, 3180), "patrol": 46.0},
			{"type": "fire_dragon", "at": Vector2(900, 2340), "patrol": 48.0},
			{"type": "lightning_dragon", "at": Vector2(1180, 2440), "patrol": 48.0, "drops_collectible": 17},
			{"type": "sorcerer", "at": Vector2(600, 2040), "patrol": 44.0},
			{"type": "fire_dragon", "at": Vector2(800, 1000), "patrol": 50.0},
			{"type": "lightning_dragon", "at": Vector2(1060, 900), "patrol": 46.0},
			{"type": "sorcerer", "at": Vector2(1200, 220), "patrol": 42.0},
		],
		"hearts": [
			Vector2(180, 4160),
			Vector2(900, 3978),
			Vector2(1260, 3548),
			Vector2(680, 3148),
			Vector2(960, 2828),
			Vector2(1180, 2408),
			Vector2(1340, 2228),
			Vector2(600, 2008),
			Vector2(1160, 1588),
			Vector2(1120, 1268),
			Vector2(800, 968),
			Vector2(1060, 468),
			Vector2(1240, 188),
		],
		"marks": [
			{"at": Vector2(48, 4148), "text": "SOLAR COURT"},
			{"at": Vector2(48, 3978), "text": "SHRINE LADDER"},
			{"at": Vector2(1060, 3868), "text": "LADDER OF LIGHT"},
			{"at": Vector2(620, 3138), "text": "SOLAR BOOST"},
			{"at": Vector2(220, 2718), "text": "SOLAR LIFT"},
			{"at": Vector2(1280, 2218), "text": "SUN PERCH"},
			{"at": Vector2(820, 1898), "text": "HIGH ROAD"},
			{"at": Vector2(1040, 1258), "text": "THIRD SHAFT"},
			{"at": Vector2(720, 958), "text": "TRIBULATION"},
			{"at": Vector2(1080, 178), "text": "STAIRWAY TO HEAVEN"},
		],
		"mystery_blocks": [
			Vector2(320, 4066),
			Vector2(680, 3046),
			Vector2(900, 1806),
			Vector2(1120, 1166),
			Vector2(1200, 86),
		],
		"collectibles": [
			{"id": 15, "source": "door"},
			{"id": 16, "source": "world", "at": Vector2(1340, 2228)},
			{"id": 17, "source": "enemy"},
		],
		"hidden_doors": [
			{"at": Vector2(214, 3988), "size": Vector2(28, 96), "collectible_id": 15},
		],
		"beacons": [
			{"at": Vector2(110, 3988), "label": "SOLAR SHRINE", "kind": "secret"},
			{"at": Vector2(1340, 2220), "label": "SUN PERCH", "kind": "route"},
		],
	}


static func _geburah() -> Dictionary:
	# Mars / Strength: a crimson war road. Mike enters under Eternal Justice,
	# climbs the scarlet bastions, and takes swords from the shrine, the Mars
	# perch, and the consuming wyrm. The opening court stays clear of enemies.
	return {
		"width": 3840.0,
		"height": 1080.0,
		"death_y": 1060.0,
		"spawn": Vector2(160, 940),
		"goal": Vector2(3620, 268),
		"floors": [
			Rect2(24, 980, 860, 48),
			Rect2(1120, 980, 380, 48),
			Rect2(1760, 980, 420, 48),
			Rect2(2460, 980, 360, 48),
			Rect2(3280, 560, 520, 44),
		],
		"walls": [],
		"platforms": [
			# Crimson shrine, kept off the first fight.
			Rect2(40, 880, 200, 20),
			Rect2(40, 760, 190, 20),
			Rect2(300, 800, 170, 20),
			# First crossing into the war road.
			Rect2(900, 900, 170, 20),
			Rect2(1140, 800, 180, 20),
			Rect2(1400, 700, 190, 20),
			# High scarlet road and the Mars perch.
			Rect2(1660, 600, 200, 20),
			Rect2(1940, 500, 200, 20),
			Rect2(2220, 400, 200, 20),
			Rect2(2500, 500, 180, 20),
			# Low combat road under the bastion.
			Rect2(1520, 900, 170, 20),
			Rect2(1780, 820, 190, 20),
			Rect2(2060, 900, 170, 20),
			Rect2(2320, 820, 180, 20),
			# Second climb into the goal dais.
			Rect2(2720, 900, 180, 20),
			Rect2(2980, 800, 180, 20),
			Rect2(3240, 700, 190, 20),
			Rect2(3500, 680, 180, 20),
			Rect2(3000, 400, 180, 20),
			Rect2(3280, 460, 200, 20),
			Rect2(3260, 300, 170, 20),
			Rect2(3480, 300, 220, 20),
		],
		"moving_platforms": [
			{"at": Vector2(2860, 640), "size": Vector2(140, 20), "axis": "vertical", "distance": 72.0, "period": 3.4},
		],
		"ladders": [
			{"at": Vector2(120, 760), "height": 220.0, "style": 1},
			{"at": Vector2(1760, 600), "height": 380.0, "style": 0},
			{"at": Vector2(2320, 400), "height": 420.0, "style": 2},
			{"at": Vector2(3380, 560), "height": 140.0, "style": 3},
			{"at": Vector2(3560, 300), "height": 260.0, "style": 4},
		],
		"boost_pads": [
			{"at": Vector2(1480, 700), "force": -900.0},
			{"at": Vector2(3060, 800), "force": -920.0},
		],
		"enemies": [
			{"type": "fire_dragon", "at": Vector2(1260, 980), "patrol": 70.0},
			{"type": "fire_dragon", "at": Vector2(1480, 700), "patrol": 48.0},
			{"type": "sorcerer", "at": Vector2(1760, 600), "patrol": 46.0},
			{"type": "fire_dragon", "at": Vector2(1960, 980), "patrol": 62.0},
			{"type": "lightning_dragon", "at": Vector2(2320, 400), "patrol": 48.0, "drops_collectible": 20},
			{"type": "sorcerer", "at": Vector2(2140, 900), "patrol": 44.0},
			{"type": "fire_dragon", "at": Vector2(2620, 980), "patrol": 52.0},
			{"type": "lightning_dragon", "at": Vector2(3080, 800), "patrol": 46.0},
			{"type": "sorcerer", "at": Vector2(3560, 560), "patrol": 42.0},
		],
		"hearts": [
			Vector2(180, 940),
			Vector2(360, 768),
			Vector2(1220, 768),
			Vector2(1760, 568),
			Vector2(2040, 468),
			Vector2(2320, 368),
			Vector2(1960, 940),
			Vector2(2620, 940),
			Vector2(3080, 768),
			Vector2(3380, 528),
			Vector2(3580, 268),
		],
		"marks": [
			{"at": Vector2(48, 928), "text": "MARS COURT"},
			{"at": Vector2(48, 718), "text": "CRIMSON SHRINE"},
			{"at": Vector2(1140, 758), "text": "WAR ROAD"},
			{"at": Vector2(1660, 558), "text": "SCARLET BASTION"},
			{"at": Vector2(2220, 358), "text": "MARS PERCH"},
			{"at": Vector2(1780, 778), "text": "LOW COMBAT ROAD"},
			{"at": Vector2(2980, 758), "text": "CONSUMING RISE"},
			{"at": Vector2(3280, 518), "text": "GOAL DAIS"},
		],
		"mystery_blocks": [
			Vector2(140, 620),
			Vector2(1480, 560),
			Vector2(2320, 260),
			Vector2(3580, 160),
		],
		"collectibles": [
			{"id": 18, "source": "door"},
			{"id": 19, "source": "world", "at": Vector2(2320, 368)},
			{"id": 20, "source": "enemy"},
		],
		"hidden_doors": [
			{"at": Vector2(120, 728), "size": Vector2(28, 96), "collectible_id": 18},
		],
		"beacons": [
			{"at": Vector2(120, 728), "label": "CRIMSON SHRINE", "kind": "secret"},
			{"at": Vector2(2320, 360), "label": "MARS PERCH", "kind": "route"},
		],
	}


static func _abyss() -> Dictionary:
	# Placeholder after Chesed. No hidden swords; the huge scaffold comes later.
	return {
		"width": 2400.0,
		"death_y": 700.0,
		"goal": Vector2(2140, 500),
		"floors": [
			Rect2(24, 595, 520, 48),
			Rect2(860, 595, 280, 48),
			Rect2(1480, 595, 280, 48),
			Rect2(1960, 555, 400, 44),
		],
		"walls": [],
		"platforms": [
			Rect2(560, 520, 170, 20),
			Rect2(860, 450, 170, 20),
			Rect2(1160, 520, 170, 20),
			Rect2(1480, 450, 170, 20),
			Rect2(1780, 520, 170, 20),
		],
		"enemies": [
			{"type": "shadow_dragon", "at": Vector2(940, 418), "patrol": 48.0},
			{"type": "sorcerer", "at": Vector2(1560, 418), "patrol": 40.0},
		],
		"hearts": [
			Vector2(200, 560),
			Vector2(940, 418),
			Vector2(1560, 418),
			Vector2(2100, 520),
		],
		"marks": [
			{"at": Vector2(80, 540), "text": "ABYSS DRAFT  •  NO SWORDS"},
			{"at": Vector2(1960, 500), "text": "GOAL"},
		],
		"mystery_blocks": [],
		"collectibles": [],
		"beacons": [
			{"at": Vector2(1200, 400), "label": "ABYSS", "kind": "route"},
		],
	}
