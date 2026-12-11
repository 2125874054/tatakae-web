extends Node

# Lightweight BGM manager using Godot 4 AudioStreamPlayer + Tween crossfade/fade.
# Referenced Godot 4 official audio streaming conventions from godotengine/godot-demo-projects.

signal music_changed(track_title: String, is_playing: bool)
signal mute_changed(muted: bool)

const TRACKS := {
	"boss_1": {
		"path": "res://assets/audio/boss_female_titan.mp3",
		"title": "Female Titan Extermination（女型巨人讨伐）",
		"volume_db": -6.0,
	},
	"boss_2": {
		"path": "res://assets/audio/boss_armored_titan.mp3",
		"title": "YouSeeBIGGIRL/T:T（铠之巨人降临）",
		"volume_db": -6.0,
	},
	"boss_3": {
		"path": "res://assets/audio/boss_colossal_titan.mp3",
		"title": "XL-TT（超大型巨人）",
		"volume_db": -6.0,
	},
	"victory": {
		"path": "res://assets/audio/victory_sasageyo.ogg",
		"title": "Shinzou wo Sasageyo!（献出心脏！）",
		"volume_db": -5.0,
	},
}

var _player: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _fade_tween: Tween
var _current_key: String = ""
var _current_title: String = ""
var _muted: bool = false
var _target_volume_db: float = -6.0


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.bus = "Master"
	_player.volume_db = -40.0
	add_child(_player)

	for _i in 6:
		var sp := AudioStreamPlayer.new()
		sp.bus = "Master"
		add_child(sp)
		_sfx_pool.append(sp)


func play_boss_bgm(layer: int) -> void:
	var key := "boss_%d" % clampi(layer, 1, 3)
	play_track(key, 0.75)


func play_victory_bgm() -> void:
	play_track("victory", 0.65)


func play_track(track_key: String, fade_in_sec: float = 0.6) -> void:
	if not TRACKS.has(track_key):
		return
	var info: Dictionary = TRACKS[track_key]
	var path: String = info["path"]
	if not ResourceLoader.exists(path):
		push_warning("AudioManager: missing track resource: " + path)
		return

	if _current_key == track_key and _player.playing:
		return

	var stream: AudioStream = load(path)
	if stream == null:
		push_warning("AudioManager: failed to load stream: " + path)
		return

	# Enable seamless looping on MP3 / OggVorbis streams
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true

	_kill_tween()
	_current_key = track_key
	_current_title = String(info["title"])
	_target_volume_db = float(info.get("volume_db", -6.0))

	_player.stream = stream
	_player.volume_db = -80.0 if _muted else -32.0
	_player.play()

	if not _muted:
		_fade_tween = create_tween()
		_fade_tween.tween_property(_player, "volume_db", _target_volume_db, fade_in_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	music_changed.emit(_current_title, true)


func stop_bgm(fade_out_sec: float = 0.45) -> void:
	if not _player.playing and _current_key == "":
		return
	_kill_tween()
	_current_key = ""
	_current_title = ""
	if not _player.playing or fade_out_sec <= 0.01:
		_player.stop()
		music_changed.emit("", false)
		return
	_fade_tween = create_tween()
	_fade_tween.tween_property(_player, "volume_db", -42.0, fade_out_sec).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_fade_tween.tween_callback(func():
		_player.stop()
		music_changed.emit("", false)
	)


func toggle_mute() -> bool:
	_muted = not _muted
	_kill_tween()
	if _player.playing:
		_player.volume_db = -80.0 if _muted else _target_volume_db
	mute_changed.emit(_muted)
	return _muted


func is_muted() -> bool:
	return _muted


func is_playing() -> bool:
	return _player != null and _player.playing


func get_now_playing_title() -> String:
	return _current_title if _current_key != "" else ""


func play_sfx(stream: AudioStream, volume_db: float = -8.0) -> void:
	if _muted or stream == null or _sfx_pool.is_empty():
		return
	var sp: AudioStreamPlayer = _sfx_pool[_sfx_idx % _sfx_pool.size()]
	_sfx_idx = (_sfx_idx + 1) % _sfx_pool.size()
	sp.stream = stream
	sp.volume_db = volume_db
	sp.play()


func get_all_track_paths() -> Array[String]:
	var out: Array[String] = []
	for k in TRACKS.keys():
		out.append(String(TRACKS[k]["path"]))
	return out


func _kill_tween() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = null
