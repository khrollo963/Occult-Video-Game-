
extends Node

## Procedural SFX/music scaffold. Set to true when real audio assets are wired up.
const AUDIO_ENABLED := true

const SFX := {
	"ui_click": {"freq": 880.0, "duration": 0.06, "volume": -8.0},
	"jump": {"freq": 520.0, "duration": 0.08, "volume": -10.0},
	"hit": {"freq": 180.0, "duration": 0.12, "volume": -6.0},
	"pickup": {"freq": 660.0, "duration": 0.1, "volume": -8.0},
	"death": {"freq": 120.0, "duration": 0.35, "volume": -4.0},
	"level_complete": {"freq": 740.0, "duration": 0.25, "volume": -6.0},
	"new_high_score": {"freq": 990.0, "duration": 0.3, "volume": -5.0},
}

var _music_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0


func _ready() -> void:
	_setup_buses()

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	_music_player.volume_db = -14.0
	add_child(_music_player)

	for i in 4:
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_players.append(player)

	if not AUDIO_ENABLED:
		return

	var bus: Node = get_node("/root/EventBus")
	bus.player_damaged.connect(_on_player_damaged)
	bus.collectible_picked.connect(_on_collectible_picked)
	bus.enemy_killed.connect(_on_enemy_killed)
	bus.new_high_score.connect(_on_new_high_score)

	if GameManager.has_signal("run_ended"):
		GameManager.run_ended.connect(_on_run_ended)


func _on_player_damaged(_amount: int) -> void:
	play_sfx("hit")


func _on_collectible_picked(_value: int) -> void:
	play_sfx("pickup")


func _on_enemy_killed() -> void:
	play_sfx("hit")


func _on_new_high_score(_game_id: String, _score: int) -> void:
	play_sfx("new_high_score")


func _on_run_ended(_game_id: String, _score: int) -> void:
	duck_music()


func _setup_buses() -> void:
	if AudioServer.get_bus_index("Music") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, "Music")

	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, "SFX")

	if AudioServer.get_bus_index("UI") == -1:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, "UI")

	var music_idx := AudioServer.get_bus_index("Music")
	var sfx_idx := AudioServer.get_bus_index("SFX")
	var ui_idx := AudioServer.get_bus_index("UI")

	if music_idx >= 0:
		AudioServer.set_bus_send(music_idx, "Master")

	if sfx_idx >= 0:
		AudioServer.set_bus_send(sfx_idx, "Master")

	if ui_idx >= 0:
		AudioServer.set_bus_send(ui_idx, "Master")


func play_sfx(id: String) -> void:
	if not AUDIO_ENABLED:
		return
	if not SFX.has(id):
		return

	var spec: Dictionary = SFX[id]
	var stream := _make_tone(spec.freq, spec.duration)
	var player := _sfx_players[_sfx_index]

	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = stream
	player.volume_db = spec.volume
	player.pitch_scale = randf_range(0.95, 1.05)
	player.play()


func play_ui_click() -> void:
	play_sfx("ui_click")


func play_music(_track_id: String = "menu") -> void:
	if not AUDIO_ENABLED:
		return

	if _music_player == null:
		return

	if _music_player.playing:
		return

	var music: AudioStreamOggVorbis = preload("res://audio/1. Into The Spaceship.ogg")
	music.loop = true
	_music_player.stream = music
	_music_player.play()


func duck_music() -> void:
	if _music_player == null:
		return
	if not AUDIO_ENABLED:
		return

	var tween := create_tween()
	tween.tween_property(_music_player, "volume_db", -22.0, 0.15)
	tween.tween_property(_music_player, "volume_db", -14.0, 0.4)


func _make_tone(freq: float, duration: float, loop := false) -> AudioStreamWAV:
	var sample_rate := 22050
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count)

	for i in sample_count:
		var t := float(i) / float(sample_rate)
		var envelope := 1.0 - (float(i) / float(sample_count))
		var sample := sin(TAU * freq * t) * envelope
		data[i] = int(clampi(int(sample * 127.0) + 128, 0, 255))

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED

	return stream
