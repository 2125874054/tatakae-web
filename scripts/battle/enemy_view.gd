class_name EnemyView
extends Control

signal enemy_clicked(enemy_view: EnemyView)

const VIEW_SIZE := Vector2(226, 336)

var enemy_data: EnemyData
var is_targeted: bool = false
var _base_pos: Vector2 = Vector2.ZERO

var _intent_panel: PanelContainer
var _intent_label: Label
var _intent_name_label: Label
var _portrait_panel: Panel
var _portrait_rect: TextureRect
var _target_ring: Panel
var _name_label: Label
var _subtitle_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _block_badge: PanelContainer
var _block_label: Label
var _status_box: HBoxContainer
var _popup_layer: Control


func _init() -> void:
	custom_minimum_size = VIEW_SIZE
	size = VIEW_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	# Intent box at top
	_intent_panel = PanelContainer.new()
	_intent_panel.position = Vector2(24, 0)
	_intent_panel.size = Vector2(VIEW_SIZE.x - 48, 56)
	_intent_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_intent_panel)

	var intent_vbox := VBoxContainer.new()
	intent_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	intent_vbox.add_theme_constant_override("separation", 0)
	_intent_panel.add_child(intent_vbox)

	_intent_label = Label.new()
	_intent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intent_label.add_theme_font_size_override("font_size", 19)
	intent_vbox.add_child(_intent_label)

	_intent_name_label = Label.new()
	_intent_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intent_name_label.add_theme_font_size_override("font_size", 11)
	_intent_name_label.add_theme_color_override("font_color", Color(0.88, 0.86, 0.80))
	intent_vbox.add_child(_intent_name_label)

	# Target selection ring
	_target_ring = Panel.new()
	_target_ring.position = Vector2(18, 62)
	_target_ring.size = Vector2(VIEW_SIZE.x - 36, 178)
	_target_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_ring.visible = false
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0, 0, 0, 0)
	ts.border_width_left = 4
	ts.border_width_top = 4
	ts.border_width_right = 4
	ts.border_width_bottom = 4
	ts.border_color = Color(1.0, 0.78, 0.22, 1.0)
	ts.corner_radius_top_left = 12
	ts.corner_radius_top_right = 12
	ts.corner_radius_bottom_left = 12
	ts.corner_radius_bottom_right = 12
	_target_ring.add_theme_stylebox_override("panel", ts)
	add_child(_target_ring)

	# Titan portrait card
	_portrait_panel = Panel.new()
	_portrait_panel.position = Vector2(23, 67)
	_portrait_panel.size = Vector2(VIEW_SIZE.x - 46, 168)
	_portrait_panel.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_portrait_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_portrait_panel)

	_portrait_rect = TextureRect.new()
	_portrait_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_portrait_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_panel.add_child(_portrait_rect)

	# Block badge on top-right of portrait
	_block_badge = PanelContainer.new()
	_block_badge.position = Vector2(VIEW_SIZE.x - 74, 206)
	_block_badge.size = Vector2(58, 30)
	_block_badge.visible = false
	_block_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.12, 0.34, 0.56, 0.96)
	bs.border_width_left = 2
	bs.border_width_top = 2
	bs.border_width_right = 2
	bs.border_width_bottom = 2
	bs.border_color = Color(0.55, 0.84, 1.0, 1.0)
	bs.corner_radius_top_left = 8
	bs.corner_radius_top_right = 8
	bs.corner_radius_bottom_left = 8
	bs.corner_radius_bottom_right = 8
	_block_badge.add_theme_stylebox_override("panel", bs)
	add_child(_block_badge)

	_block_label = Label.new()
	_block_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_block_label.add_theme_font_size_override("font_size", 14)
	_block_label.add_theme_color_override("font_color", Color(0.86, 0.96, 1.0))
	_block_badge.add_child(_block_label)

	# Name & subtitle
	_name_label = Label.new()
	_name_label.position = Vector2(4, 240)
	_name_label.size = Vector2(VIEW_SIZE.x - 8, 22)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.add_theme_font_size_override("font_size", 16)
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_name_label)

	_subtitle_label = Label.new()
	_subtitle_label.position = Vector2(4, 261)
	_subtitle_label.size = Vector2(VIEW_SIZE.x - 8, 16)
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.add_theme_font_size_override("font_size", 11)
	_subtitle_label.add_theme_color_override("font_color", Color(0.82, 0.74, 0.58))
	_subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_subtitle_label)

	# HP Bar
	_hp_bar = ProgressBar.new()
	_hp_bar.position = Vector2(18, 281)
	_hp_bar.size = Vector2(VIEW_SIZE.x - 36, 22)
	_hp_bar.show_percentage = false
	_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hp_bg := StyleBoxFlat.new()
	hp_bg.bg_color = Color(0.14, 0.08, 0.08, 0.95)
	hp_bg.corner_radius_top_left = 6
	hp_bg.corner_radius_top_right = 6
	hp_bg.corner_radius_bottom_left = 6
	hp_bg.corner_radius_bottom_right = 6
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.76, 0.18, 0.18, 0.98)
	hp_fill.corner_radius_top_left = 6
	hp_fill.corner_radius_top_right = 6
	hp_fill.corner_radius_bottom_left = 6
	hp_fill.corner_radius_bottom_right = 6
	_hp_bar.add_theme_stylebox_override("background", hp_bg)
	_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	add_child(_hp_bar)

	_hp_label = Label.new()
	_hp_label.position = _hp_bar.position
	_hp_label.size = _hp_bar.size
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_label.add_theme_font_size_override("font_size", 13)
	_hp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hp_label)

	# Status chips row
	_status_box = HBoxContainer.new()
	_status_box.position = Vector2(8, 307)
	_status_box.size = Vector2(VIEW_SIZE.x - 16, 26)
	_status_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_status_box.add_theme_constant_override("separation", 6)
	_status_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_status_box)

	# Floating combat numbers anchor
	_popup_layer = Control.new()
	_popup_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_popup_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_popup_layer)


