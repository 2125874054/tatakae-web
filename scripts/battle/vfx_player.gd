class_name VfxPlayer
extends Node2D

# Plays transparent PNG horizontal sprite-sheet animations & synchronized 16-bit WAV SFX
# loaded from assets/vfx/*.

const VFX_CATALOG := {
	"slash": {
		"tex": "res://assets/vfx/slash/front.png",
		"sfx": "res://assets/vfx/slash/sfx.wav",
		"frames": 20,
		"fps": 24.0,
		"scale": 1.85,
	},
	"flame_slash": {
		"tex": "res://assets/vfx/flame_slash/front.png",
		"sfx": "res://assets/vfx/flame_slash/sfx.wav",
		"frames": 20,
		"fps": 24.0,
		"scale": 2.05,
	},
	"hit_burst": {
		"tex": "res://assets/vfx/hit_burst/front.png",
		"sfx": "res://assets/vfx/hit_burst/sfx.wav",
		"frames": 20,
		"fps": 26.0,
		"scale": 1.75,
	},
	"thunder_spark": {
		"tex": "res://assets/vfx/thunder_spark/front.png",
		"sfx": "res://assets/vfx/thunder_spark/sfx.wav",
		"frames": 20,
		"fps": 24.0,
		"scale": 2.0,
	},
	"holy_shield": {
		"tex": "res://assets/vfx/holy_shield/front.png",
		"sfx": "res://assets/vfx/holy_shield/sfx.wav",
		"frames": 24,
		"fps": 24.0,
		"scale": 1.85,
	},
	"cast_gather": {
		"tex": "res://assets/vfx/cast_gather/front.png",
		"sfx": "res://assets/vfx/cast_gather/sfx.wav",
		"frames": 40,
		"fps": 32.0,
		"scale": 1.85,
	},
}

var _tex_cache: Dictionary = {}
var _sfx_cache: Dictionary = {}


func _ready() -> void:
	z_index = 95
	for k in VFX_CATALOG.keys():
		var info: Dictionary = VFX_CATALOG[k]
		if ResourceLoader.exists(info["tex"]):
			_tex_cache[k] = load(info["tex"])
		if ResourceLoader.exists(info["sfx"]):
			_sfx_cache[k] = load(info["sfx"])


func play_vfx(vfx_id: String, pos_global: Vector2, scale_mult: float = 1.0, flip_h: bool = false, with_sound: bool = true) -> void:
	if not VFX_CATALOG.has(vfx_id):
		return
	var tex: Texture2D = _tex_cache.get(vfx_id, null)
	if tex == null:
		return
	var info: Dictionary = VFX_CATALOG[vfx_id]
	var frames: int = int(info["frames"])
	var fps: float = float(info["fps"])
	var base_scale: float = float(info["scale"]) * scale_mult

	var sp := Sprite2D.new()
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.hframes = frames
	sp.vframes = 1
	sp.frame = 0
	sp.flip_h = flip_h
	sp.scale = Vector2(base_scale, base_scale)
	sp.global_position = pos_global
	add_child(sp)

	var duration: float = float(frames) / maxf(1.0, fps)
	var tw := sp.create_tween()
	tw.tween_method(func(f: int):
		if is_instance_valid(sp):
			sp.frame = clampi(f, 0, frames - 1)
	, 0, frames - 1, duration)
	tw.tween_callback(sp.queue_free)

	if with_sound:
		var sfx: AudioStream = _sfx_cache.get(vfx_id, null)
		if sfx != null:
			AudioManager.play_sfx(sfx, -5.5)


static func get_all_vfx_paths() -> Array[String]:
	var out: Array[String] = []
	for k in VFX_CATALOG.keys():
		out.append(String(VFX_CATALOG[k]["tex"]))
		out.append(String(VFX_CATALOG[k]["sfx"]))
	return out
