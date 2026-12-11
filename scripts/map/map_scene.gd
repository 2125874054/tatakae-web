class_name MapScene
extends Control

signal node_entered(node_data: Dictionary)
signal open_master_deck_requested
signal return_to_title_requested

var _layer_title_label: Label
var _layer_sub_label: Label
var _hp_label: Label
var _deck_btn: Button
var _layer_steps_box: HBoxContainer
var _canvas: Control
var _node_buttons: Dictionary = {}


class MapRouteCanvas:
	extends Control
	var map_data: Dictionary = {}
	var visited_ids: Array[String] = []
	var reachable_ids: Array[String] = []
	var future_ids: Dictionary = {}
	var current_node_id: String = ""

	func _draw() -> void:
		if map_data.is_empty():
			return
		var nodes: Dictionary = map_data.get("nodes", {})
		for from_key in nodes.keys():
			var from_id: String = str(from_key)
			var fn: Dictionary = nodes[from_id]
			var p1 := Vector2(float(fn["x_norm"]) * size.x, float(fn["y_norm"]) * size.y)
			for to_key in fn.get("next", []):
				var to_id: String = str(to_key)
				if not nodes.has(to_id):
					continue
				var tn: Dictionary = nodes[to_id]
				var p2 := Vector2(float(tn["x_norm"]) * size.x, float(tn["y_norm"]) * size.y)
				var is_traveled: bool = visited_ids.has(from_id) and visited_ids.has(to_id)
				var is_next_available: bool = (from_id == current_node_id) and reachable_ids.has(to_id)
				var is_future_route: bool = (current_node_id == "") or (future_ids.has(from_id) and future_ids.has(to_id))
				if is_traveled:
					draw_line(p1, p2, Color(0.95, 0.80, 0.36, 0.95), 4.5, true)
				elif is_next_available:
					draw_dashed_line(p1, p2, Color(0.45, 0.96, 0.62, 0.96), 4.0, 10.0)
				elif is_future_route:
					draw_dashed_line(p1, p2, Color(0.76, 0.72, 0.58, 0.62), 2.8, 9.0)
				else:
					draw_dashed_line(p1, p2, Color(0.42, 0.42, 0.40, 0.22), 2.0, 7.0)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	refresh_map()


func _build_ui() -> void:
	# Background
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg/bg_map.jpg"):
		bg.texture = load("res://assets/art/bg/bg_map.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.05, 0.04, 0.44)
	add_child(shade)

	# === TOP HUD ===
	var top_bar := PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.custom_minimum_size = Vector2(0, 74)
	var tbs := StyleBoxFlat.new()
	tbs.bg_color = Color(0.07, 0.09, 0.08, 0.95)
	tbs.border_width_bottom = 2
	tbs.border_color = Color(0.76, 0.62, 0.32, 0.90)
	tbs.content_margin_left = 20
	tbs.content_margin_right = 20
	tbs.content_margin_top = 8
	tbs.content_margin_bottom = 8
	top_bar.add_theme_stylebox_override("panel", tbs)
	add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 18)
	top_bar.add_child(top_hbox)

	var emblem := TextureRect.new()
	emblem.custom_minimum_size = Vector2(46, 46)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/art/ui/wings_of_freedom.png"):
		emblem.texture = load("res://assets/art/ui/wings_of_freedom.png")
	top_hbox.add_child(emblem)

	var title_vbox := VBoxContainer.new()
	title_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_child(title_vbox)

	_layer_title_label = Label.new()
	_layer_title_label.add_theme_font_size_override("font_size", 24)
	_layer_title_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.46))
	title_vbox.add_child(_layer_title_label)

	_layer_sub_label = Label.new()
	_layer_sub_label.add_theme_font_size_override("font_size", 13)
	_layer_sub_label.add_theme_color_override("font_color", Color(0.80, 0.84, 0.78))
	title_vbox.add_child(_layer_sub_label)

	_layer_steps_box = HBoxContainer.new()
	_layer_steps_box.add_theme_constant_override("separation", 8)
	_layer_steps_box.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.add_child(_layer_steps_box)

	_hp_label = Label.new()
	_hp_label.add_theme_font_size_override("font_size", 18)
	_hp_label.add_theme_color_override("font_color", Color(0.45, 0.95, 0.56))
	top_hbox.add_child(_hp_label)

	_deck_btn = Button.new()
	_deck_btn.custom_minimum_size = Vector2(130, 42)
	_deck_btn.pressed.connect(func(): open_master_deck_requested.emit())
	top_hbox.add_child(_deck_btn)

	var menu_btn := Button.new()
	menu_btn.text = "返回标题"
	menu_btn.custom_minimum_size = Vector2(102, 42)
	menu_btn.pressed.connect(func(): return_to_title_requested.emit())
	top_hbox.add_child(menu_btn)

	# === MAP BOARD PANEL ===
	var map_frame := PanelContainer.new()
	map_frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_frame.offset_left = 100
	map_frame.offset_top = 84
	map_frame.offset_right = -100
	map_frame.offset_bottom = -48
	var mfs := StyleBoxFlat.new()
	mfs.bg_color = Color(0.07, 0.09, 0.07, 0.54)
	mfs.border_width_left = 3
	mfs.border_width_top = 3
	mfs.border_width_right = 3
	mfs.border_width_bottom = 3
	mfs.border_color = Color(0.78, 0.65, 0.36, 0.90)
	mfs.shadow_color = Color(0, 0, 0, 0.55)
	mfs.shadow_size = 12
	mfs.corner_radius_top_left = 14
	mfs.corner_radius_top_right = 14
	mfs.corner_radius_bottom_left = 14
	mfs.corner_radius_bottom_right = 14
	map_frame.add_theme_stylebox_override("panel", mfs)
	add_child(map_frame)

	_canvas = MapRouteCanvas.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.resized.connect(_reposition_nodes)
	map_frame.add_child(_canvas)

	# === BOTTOM LEGEND BAR ===
	var legend := Label.new()
	legend.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	legend.offset_top = -46
	legend.offset_bottom = -10
	legend.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legend.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	legend.add_theme_font_size_override("font_size", 15)
	legend.add_theme_color_override("font_color", Color(0.90, 0.86, 0.74))
	legend.text = "⚔ 巨人遭遇  |  ☠ 精英巨人（高危高回报）  |  🔥 兵团营地（回血/强化）  |  👑 首领  —  左右路线各有取舍，选定独立支线需坚持前行！"
	add_child(legend)


