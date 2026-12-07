extends Node

const NAMES := ["shot", "hit", "player_hurt", "enemy_down", "dash", "dash_ready", "echo", "coin", "coin_bonus", "item_pickup", "heal", "bomb", "shield", "overdrive", "ui_click", "purchase", "error", "boss_alert", "stage_clear", "defeat", "victory", "frost_warning"]
const VOICE_NAMES := ["voice_andrezam", "voice_m8", "voice_zeka"]
const WEAPON_AUDIO := {
	"original": {"pitch": 1.00, "vol": 0.0, "spacing": 65},
	"melee": {"pitch": 0.62, "vol": 2.5, "spacing": 90},
	"shotgun": {"pitch": 0.68, "vol": 3.0, "spacing": 80},
	"rifle": {"pitch": 0.84, "vol": 1.5, "spacing": 75},
	"smg": {"pitch": 1.32, "vol": -1.5, "spacing": 45},
	"machinegun": {"pitch": 0.92, "vol": 0.5, "spacing": 50},
	"berserk": {"pitch": 1.18, "vol": 1.0, "spacing": 55},
}
var streams: Dictionary = {}
var voice_streams: Dictionary = {}
var voices: Array[AudioStreamPlayer] = []
var last_played: Dictionary = {}
var enabled := true
var game: Node2D
var _audio_rng := RandomNumberGenerator.new()
var last_voice_pitch := 1.0
var _music_tweens: Dictionary = {}
const DEATH_STREAM = preload("res://assets/audio/menu/processed/morte1.mp3")
var death_voice: AudioStreamPlayer
const ALARM_STREAM = preload("res://assets/audio/menu/processed/alarme.wav")
const TRANSPORT_STREAMS = {"rover":preload("res://assets/audio/sfx/rover_engine.wav"),"rocket":preload("res://assets/audio/sfx/rocket_engine.wav")}
var alarm_voice: AudioStreamPlayer
var travel_voice: AudioStreamPlayer

func _ready() -> void:
	_audio_rng.randomize()
	alarm_voice = AudioStreamPlayer.new()
	var alarm: AudioStreamWAV = ALARM_STREAM.duplicate()
	alarm.loop_mode = AudioStreamWAV.LOOP_FORWARD
	alarm.loop_begin = 0
	alarm.loop_end = roundi(alarm.get_length()*alarm.mix_rate)
	alarm_voice.stream = alarm
	alarm_voice.bus = &"SFX"
	add_child(alarm_voice)
	travel_voice = AudioStreamPlayer.new()
	travel_voice.bus = &"SFX"
	travel_voice.volume_db = -9
	add_child(travel_voice)
	death_voice = AudioStreamPlayer.new()
	death_voice.stream = DEATH_STREAM.duplicate()
	death_voice.stream.loop = false
	death_voice.bus = &"SFX"
	death_voice.volume_db = -7
	add_child(death_voice)
	for name: String in NAMES:
		streams[name] = load("res://assets/audio/sfx/" + name + ".wav")
	for v_name: String in VOICE_NAMES:
		voice_streams[v_name] = load("res://assets/audio/sfx/" + v_name + ".wav")
	for index in 10:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -10
		add_child(voice)
		voices.append(voice)

func prepare_music_stream(stream: AudioStream, looping: bool) -> AudioStream:
	var copy: AudioStream = stream.duplicate()
	if copy is AudioStreamOggVorbis:
		copy.loop = looping
	elif copy is AudioStreamWAV:
		copy.loop_mode = AudioStreamWAV.LOOP_FORWARD if looping else AudioStreamWAV.LOOP_DISABLED
		if looping:
			copy.loop_begin = 0
			copy.loop_end = int(round(copy.get_length() * copy.mix_rate))
	return copy

func fade_in_music(player: AudioStreamPlayer, target_db: float, duration: float = 0.45) -> void:
	if not is_instance_valid(player):
		return
	var id := player.get_instance_id()
	var prev: Tween = _music_tweens.get(id, null)
	if is_instance_valid(prev):
		prev.kill()
	_music_tweens.erase(id)
	if not enabled or (is_instance_valid(game) and game.smoke_mode):
		player.volume_db = -80.0
		return
	player.volume_db = maxf(-42.0, target_db - 22.0)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(player, "volume_db", target_db, maxf(0.05, duration))
	_music_tweens[id] = tw

