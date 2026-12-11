class_name CardView
extends Control

signal card_clicked(card_view: CardView)
signal card_drag_started(card_view: CardView)
signal card_drag_moved(card_view: CardView, global_pos: Vector2)
signal card_drag_ended(card_view: CardView, global_pos: Vector2)
signal card_hover_changed(card_view: CardView, hovered: bool)

const CARD_SIZE := Vector2(156, 224)

var card_data: CardData
var mode: String = "hand" # "hand", "pick", "inspect"
var playable: bool = true
var is_selected: bool = false
var is_hovered: bool = false
var is_dragging: bool = false

var _press_pos: Vector2 = Vector2.ZERO
var _is_pressed: bool = false
var _drag_threshold: float = 14.0

var _frame: Panel
var _glow_border: Panel
var _cost_badge: Panel
var _cost_label: Label
var _title_label: Label
var _art_rect: TextureRect
var _type_label: Label
var _desc_label: Label
var _rarity_bar: ColorRect


func _init() -> void:
	custom_minimum_size = CARD_SIZE
	size = CARD_SIZE
	pivot_offset = CARD_SIZE * 0.5
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	# Playable / selected outer glow
	_glow_border = Panel.new()
	_glow_border.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glow_border.offset_left = -3
	_glow_border.offset_top = -3
	_glow_border.offset_right = 3
	_glow_border.offset_bottom = 3
	_glow_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow_border.visible = false
	add_child(_glow_border)

	# Main card body
	_frame = Panel.new()
	_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)

	# Subtle metallic inner bevel trim
	var inner_bevel := Panel.new()
	inner_bevel.set_anchors_preset(Control.PRESET_FULL_RECT)
	inner_bevel.offset_left = 4
	inner_bevel.offset_top = 4
	inner_bevel.offset_right = -4
	inner_bevel.offset_bottom = -4
	inner_bevel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ibs := StyleBoxFlat.new()
	ibs.bg_color = Color(0, 0, 0, 0)
	ibs.border_width_left = 1
	ibs.border_width_top = 1
	ibs.border_width_right = 1
	ibs.border_width_bottom = 1
	ibs.border_color = Color(0.95, 0.86, 0.56, 0.34)
	ibs.corner_radius_top_left = 7
	ibs.corner_radius_top_right = 7
	ibs.corner_radius_bottom_left = 7
	ibs.corner_radius_bottom_right = 7
	inner_bevel.add_theme_stylebox_override("panel", ibs)
	add_child(inner_bevel)

	# Rarity top accent gem strip
	_rarity_bar = ColorRect.new()
	_rarity_bar.position = Vector2(36, 4)
	_rarity_bar.size = Vector2(CARD_SIZE.x - 46, 3)
	_rarity_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rarity_bar)

	# Title label
	_title_label = Label.new()
	_title_label.position = Vector2(34, 8)
	_title_label.size = Vector2(CARD_SIZE.x - 42, 24)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 13)
	_title_label.clip_text = true
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title_label)

	# Art frame container
	var art_clip := PanelContainer.new()
	art_clip.position = Vector2(10, 34)
	art_clip.size = Vector2(CARD_SIZE.x - 20, 92)
	art_clip.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	art_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art_style := StyleBoxFlat.new()
	art_style.bg_color = Color(0.06, 0.07, 0.08, 1.0)
	art_style.border_width_left = 1
	art_style.border_width_top = 1
	art_style.border_width_right = 1
	art_style.border_width_bottom = 1
	art_style.border_color = Color(0.75, 0.65, 0.40, 0.75)
	art_style.corner_radius_top_left = 4
	art_style.corner_radius_top_right = 4
	art_style.corner_radius_bottom_left = 4
	art_style.corner_radius_bottom_right = 4
	art_clip.add_theme_stylebox_override("panel", art_style)
	add_child(art_clip)

	_art_rect = TextureRect.new()
	_art_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_art_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art_clip.add_child(_art_rect)

	# Type badge ribbon
	_type_label = Label.new()
	_type_label.position = Vector2(10, 128)
	_type_label.size = Vector2(CARD_SIZE.x - 20, 18)
	_type_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_type_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_type_label.add_theme_font_size_override("font_size", 11)
	_type_label.add_theme_color_override("font_color", Color(0.86, 0.80, 0.65))
	_type_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_type_label)

	# Description panel
	var desc_bg := Panel.new()
	desc_bg.position = Vector2(8, 148)
	desc_bg.size = Vector2(CARD_SIZE.x - 16, 68)
	desc_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.07, 0.08, 0.09, 0.88)
	ds.corner_radius_top_left = 5
	ds.corner_radius_top_right = 5
	ds.corner_radius_bottom_left = 5
	ds.corner_radius_bottom_right = 5
	ds.border_width_left = 1
	ds.border_width_top = 1
	ds.border_width_right = 1
	ds.border_width_bottom = 1
	ds.border_color = Color(0.42, 0.38, 0.28, 0.6)
	desc_bg.add_theme_stylebox_override("panel", ds)
	add_child(desc_bg)

	_desc_label = Label.new()
	_desc_label.position = Vector2(13, 151)
	_desc_label.size = Vector2(CARD_SIZE.x - 26, 62)
	_desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_desc_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_font_size_override("font_size", 12)
	_desc_label.add_theme_color_override("font_color", Color(0.95, 0.94, 0.90))
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_desc_label)

	# Cost orb (top-left)
	_cost_badge = Panel.new()
	_cost_badge.position = Vector2(-6, -6)
	_cost_badge.size = Vector2(36, 36)
	_cost_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cost_badge)

	_cost_label = Label.new()
	_cost_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cost_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cost_label.add_theme_font_size_override("font_size", 18)
	_cost_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost_badge.add_child(_cost_label)

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func setup(data: CardData, p_mode: String = "hand") -> void:
	card_data = data
	mode = p_mode
	refresh_visuals(0, 0, 0)