func refresh_map() -> void:
	_layer_title_label.text = "塔塔开 · %s" % GameState.get_expedition_name()
	_layer_sub_label.text = GameState.get_expedition_subtitle()
	_hp_label.text = "❤ %d / %d" % [GameState.player_hp, GameState.player_max_hp]
	_deck_btn.text = "🃏 牌组 (%d)" % GameState.master_deck.size()

	# Rebuild layer progression badges (57 -> 58 -> 59)
	for ch in _layer_steps_box.get_children():
		ch.queue_free()
	for l in range(1, GameState.MAX_LAYERS + 1):
		var badge := PanelContainer.new()
		var bs := StyleBoxFlat.new()
		bs.corner_radius_top_left = 6
		bs.corner_radius_top_right = 6
		bs.corner_radius_bottom_left = 6
		bs.corner_radius_bottom_right = 6
		bs.content_margin_left = 8
		bs.content_margin_right = 8
		bs.content_margin_top = 4
		bs.content_margin_bottom = 4
		if l == GameState.current_layer:
			bs.bg_color = Color(0.20, 0.36, 0.24, 0.98)
			bs.border_width_left = 2
			bs.border_width_top = 2
			bs.border_width_right = 2
			bs.border_width_bottom = 2
			bs.border_color = Color(0.98, 0.82, 0.36, 1.0)
		elif l < GameState.current_layer:
			bs.bg_color = Color(0.14, 0.22, 0.16, 0.85)
		else:
			bs.bg_color = Color(0.12, 0.13, 0.13, 0.75)
		badge.add_theme_stylebox_override("panel", bs)
		var lbl := Label.new()
		var prefix := "✓ " if l < GameState.current_layer else ""
		lbl.text = "%s%s" % [prefix, ExpeditionMapGenerator.get_layer_name(l)]
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.60) if l == GameState.current_layer else Color(0.70, 0.72, 0.70))
		badge.add_child(lbl)
		_layer_steps_box.add_child(badge)

	# Rebuild map node buttons
	for ch in _canvas.get_children():
		ch.queue_free()
	_node_buttons.clear()

	var reachable := GameState.get_reachable_node_ids()
	var future_set := _compute_future_reachable(GameState.current_map, reachable)
	var rc := _canvas as MapRouteCanvas
	rc.map_data = GameState.current_map
	rc.visited_ids = GameState.visited_node_ids.duplicate()
	rc.reachable_ids = reachable
	rc.future_ids = future_set
	rc.current_node_id = GameState.current_node_id
	rc.queue_redraw()

	var nodes: Dictionary = GameState.current_map.get("nodes", {})
	for nid in nodes.keys():
		var nd: Dictionary = nodes[nid]
		var is_cleared: bool = bool(nd.get("cleared", false))
		var is_reachable: bool = reachable.has(nid)
		var is_boss: bool = (nd["type"] == ExpeditionMapGenerator.NODE_BOSS)

		var holder := Control.new()
		var btn_size := Vector2(76, 76) if is_boss else Vector2(56, 56)
		holder.size = btn_size
		_canvas.add_child(holder)

		var btn := Button.new()
		btn.size = btn_size
		btn.text = ("✓" if is_cleared else ExpeditionMapGenerator.get_node_icon(nd["type"]))
		btn.add_theme_font_size_override("font_size", 28 if is_boss else 22)
		btn.disabled = not is_reachable
		var is_indep: bool = bool(nd.get("independent", false))
		var tip := "%s（第 %d 阶段）" % [ExpeditionMapGenerator.get_node_label(nd["type"]), int(nd["row"]) + 1]
		if is_indep:
			tip += "\n独立据点：仅与前后单线相连"
		btn.tooltip_text = tip

		var st := StyleBoxFlat.new()
		var rad := int(btn_size.x * 0.5)
		st.corner_radius_top_left = rad
		st.corner_radius_top_right = rad
		st.corner_radius_bottom_left = rad
		st.corner_radius_bottom_right = rad
		st.border_width_left = 3
		st.border_width_top = 3
		st.border_width_right = 3
		st.border_width_bottom = 3

		if is_cleared:
			st.bg_color = Color(0.14, 0.28, 0.18, 0.92)
			st.border_color = Color(0.55, 0.85, 0.58, 0.85)
		elif is_reachable:
			if is_boss:
				st.bg_color = Color(0.52, 0.14, 0.14, 0.98)
			elif nd["type"] == ExpeditionMapGenerator.NODE_ELITE:
				st.bg_color = Color(0.46, 0.24, 0.12, 0.98)
			elif nd["type"] == ExpeditionMapGenerator.NODE_CAMP:
				st.bg_color = Color(0.14, 0.34, 0.26, 0.98)
			else:
				st.bg_color = Color(0.20, 0.28, 0.22, 0.98)
			st.border_color = Color(1.0, 0.84, 0.30, 1.0)
			st.shadow_color = Color(1.0, 0.80, 0.25, 0.55)
			st.shadow_size = 10
		else:
			st.bg_color = Color(0.14, 0.15, 0.15, 0.72)
			st.border_color = Color(0.42, 0.42, 0.40, 0.55)

		btn.add_theme_stylebox_override("normal", st)
		btn.add_theme_stylebox_override("disabled", st)
		var hover_st := st.duplicate()
		hover_st.bg_color = st.bg_color.lightened(0.18)
		btn.add_theme_stylebox_override("hover", hover_st)

		if is_reachable:
			var captured_id: String = nid
			btn.pressed.connect(func(): _on_node_clicked(captured_id))
			btn.pivot_offset = btn_size * 0.5
			var tw := btn.create_tween().set_loops()
			tw.tween_property(btn, "scale", Vector2(1.09, 1.09), 0.65).set_trans(Tween.TRANS_SINE)
			tw.tween_property(btn, "scale", Vector2.ONE, 0.65).set_trans(Tween.TRANS_SINE)

		holder.add_child(btn)

		var lbl := Label.new()
		lbl.text = ExpeditionMapGenerator.get_node_label(nd["type"])
		lbl.position = Vector2(-28, btn_size.y + 2)
		lbl.size = Vector2(btn_size.x + 56, 20)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13 if is_boss else 12)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.58) if is_reachable else Color(0.75, 0.75, 0.72))
		holder.add_child(lbl)

		_node_buttons[nid] = holder

	call_deferred("_reposition_nodes")


func _reposition_nodes() -> void:
	var nodes: Dictionary = GameState.current_map.get("nodes", {})
	for nid in _node_buttons.keys():
		if not nodes.has(nid):
			continue
		var holder: Control = _node_buttons[nid]
		var nd: Dictionary = nodes[nid]
		var pos := Vector2(nd["x_norm"] * _canvas.size.x, nd["y_norm"] * _canvas.size.y)
		holder.position = pos - holder.size * 0.5
	_canvas.queue_redraw()


func _compute_future_reachable(map_data: Dictionary, start_ids: Array[String]) -> Dictionary:
	var out: Dictionary = {}
	var nodes: Dictionary = map_data.get("nodes", {})
	var queue: Array[String] = []
	for sid in start_ids:
		queue.append(sid)
		out[sid] = true
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		if not nodes.has(cur):
			continue
		for nxt in nodes[cur].get("next", []):
			var ns := str(nxt)
			if not out.has(ns):
				out[ns] = true
				queue.append(ns)
	return out


func _on_node_clicked(node_id: String) -> void:
	var nd := GameState.select_node(node_id)
	if not nd.is_empty():
		node_entered.emit(nd)