func setup(data: EnemyData) -> void:
	enemy_data = data
	if data.art_path != "" and ResourceLoader.exists(data.art_path):
		_portrait_rect.texture = load(data.art_path)

	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.10, 0.09, 0.09, 1.0)
	ps.border_width_left = 3
	ps.border_width_top = 3
	ps.border_width_right = 3
	ps.border_width_bottom = 3
	if data.is_boss:
		ps.border_color = Color(0.95, 0.28, 0.22, 1.0)
	elif data.is_elite:
		ps.border_color = Color(0.92, 0.68, 0.22, 1.0)
	else:
		ps.border_color = Color(0.62, 0.56, 0.44, 0.95)
	ps.corner_radius_top_left = 10
	ps.corner_radius_top_right = 10
	ps.corner_radius_bottom_left = 10
	ps.corner_radius_bottom_right = 10
	_portrait_panel.add_theme_stylebox_override("panel", ps)

	_name_label.text = data.enemy_name
	_subtitle_label.text = data.subtitle
	refresh(0)


func refresh(player_vulnerable: int = 0) -> void:
	if enemy_data == null:
		return

	_hp_bar.max_value = enemy_data.max_hp
	_hp_bar.value = enemy_data.hp
	_hp_label.text = "%d / %d" % [enemy_data.hp, enemy_data.max_hp]

	_block_badge.visible = enemy_data.block > 0
	if enemy_data.block > 0:
		_block_label.text = "🛡 %d" % enemy_data.block

	# Intent preview
	if enemy_data.is_alive():
		_intent_panel.visible = true
		var preview := enemy_data.get_intent_preview(player_vulnerable)
		_intent_label.text = preview["short"]
		_intent_label.add_theme_color_override("font_color", preview["color"])
		_intent_name_label.text = preview["title"]
		_intent_panel.tooltip_text = preview["tooltip"]
		var istyle := StyleBoxFlat.new()
		istyle.bg_color = Color(0.08, 0.09, 0.10, 0.94)
		istyle.border_width_left = 2
		istyle.border_width_top = 2
		istyle.border_width_right = 2
		istyle.border_width_bottom = 2
		istyle.border_color = preview["color"]
		istyle.corner_radius_top_left = 8
		istyle.corner_radius_top_right = 8
		istyle.corner_radius_bottom_left = 8
		istyle.corner_radius_bottom_right = 8
		_intent_panel.add_theme_stylebox_override("panel", istyle)
	else:
		_intent_panel.visible = false
		_target_ring.visible = false
		modulate = Color(0.45, 0.42, 0.42, 0.45)

	# Status chips
	for ch in _status_box.get_children():
		ch.queue_free()
	if enemy_data.strength != 0:
		_add_chip("力量 %+d" % enemy_data.strength, Color(0.95, 0.56, 0.22), "攻击伤害 +%d" % enemy_data.strength)
	if enemy_data.vulnerable > 0:
		_add_chip("易伤 %d" % enemy_data.vulnerable, Color(0.95, 0.30, 0.35), "受到的攻击伤害提高 50%%（剩余 %d 回合）" % enemy_data.vulnerable)
	if enemy_data.weak > 0:
		_add_chip("虚弱 %d" % enemy_data.weak, Color(0.65, 0.50, 0.95), "造成的攻击伤害降低 25%%（剩余 %d 回合）" % enemy_data.weak)