func refresh_visuals(player_strength: int = 0, player_weak: int = 0, target_vulnerable: int = 0) -> void:
	if card_data == null:
		return

	_title_label.text = card_data.get_display_title()
	if card_data.upgraded:
		_title_label.add_theme_color_override("font_color", Color(0.45, 0.96, 0.65))
	else:
		_title_label.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))

	_cost_label.text = str(card_data.cost)
	var type_txt := "【%s · %s】" % [card_data.get_type_label(), card_data.get_rarity_label()]
	if card_data.exhaust and card_data.card_type != CardData.TYPE_POWER:
		type_txt += " 消耗"
	_type_label.text = type_txt
	_desc_label.text = card_data.get_dynamic_description(player_strength, player_weak, target_vulnerable)

	# Load art safely
	if card_data.art_path != "" and ResourceLoader.exists(card_data.art_path):
		_art_rect.texture = load(card_data.art_path)

	# Color styling by card type (rich beveled metallic palette)
	var bg_col: Color
	var border_col: Color
	match card_data.card_type:
		CardData.TYPE_ATTACK:
			bg_col = Color(0.22, 0.09, 0.10, 0.98)
			border_col = Color(0.88, 0.32, 0.24, 1.0)
		CardData.TYPE_SKILL:
			bg_col = Color(0.08, 0.17, 0.21, 0.98)
			border_col = Color(0.28, 0.72, 0.84, 1.0)
		CardData.TYPE_POWER:
			bg_col = Color(0.21, 0.16, 0.08, 0.98)
			border_col = Color(0.96, 0.78, 0.28, 1.0)
		_:
			bg_col = Color(0.15, 0.17, 0.15, 0.98)
			border_col = Color(0.68, 0.62, 0.45, 1.0)

	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = bg_col
	frame_style.border_width_left = 3
	frame_style.border_width_top = 3
	frame_style.border_width_right = 3
	frame_style.border_width_bottom = 4
	frame_style.border_color = border_col
	frame_style.corner_radius_top_left = 11
	frame_style.corner_radius_top_right = 11
	frame_style.corner_radius_bottom_left = 11
	frame_style.corner_radius_bottom_right = 11
	frame_style.shadow_color = Color(0, 0, 0, 0.68)
	frame_style.shadow_size = 10
	frame_style.shadow_offset = Vector2(0, 5)
	_frame.add_theme_stylebox_override("panel", frame_style)

	# Rarity bar color
	match card_data.rarity:
		CardData.RARITY_RARE:
			_rarity_bar.color = Color(0.98, 0.78, 0.22)
		CardData.RARITY_UNCOMMON:
			_rarity_bar.color = Color(0.32, 0.78, 0.96)
		CardData.RARITY_COMMON:
			_rarity_bar.color = Color(0.75, 0.78, 0.75)
		_:
			_rarity_bar.color = Color(0.45, 0.52, 0.45)

	_update_affordability_and_glow()