func play_weapon_shot(weapon_id: String, at: Vector2 = Vector2.INF, spin_ratio: float = 0.0) -> bool:
	var spec: Dictionary = WEAPON_AUDIO.get(weapon_id, WEAPON_AUDIO["original"])
	var base_pitch: float = float(spec.pitch) + (clampf(spin_ratio, 0.0, 1.0) * 0.16 if weapon_id == "machinegun" else 0.0)
	var jittered_pitch: float = base_pitch * _audio_rng.randf_range(0.96, 1.04)
	return play_event("shot", at, jittered_pitch, float(spec.vol), int(spec.spacing))

func play_event(event: String, at: Vector2 = Vector2.INF, pitch_scale: float = 1.0, volume_offset: float = 0.0, custom_spacing: int = -1) -> bool:
	var clip: AudioStream = streams.get(event, voice_streams.get(event, null))
	if not enabled or clip == null:
		return false
	if at.is_finite() and is_instance_valid(game):
		var center: Vector2 = game.get_node("Camera2D").get_screen_center_position()
		if not Rect2(center - Vector2(768, 552), Vector2(1536, 1104)).has_point(at):
			return false
	var now := Time.get_ticks_msec()
	var spacing := custom_spacing if custom_spacing >= 0 else (70 if event in ["shot", "hit", "enemy_down", "coin", "coin_bonus"] else 120)
	if now - int(last_played.get(event, -10000)) < spacing:
		return false
	var important := event in ["player_hurt", "boss_alert", "frost_warning", "defeat", "victory"]
	var selected: AudioStreamPlayer
	for index in range(0 if important else 2, 2 if important else voices.size()):
		if not voices[index].playing:
			selected = voices[index]
			break
	if selected == null:
		if not important:
			return false
		selected = voices[0]
	var base_vol := -7.0 if important else (-16.0 if event in ["shot", "coin", "coin_bonus", "hit", "enemy_down"] else -10.0)
	var final_pitch := pitch_scale
	if event in ["hit", "enemy_down", "coin", "coin_bonus"] or event.begins_with("voice_") or (event == "shot" and is_equal_approx(pitch_scale, 1.0)):
		final_pitch = pitch_scale * _audio_rng.randf_range(0.95, 1.05)
	selected.volume_db = base_vol + volume_offset
	selected.pitch_scale = final_pitch
	selected.bus = &"UI" if (event in ["ui_click", "purchase", "error"] or event.begins_with("voice_")) else &"SFX"
	selected.stream = clip
	selected.play()
	last_voice_pitch = final_pitch
	last_played[event] = now
	return true

func play_death() -> bool:
	if not enabled: return false
	for voice in voices: voice.stop()
	stop_alarm()
	travel_voice.stop()
	death_voice.stop()
	death_voice.play()
	return true

func stop_alarm() -> void:
	alarm_voice.stop()
	alarm_voice.stream_paused = false

func play_transport(kind: String) -> bool:
	travel_voice.stop()
	if not enabled or not TRANSPORT_STREAMS.has(kind): return false
	travel_voice.stream = TRANSPORT_STREAMS[kind]
	travel_voice.pitch_scale = 1.0
	travel_voice.play()
	return true

func _process(_delta: float) -> void:
	sync_state()

func sync_state() -> void:
	if not is_instance_valid(game): return
	if not enabled:
		stop_alarm()
		travel_voice.stop()
		return
	if game.state == "cleared":
		var urgency: float = clampf(1.0-game.collection_left/game.COLLECTION_DURATION,0,1)
		alarm_voice.stream_paused = false
		alarm_voice.pitch_scale = lerpf(0.85,1.65,pow(urgency,1.3))
		alarm_voice.volume_db = lerpf(-20,-6,urgency)
		if not alarm_voice.playing: alarm_voice.play()
	elif game.state == "paused" and game.paused_from == "cleared":
		alarm_voice.stream_paused = true
	else:
		stop_alarm()
	if game.state != "travel": travel_voice.stop()