func _add_chip(txt: String, col: Color, tip: String) -> void:
	var p := PanelContainer.new()
	p.tooltip_text = tip
	var s := StyleBoxFlat.new()
	s.bg_color = Color(col.r * 0.25, col.g * 0.25, col.b * 0.25, 0.95)
	s.border_width_left = 1
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.border_color = col
	s.corner_radius_top_left = 5
	s.corner_radius_top_right = 5
	s.corner_radius_bottom_left = 5
	s.corner_radius_bottom_right = 5
	s.content_margin_left = 5
	s.content_margin_right = 5
	s.content_margin_top = 1
	s.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", s)
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", col.lightened(0.35))
	p.add_child(l)
	_status_box.add_child(p)


func set_targeted(active: bool) -> void:
	is_targeted = active and enemy_data != null and enemy_data.is_alive()
	_target_ring.visible = is_targeted


func get_hit_center_global() -> Vector2:
	return _portrait_panel.global_position + _portrait_panel.size * 0.5


func spawn_float_text(txt: String, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 24)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.position = Vector2(randf_range(50, 120), 115)
	lbl.z_index = 60
	_popup_layer.add_child(lbl)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 58.0, 0.75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.75).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)


func play_hit_shake() -> void:
	var orig := _portrait_panel.position
	var tw := create_tween()
	tw.tween_property(_portrait_panel, "modulate", Color(1.4, 0.45, 0.45, 1.0), 0.06)
	tw.tween_property(_portrait_panel, "position", orig + Vector2(10, 0), 0.05)
	tw.tween_property(_portrait_panel, "position", orig + Vector2(-10, 0), 0.05)
	tw.tween_property(_portrait_panel, "position", orig + Vector2(5, 0), 0.05)
	tw.tween_property(_portrait_panel, "position", orig, 0.05)
	tw.parallel().tween_property(_portrait_panel, "modulate", Color.WHITE, 0.12)


func play_attack_lunge() -> void:
	var orig := _portrait_panel.position
	var tw := create_tween()
	tw.tween_property(_portrait_panel, "position", orig + Vector2(-32, 0), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_portrait_panel, "position", orig, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if enemy_data != null and enemy_data.is_alive():
			enemy_clicked.emit(self)
			accept_event()