func set_playable(can_play: bool) -> void:
	playable = can_play
	_update_affordability_and_glow()


func set_selected(selected: bool) -> void:
	is_selected = selected
	_update_affordability_and_glow()


func apply_upgrade_preview_highlight(base_card: CardData) -> void:
	if card_data == null or base_card == null:
		return
	if card_data.cost < base_card.cost:
		_cost_label.add_theme_color_override("font_color", Color(0.45, 0.98, 0.66))
	_desc_label.add_theme_color_override("font_color", Color(0.68, 0.98, 0.78))
	_glow_border.visible = true
	var gs := StyleBoxFlat.new()
	gs.bg_color = Color(0, 0, 0, 0)
	gs.border_width_left = 3
	gs.border_width_top = 3
	gs.border_width_right = 3
	gs.border_width_bottom = 3
	gs.border_color = Color(0.42, 0.95, 0.62, 0.92)
	gs.corner_radius_top_left = 12
	gs.corner_radius_top_right = 12
	gs.corner_radius_bottom_left = 12
	gs.corner_radius_bottom_right = 12
	_glow_border.add_theme_stylebox_override("panel", gs)


func _update_affordability_and_glow() -> void:
	var cost_style := StyleBoxFlat.new()
	cost_style.corner_radius_top_left = 18
	cost_style.corner_radius_top_right = 18
	cost_style.corner_radius_bottom_left = 18
	cost_style.corner_radius_bottom_right = 18
	cost_style.border_width_left = 2
	cost_style.border_width_top = 2
	cost_style.border_width_right = 2
	cost_style.border_width_bottom = 2
	if mode == "hand" and not playable:
		cost_style.bg_color = Color(0.28, 0.12, 0.12, 0.96)
		cost_style.border_color = Color(0.75, 0.22, 0.22, 1.0)
		_cost_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
		modulate = Color(0.76, 0.76, 0.78, 0.95)
	else:
		cost_style.bg_color = Color(0.13, 0.36, 0.26, 0.98)
		cost_style.border_color = Color(0.95, 0.82, 0.42, 1.0)
		_cost_label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.88))
		modulate = Color(1, 1, 1, 1)
	_cost_badge.add_theme_stylebox_override("panel", cost_style)

	var show_glow := false
	var glow_col := Color(0.40, 0.92, 0.62, 0.9)
	if is_selected:
		show_glow = true
		glow_col = Color(1.0, 0.84, 0.25, 1.0)
	elif mode == "hand" and playable:
		show_glow = true
		glow_col = Color(0.35, 0.88, 0.56, 0.55 if not is_hovered else 0.95)
	elif mode == "pick" and is_hovered:
		show_glow = true
		glow_col = Color(1.0, 0.84, 0.30, 0.95)

	_glow_border.visible = show_glow
	if show_glow:
		var gs := StyleBoxFlat.new()
		gs.bg_color = Color(0, 0, 0, 0)
		gs.border_width_left = 3
		gs.border_width_top = 3
		gs.border_width_right = 3
		gs.border_width_bottom = 3
		gs.border_color = glow_col
		gs.corner_radius_top_left = 12
		gs.corner_radius_top_right = 12
		gs.corner_radius_bottom_left = 12
		gs.corner_radius_bottom_right = 12
		_glow_border.add_theme_stylebox_override("panel", gs)


func _on_mouse_entered() -> void:
	is_hovered = true
	_update_affordability_and_glow()
	if mode == "pick":
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2(1.08, 1.08), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	card_hover_changed.emit(self, true)


func _on_mouse_exited() -> void:
	is_hovered = false
	_update_affordability_and_glow()
	if mode == "pick":
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	card_hover_changed.emit(self, false)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_is_pressed = true
			_press_pos = event.global_position
			if mode == "pick" or mode == "inspect":
				card_clicked.emit(self)
				accept_event()
		else:
			if is_dragging:
				is_dragging = false
				_is_pressed = false
				card_drag_ended.emit(self, event.global_position)
				accept_event()
			elif _is_pressed:
				_is_pressed = false
				if mode == "hand":
					card_clicked.emit(self)
					accept_event()
	elif event is InputEventMouseMotion and _is_pressed and mode == "hand":
		if not is_dragging:
			if event.global_position.distance_to(_press_pos) >= _drag_threshold:
				if playable:
					is_dragging = true
					card_drag_started.emit(self)
		if is_dragging:
			card_drag_moved.emit(self, event.global_position)
			accept_event()
