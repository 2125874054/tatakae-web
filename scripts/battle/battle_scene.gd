class_name BattleScene
extends Control

signal battle_won
signal battle_lost
signal open_master_deck_requested

const HAND_PLAY_LINE_Y := 468.0

var deck_manager: DeckManager = DeckManager.new()
var enemies: Array[EnemyData] = []
var enemy_views: Array[EnemyView] = []
var hand_views: Array[CardView] = []

var energy: int = 3
var max_energy: int = 3
var turn_number: int = 0
var is_player_turn: bool = false
var is_resolving: bool = false
var battle_ended: bool = false

# Player combat-scoped status effects
var player_block: int = 0
var player_strength: int = 0
var player_vulnerable: int = 0
var player_weak: int = 0
var player_metallicize: int = 0
var player_extra_draw: int = 0

var selected_card_view: CardView = null
var dragging_card_view: CardView = null
var selected_enemy_view: EnemyView = null

# UI references
var _bg_rect: TextureRect
var _layer_label: Label
var _turn_label: Label
var _log_label: Label
var _bgm_btn: Button
var _deck_btn: Button
var _player_portrait: Panel
var _player_hp_bar: ProgressBar
var _player_hp_label: Label
var _player_block_badge: PanelContainer
var _player_block_label: Label
var _player_status_box: HBoxContainer
var _player_popup_layer: Control
var _enemy_container: HBoxContainer
var _hand_area: Control
var _energy_label: Label
var _draw_pile_btn: Button
var _discard_pile_btn: Button
var _exhaust_pile_btn: Button
var _end_turn_btn: Button
var _turn_banner: PanelContainer
var _turn_banner_label: Label
var _targeting_arrow: TargetingArrow
var _pile_popup: PileViewerPopup
var _vfx_player: VfxPlayer
var _ambient_particles: CPUParticles2D


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	deck_manager.piles_changed.connect(_update_pile_counters)
	deck_manager.deck_reshuffled.connect(_on_deck_reshuffled)
	start_battle()


func _build_ui() -> void:
	# Background image
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg_rect)

	var bg_shade := ColorRect.new()
	bg_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_shade.color = Color(0.03, 0.04, 0.04, 0.42)
	bg_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_shade)

	# Ambient battlefield atmosphere particles (customized per Expedition Layer)
	_ambient_particles = CPUParticles2D.new()
	_ambient_particles.position = Vector2(640, 360)
	_ambient_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_ambient_particles.emission_rect_extents = Vector2(660, 360)
	_ambient_particles.amount = 34
	_ambient_particles.lifetime = 4.2
	_ambient_particles.preprocess = 2.0
	_ambient_particles.scale_amount_min = 2.0
	_ambient_particles.scale_amount_max = 5.0
	_ambient_particles.spread = 35.0
	_ambient_particles.initial_velocity_min = 12.0
	_ambient_particles.initial_velocity_max = 36.0
	add_child(_ambient_particles)

	# === TOP HUD BAR ===
	var top_bar := PanelContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.custom_minimum_size = Vector2(0, 56)
	var tbs := StyleBoxFlat.new()
	tbs.bg_color = Color(0.06, 0.08, 0.07, 0.92)
	tbs.border_width_bottom = 2
	tbs.border_color = Color(0.72, 0.58, 0.30, 0.85)
	tbs.content_margin_left = 18
	tbs.content_margin_right = 18
	tbs.content_margin_top = 8
	tbs.content_margin_bottom = 8
	top_bar.add_theme_stylebox_override("panel", tbs)
	add_child(top_bar)

	var top_hbox := HBoxContainer.new()
	top_hbox.add_theme_constant_override("separation", 18)
	top_bar.add_child(top_hbox)

	_layer_label = Label.new()
	_layer_label.add_theme_font_size_override("font_size", 19)
	_layer_label.add_theme_color_override("font_color", Color(0.96, 0.84, 0.48))
	top_hbox.add_child(_layer_label)

	_turn_label = Label.new()
	_turn_label.add_theme_font_size_override("font_size", 16)
	_turn_label.add_theme_color_override("font_color", Color(0.84, 0.92, 0.84))
	top_hbox.add_child(_turn_label)

	_log_label = Label.new()
	_log_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_label.add_theme_font_size_override("font_size", 15)
	_log_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.72))
	_log_label.clip_text = true
	top_hbox.add_child(_log_label)

	_bgm_btn = Button.new()
	_bgm_btn.visible = false
	_bgm_btn.custom_minimum_size = Vector2(180, 36)
	_bgm_btn.add_theme_font_size_override("font_size", 13)
	_bgm_btn.pressed.connect(_on_bgm_btn_pressed)
	top_hbox.add_child(_bgm_btn)

	_deck_btn = Button.new()
	_deck_btn.text = "牌组"
	_deck_btn.custom_minimum_size = Vector2(115, 36)
	_deck_btn.pressed.connect(func(): open_master_deck_requested.emit())
	top_hbox.add_child(_deck_btn)

	# === MIDDLE ARENA ===
	# Left: Player Card (Eren / Survey Corps)
	var player_area := Control.new()
	player_area.position = Vector2(72, 108)
	player_area.size = Vector2(236, 336)
	add_child(player_area)

	var player_tag := Label.new()
	player_tag.position = Vector2(0, 0)
	player_tag.size = Vector2(236, 26)
	player_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_tag.text = "调查兵团 · 艾伦·耶格尔"
	player_tag.add_theme_font_size_override("font_size", 16)
	player_tag.add_theme_color_override("font_color", Color(0.68, 0.92, 0.74))
	player_area.add_child(player_tag)

	_player_portrait = Panel.new()
	_player_portrait.position = Vector2(28, 34)
	_player_portrait.size = Vector2(180, 196)
	_player_portrait.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var pps := StyleBoxFlat.new()
	pps.bg_color = Color(0.08, 0.12, 0.09, 1.0)
	pps.border_width_left = 3
	pps.border_width_top = 3
	pps.border_width_right = 3
	pps.border_width_bottom = 3
	pps.border_color = Color(0.42, 0.78, 0.52, 1.0)
	pps.corner_radius_top_left = 10
	pps.corner_radius_top_right = 10
	pps.corner_radius_bottom_left = 10
	pps.corner_radius_bottom_right = 10
	_player_portrait.add_theme_stylebox_override("panel", pps)
	player_area.add_child(_player_portrait)

	var eren_rect := TextureRect.new()
	eren_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	eren_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	eren_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/characters/eren.webp"):
		eren_rect.texture = load("res://assets/art/characters/eren.webp")
	_player_portrait.add_child(eren_rect)

	_player_block_badge = PanelContainer.new()
	_player_block_badge.position = Vector2(162, 198)
	_player_block_badge.size = Vector2(66, 32)
	_player_block_badge.visible = false
	var pbs := StyleBoxFlat.new()
	pbs.bg_color = Color(0.11, 0.34, 0.58, 0.98)
	pbs.border_width_left = 2
	pbs.border_width_top = 2
	pbs.border_width_right = 2
	pbs.border_width_bottom = 2
	pbs.border_color = Color(0.56, 0.86, 1.0, 1.0)
	pbs.corner_radius_top_left = 8
	pbs.corner_radius_top_right = 8
	pbs.corner_radius_bottom_left = 8
	pbs.corner_radius_bottom_right = 8
	_player_block_badge.add_theme_stylebox_override("panel", pbs)
	player_area.add_child(_player_block_badge)

	_player_block_label = Label.new()
	_player_block_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_player_block_label.add_theme_font_size_override("font_size", 15)
	_player_block_badge.add_child(_player_block_label)

	_player_hp_bar = ProgressBar.new()
	_player_hp_bar.position = Vector2(18, 244)
	_player_hp_bar.size = Vector2(200, 24)
	_player_hp_bar.show_percentage = false
	var hbg := StyleBoxFlat.new()
	hbg.bg_color = Color(0.14, 0.08, 0.08, 0.95)
	hbg.corner_radius_top_left = 6
	hbg.corner_radius_top_right = 6
	hbg.corner_radius_bottom_left = 6
	hbg.corner_radius_bottom_right = 6
	var hfill := StyleBoxFlat.new()
	hfill.bg_color = Color(0.22, 0.68, 0.38, 0.98)
	hfill.corner_radius_top_left = 6
	hfill.corner_radius_top_right = 6
	hfill.corner_radius_bottom_left = 6
	hfill.corner_radius_bottom_right = 6
	_player_hp_bar.add_theme_stylebox_override("background", hbg)
	_player_hp_bar.add_theme_stylebox_override("fill", hfill)
	player_area.add_child(_player_hp_bar)

	_player_hp_label = Label.new()
	_player_hp_label.position = _player_hp_bar.position
	_player_hp_label.size = _player_hp_bar.size
	_player_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_player_hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_player_hp_label.add_theme_font_size_override("font_size", 13)
	player_area.add_child(_player_hp_label)

	_player_status_box = HBoxContainer.new()
	_player_status_box.position = Vector2(0, 276)
	_player_status_box.size = Vector2(236, 30)
	_player_status_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_player_status_box.add_theme_constant_override("separation", 6)
	player_area.add_child(_player_status_box)

	_player_popup_layer = Control.new()
	_player_popup_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_player_popup_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_area.add_child(_player_popup_layer)

	# Right: Enemy Formation Container
	_enemy_container = HBoxContainer.new()
	_enemy_container.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_enemy_container.offset_left = -640
	_enemy_container.offset_top = 86
	_enemy_container.offset_right = -56
	_enemy_container.offset_bottom = 430
	_enemy_container.alignment = BoxContainer.ALIGNMENT_CENTER
	_enemy_container.add_theme_constant_override("separation", 38)
	add_child(_enemy_container)

	# === BOTTOM HAND & PILES AREA ===
	var bottom_bar_bg := ColorRect.new()
	bottom_bar_bg.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom_bar_bg.offset_top = -188
	bottom_bar_bg.color = Color(0.04, 0.05, 0.05, 0.72)
	bottom_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bottom_bar_bg)

	# Energy Orb (Bottom-Left)
	var energy_orb := Panel.new()
	energy_orb.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	energy_orb.offset_left = 30
	energy_orb.offset_top = -222
	energy_orb.offset_right = 128
	energy_orb.offset_bottom = -124
	var eos := StyleBoxFlat.new()
	eos.bg_color = Color(0.11, 0.34, 0.24, 0.98)
	eos.border_width_left = 4
	eos.border_width_top = 4
	eos.border_width_right = 4
	eos.border_width_bottom = 4
	eos.border_color = Color(0.95, 0.80, 0.36, 1.0)
	eos.corner_radius_top_left = 49
	eos.corner_radius_top_right = 49
	eos.corner_radius_bottom_left = 49
	eos.corner_radius_bottom_right = 49
	eos.shadow_color = Color(0, 0, 0, 0.5)
	eos.shadow_size = 8
	energy_orb.add_theme_stylebox_override("panel", eos)
	add_child(energy_orb)

	var orb_vbox := VBoxContainer.new()
	orb_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	orb_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	orb_vbox.add_theme_constant_override("separation", -2)
	energy_orb.add_child(orb_vbox)

	_energy_label = Label.new()
	_energy_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_energy_label.add_theme_font_size_override("font_size", 28)
	_energy_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.82))
	orb_vbox.add_child(_energy_label)

	var energy_sub := Label.new()
	energy_sub.text = "瓦斯能量"
	energy_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	energy_sub.add_theme_font_size_override("font_size", 11)
	energy_sub.add_theme_color_override("font_color", Color(0.75, 0.92, 0.78))
	orb_vbox.add_child(energy_sub)

	# Draw Pile Button (Bottom-Left)
	_draw_pile_btn = Button.new()
	_draw_pile_btn.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_draw_pile_btn.offset_left = 22
	_draw_pile_btn.offset_top = -98
	_draw_pile_btn.offset_right = 152
	_draw_pile_btn.offset_bottom = -30
	_draw_pile_btn.text = "抽牌堆\n0"
	_draw_pile_btn.tooltip_text = "点击查看抽牌堆内剩余卡牌（已打乱顺序）"
	_draw_pile_btn.pressed.connect(_on_draw_pile_pressed)
	add_child(_draw_pile_btn)

	# End Turn Button (Bottom-Right)
	_end_turn_btn = Button.new()
	_end_turn_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_end_turn_btn.offset_left = -168
	_end_turn_btn.offset_top = -200
	_end_turn_btn.offset_right = -22
	_end_turn_btn.offset_bottom = -140
	_end_turn_btn.text = "结束回合 [E]"
	_end_turn_btn.add_theme_font_size_override("font_size", 18)
	var end_style := StyleBoxFlat.new()
	end_style.bg_color = Color(0.56, 0.17, 0.14, 0.98)
	end_style.border_width_left = 2
	end_style.border_width_top = 2
	end_style.border_width_right = 2
	end_style.border_width_bottom = 2
	end_style.border_color = Color(0.98, 0.80, 0.36, 1.0)
	end_style.corner_radius_top_left = 10
	end_style.corner_radius_top_right = 10
	end_style.corner_radius_bottom_left = 10
	end_style.corner_radius_bottom_right = 10
	_end_turn_btn.add_theme_stylebox_override("normal", end_style)
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	add_child(_end_turn_btn)

	# Discard & Exhaust Buttons (Bottom-Right)
	_discard_pile_btn = Button.new()
	_discard_pile_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_discard_pile_btn.offset_left = -152
	_discard_pile_btn.offset_top = -114
	_discard_pile_btn.offset_right = -22
	_discard_pile_btn.offset_bottom = -64
	_discard_pile_btn.text = "弃牌堆: 0"
	_discard_pile_btn.tooltip_text = "点击查看弃牌堆"
	_discard_pile_btn.pressed.connect(_on_discard_pile_pressed)
	add_child(_discard_pile_btn)

	_exhaust_pile_btn = Button.new()
	_exhaust_pile_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_exhaust_pile_btn.offset_left = -152
	_exhaust_pile_btn.offset_top = -56
	_exhaust_pile_btn.offset_right = -22
	_exhaust_pile_btn.offset_bottom = -16
	_exhaust_pile_btn.text = "消耗堆: 0"
	_exhaust_pile_btn.tooltip_text = "点击查看本场已消耗卡牌"
	_exhaust_pile_btn.pressed.connect(_on_exhaust_pile_pressed)
	add_child(_exhaust_pile_btn)

	# Hand Container (Bottom-Center)
	_hand_area = Control.new()
	_hand_area.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hand_area.offset_left = 170
	_hand_area.offset_right = -180
	_hand_area.offset_top = -268
	_hand_area.offset_bottom = 0
	_hand_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hand_area)

	# Turn Banner Overlay
	_turn_banner = PanelContainer.new()
	_turn_banner.set_anchors_preset(Control.PRESET_CENTER)
	_turn_banner.offset_left = -240
	_turn_banner.offset_right = 240
	_turn_banner.offset_top = -36
	_turn_banner.offset_bottom = 36
	_turn_banner.visible = false
	_turn_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_turn_banner.z_index = 90
	var bns := StyleBoxFlat.new()
	bns.bg_color = Color(0.06, 0.09, 0.08, 0.94)
	bns.border_width_top = 3
	bns.border_width_bottom = 3
	bns.border_color = Color(0.95, 0.80, 0.36, 1.0)
	_turn_banner.add_theme_stylebox_override("panel", bns)
	add_child(_turn_banner)

	_turn_banner_label = Label.new()
	_turn_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_turn_banner_label.add_theme_font_size_override("font_size", 26)
	_turn_banner_label.add_theme_color_override("font_color", Color(0.98, 0.88, 0.56))
	_turn_banner.add_child(_turn_banner_label)

	# Targeting Arrow Overlay
	_targeting_arrow = TargetingArrow.new()
	add_child(_targeting_arrow)

	# Combat Pixel VFX Effects Layer
	_vfx_player = VfxPlayer.new()
	add_child(_vfx_player)

	# Pile Viewer Popup
	_pile_popup = PileViewerPopup.new()
	add_child(_pile_popup)


func start_battle() -> void:
	battle_ended = false
	is_resolving = false
	turn_number = 0
	player_block = 0
	player_strength = 0
	player_vulnerable = 0
	player_weak = 0
	player_metallicize = 0
	player_extra_draw = 0
	max_energy = GameState.BASE_ENERGY

	var bg_path := GameState.get_layer_bg_path()
	if ResourceLoader.exists(bg_path):
		_bg_rect.texture = load(bg_path)
	_configure_ambient_particles(GameState.current_layer)

	var node_type: String = GameState.active_node.get("type", ExpeditionMapGenerator.NODE_BATTLE)
	_layer_label.text = "%s · %s" % [
		GameState.get_expedition_name(),
		ExpeditionMapGenerator.get_node_label(node_type)
	]
	_deck_btn.text = "总牌组 (%d)" % GameState.master_deck.size()
	_refresh_bgm_button()

	# Spawn enemies
	for child in _enemy_container.get_children():
		child.queue_free()
	enemy_views.clear()
	enemies = EnemyDatabase.create_encounter(GameState.current_layer, node_type)
	for edata in enemies:
		var ev := EnemyView.new()
		ev.setup(edata)
		ev.enemy_clicked.connect(_on_enemy_clicked)
		_enemy_container.add_child(ev)
		enemy_views.append(ev)

	_select_default_enemy()
	deck_manager.init_from_master_deck(GameState.master_deck)
	_refresh_player_ui()
	_refresh_all_enemies()

	_begin_player_turn()


func _begin_player_turn() -> void:
	if battle_ended:
		return
	turn_number += 1
	is_player_turn = true
	is_resolving = false
	player_block = 0
	energy = max_energy
	selected_card_view = null
	dragging_card_view = null
	_targeting_arrow.hide_arrow()

	var draw_count := GameState.BASE_DRAW_COUNT + player_extra_draw
	var drawn := deck_manager.draw_cards(draw_count)
	for c in drawn:
		_create_hand_card_view(c)

	_turn_label.text = "第 %d 回合" % turn_number
	_end_turn_btn.disabled = false
	_refresh_player_ui()
	_refresh_hand_cards()
	_layout_hand()
	_set_log("你的回合！拖拽卡牌或点击卡牌/目标发动攻势。")
	_show_turn_banner("第 %d 回合 · 调查兵团行动" % turn_number)


func _create_hand_card_view(card: CardData) -> void:
	var cv := CardView.new()
	cv.setup(card, "hand")
	cv.position = Vector2(-120, 120)
	cv.card_clicked.connect(_on_hand_card_clicked)
	cv.card_drag_started.connect(_on_card_drag_started)
	cv.card_drag_moved.connect(_on_card_drag_moved)
	cv.card_drag_ended.connect(_on_card_drag_ended)
	cv.card_hover_changed.connect(_on_hand_card_hover_changed)
	_hand_area.add_child(cv)
	hand_views.append(cv)


func _layout_hand() -> void:
	var count := hand_views.size()
	if count == 0:
		return
	var area_w := maxf(_hand_area.size.x, 760.0)
	var spacing := minf(148.0, (area_w - CardView.CARD_SIZE.x) / maxf(1.0, float(count - 1)))
	var total_w := spacing * float(count - 1) + CardView.CARD_SIZE.x
	var start_x := (area_w - total_w) * 0.5
	var mid := float(count - 1) * 0.5

	for i in count:
		var cv: CardView = hand_views[i]
		if cv == dragging_card_view:
			continue
		var offset_from_mid := float(i) - mid
		var target_x := start_x + spacing * float(i)
		var arc_y := absf(offset_from_mid) * absf(offset_from_mid) * 2.4
		var base_y := 18.0 + arc_y
		var target_rot := offset_from_mid * 2.2
		var target_scale := Vector2.ONE
		var target_z := i + 1

		if cv == selected_card_view:
			base_y = -24.0
			target_rot = 0.0
			target_scale = Vector2(1.10, 1.10)
			target_z = 60
		elif cv.is_hovered and dragging_card_view == null:
			base_y = -18.0
			target_rot = 0.0
			target_scale = Vector2(1.12, 1.12)
			target_z = 55

		cv.z_index = target_z
		var tw := cv.create_tween()
		tw.set_parallel(true)
		tw.tween_property(cv, "position", Vector2(target_x, base_y), 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(cv, "rotation_degrees", target_rot, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(cv, "scale", target_scale, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _refresh_hand_cards() -> void:
	var target_vuln := 0
	if selected_enemy_view != null and selected_enemy_view.enemy_data != null and selected_enemy_view.enemy_data.is_alive():
		target_vuln = selected_enemy_view.enemy_data.vulnerable
	for cv in hand_views:
		var can_play := is_player_turn and not is_resolving and not battle_ended and energy >= cv.card_data.cost
		cv.set_playable(can_play)
		cv.set_selected(cv == selected_card_view)
		cv.refresh_visuals(player_strength, player_weak, target_vuln)


func _on_hand_card_hover_changed(_cv: CardView, _hovered: bool) -> void:
	if dragging_card_view == null:
		_layout_hand()


func _on_hand_card_clicked(cv: CardView) -> void:
	if not is_player_turn or is_resolving or battle_ended:
		return
	if energy < cv.card_data.cost:
		_set_log("瓦斯能量不足，无法打出【%s】！" % cv.card_data.get_display_title())
		return

	if selected_card_view == cv:
		# Second click plays immediately if non-targeted OR only 1 alive enemy
		if cv.card_data.target_type != CardData.TARGET_SINGLE_ENEMY:
			_play_card(cv, null)
		else:
			var alive := _get_alive_enemy_views()
			if alive.size() == 1:
				_play_card(cv, alive[0])
			elif selected_enemy_view != null and selected_enemy_view.enemy_data.is_alive():
				_play_card(cv, selected_enemy_view)
		return

	selected_card_view = cv
	_refresh_hand_cards()
	_layout_hand()
	if cv.card_data.target_type == CardData.TARGET_SINGLE_ENEMY:
		_set_log("已选中【%s】：点击目标巨人出牌，或再次点击攻击当前锁定目标。" % cv.card_data.get_display_title())
	else:
		_set_log("已选中【%s】：再次点击或向上拖拽即可发动！" % cv.card_data.get_display_title())


func _on_card_drag_started(cv: CardView) -> void:
	if not is_player_turn or is_resolving or battle_ended or energy < cv.card_data.cost:
		cv.is_dragging = false
		return
	dragging_card_view = cv
	selected_card_view = cv
	cv.z_index = 80
	cv.rotation_degrees = 0.0
	cv.scale = Vector2(1.06, 1.06)
	_refresh_hand_cards()


func _on_card_drag_moved(cv: CardView, global_pos: Vector2) -> void:
	if dragging_card_view != cv:
		return
	if cv.card_data.target_type == CardData.TARGET_SINGLE_ENEMY:
		var from_pt := cv.global_position + cv.size * 0.5
		var hovered_enemy := _find_enemy_at_global_pos(global_pos)
		if hovered_enemy != null:
			_set_selected_enemy(hovered_enemy)
			_targeting_arrow.show_arrow(from_pt, hovered_enemy.get_hit_center_global(), true)
		else:
			_targeting_arrow.show_arrow(from_pt, global_pos, false)
	else:
		cv.global_position = global_pos - cv.size * 0.5


func _on_card_drag_ended(cv: CardView, global_pos: Vector2) -> void:
	if dragging_card_view != cv:
		return
	dragging_card_view = null
	_targeting_arrow.hide_arrow()

	if cv.card_data.target_type == CardData.TARGET_SINGLE_ENEMY:
		var target := _find_enemy_at_global_pos(global_pos)
		if target == null and global_pos.y < HAND_PLAY_LINE_Y:
			var alive := _get_alive_enemy_views()
			if alive.size() == 1:
				target = alive[0]
		if target != null and target.enemy_data.is_alive():
			_play_card(cv, target)
			return
	else:
		if global_pos.y < HAND_PLAY_LINE_Y:
			_play_card(cv, null)
			return

	selected_card_view = null
	_refresh_hand_cards()
	_layout_hand()


func _on_enemy_clicked(ev: EnemyView) -> void:
	if not ev.enemy_data.is_alive():
		return
	_set_selected_enemy(ev)
	if is_player_turn and not is_resolving and not battle_ended and selected_card_view != null:
		if selected_card_view.card_data.target_type == CardData.TARGET_SINGLE_ENEMY:
			if energy >= selected_card_view.card_data.cost:
				_play_card(selected_card_view, ev)


func _find_enemy_at_global_pos(gpos: Vector2) -> EnemyView:
	for ev in enemy_views:
		if ev.enemy_data.is_alive():
			var rect := Rect2(ev.global_position - Vector2(12, 12), ev.size + Vector2(24, 24))
			if rect.has_point(gpos):
				return ev
	return null


func _play_card(cv: CardView, target_enemy: EnemyView) -> void:
	if battle_ended or is_resolving or not is_player_turn:
		return
	var card: CardData = cv.card_data
	if energy < card.cost:
		return
	if card.target_type == CardData.TARGET_SINGLE_ENEMY:
		if target_enemy == null or not target_enemy.enemy_data.is_alive():
			return

	is_resolving = true
	energy -= card.cost
	GameState.cards_played_total += 1
	selected_card_view = null
	dragging_card_view = null
	_targeting_arrow.hide_arrow()

	# Remove from hand logically & visually
	deck_manager.play_card_from_hand(card)
	hand_views.erase(cv)
	cv.queue_free()

	_set_log("发动【%s】！" % card.get_display_title())
	_execute_card_effects(card, target_enemy)

	_refresh_player_ui()
	_refresh_all_enemies()
	_select_default_enemy_if_needed()
	_refresh_hand_cards()
	_layout_hand()

	if GameState.player_hp <= 0:
		_trigger_defeat()
		return
	if _get_alive_enemy_views().is_empty():
		_trigger_victory()
		return

	is_resolving = false
	_refresh_hand_cards()


func _execute_card_effects(card: CardData, target_enemy: EnemyView) -> void:
	var attack_vfx := _pick_attack_vfx(card.id)
	var played_sfx_once := false
	for eff in card.effects:
		var op: String = eff.get("op", "")
		var amount: int = int(eff.get("amount", 0))
		match op:
			"damage", "pierce_damage":
				var pierce := (op == "pierce_damage")
				var hits := int(eff.get("hits", 1))
				if target_enemy != null and target_enemy.enemy_data.is_alive():
					_vfx_player.play_vfx(attack_vfx, target_enemy.get_hit_center_global(), 1.0, false, not played_sfx_once)
					played_sfx_once = true
					for _h in hits:
						if not target_enemy.enemy_data.is_alive():
							break
						var dmg := CardData.calc_damage(amount, player_strength, player_weak, target_enemy.enemy_data.vulnerable)
						var was_alive := target_enemy.enemy_data.is_alive()
						var res := target_enemy.enemy_data.take_damage(dmg, pierce)
						target_enemy.play_hit_shake()
						if res["hp_loss"] > 0:
							target_enemy.spawn_float_text("-%d" % res["hp_loss"], Color(1.0, 0.34, 0.28))
						else:
							target_enemy.spawn_float_text("格挡!", Color(0.55, 0.85, 1.0))
						if was_alive and not target_enemy.enemy_data.is_alive():
							GameState.titans_slain += 1
			"damage_all":
				var hits := int(eff.get("hits", 1))
				for _h in hits:
					for ev in _get_alive_enemy_views():
						_vfx_player.play_vfx(attack_vfx, ev.get_hit_center_global(), 1.05, false, not played_sfx_once)
						played_sfx_once = true
						var dmg := CardData.calc_damage(amount, player_strength, player_weak, ev.enemy_data.vulnerable)
						var was_alive := ev.enemy_data.is_alive()
						var res := ev.enemy_data.take_damage(dmg, false)
						ev.play_hit_shake()
						if res["hp_loss"] > 0:
							ev.spawn_float_text("-%d" % res["hp_loss"], Color(1.0, 0.34, 0.28))
						else:
							ev.spawn_float_text("格挡!", Color(0.55, 0.85, 1.0))
						if was_alive and not ev.enemy_data.is_alive():
							GameState.titans_slain += 1
			"block":
				player_block += amount
				_vfx_player.play_vfx("holy_shield", _get_player_center_global(), 0.95, false, not played_sfx_once)
				played_sfx_once = true
				_spawn_player_float_text("+%d 格挡" % amount, Color(0.45, 0.84, 1.0))
			"draw":
				var drawn := deck_manager.draw_cards(amount)
				for c in drawn:
					_create_hand_card_view(c)
			"energy":
				energy += amount
				_vfx_player.play_vfx("cast_gather", _get_player_center_global(), 0.9, false, not played_sfx_once)
				played_sfx_once = true
				_spawn_player_float_text("+%d 瓦斯" % amount, Color(0.98, 0.88, 0.36))
			"strength":
				player_strength += amount
				_vfx_player.play_vfx("cast_gather", _get_player_center_global(), 1.0, false, not played_sfx_once)
				played_sfx_once = true
				_spawn_player_float_text("力量 +%d" % amount, Color(1.0, 0.65, 0.25))
			"vulnerable":
				if target_enemy != null and target_enemy.enemy_data.is_alive():
					target_enemy.enemy_data.vulnerable += amount
					target_enemy.spawn_float_text("易伤 +%d" % amount, Color(0.98, 0.38, 0.45))
			"weak":
				if target_enemy != null and target_enemy.enemy_data.is_alive():
					target_enemy.enemy_data.weak += amount
					target_enemy.spawn_float_text("虚弱 +%d" % amount, Color(0.74, 0.56, 1.0))
			"vulnerable_all":
				for ev in _get_alive_enemy_views():
					if not played_sfx_once:
						_vfx_player.play_vfx("cast_gather", ev.get_hit_center_global(), 0.85, false, true)
						played_sfx_once = true
					ev.enemy_data.vulnerable += amount
					ev.spawn_float_text("易伤 +%d" % amount, Color(0.98, 0.38, 0.45))
			"weak_all":
				for ev in _get_alive_enemy_views():
					ev.enemy_data.weak += amount
					ev.spawn_float_text("虚弱 +%d" % amount, Color(0.74, 0.56, 1.0))
			"heal":
				var healed := GameState.heal_player(amount)
				_vfx_player.play_vfx("cast_gather", _get_player_center_global(), 0.95, false, not played_sfx_once)
				played_sfx_once = true
				_spawn_player_float_text("+%d 生命" % healed, Color(0.42, 0.96, 0.56))
			"self_damage":
				GameState.set_player_hp(GameState.player_hp - amount)
				_play_player_hit_shake()
				_spawn_player_float_text("-%d 反噬" % amount, Color(1.0, 0.28, 0.35))
			"metallicize":
				player_metallicize += amount
				_vfx_player.play_vfx("holy_shield", _get_player_center_global(), 1.0, false, not played_sfx_once)
				played_sfx_once = true
				_spawn_player_float_text("壁垒 +%d" % amount, Color(0.60, 0.90, 1.0))
			"extra_draw":
				player_extra_draw += amount
				_spawn_player_float_text("抽牌 +%d/回合" % amount, Color(0.98, 0.85, 0.42))


func _on_end_turn_pressed() -> void:
	if not is_player_turn or is_resolving or battle_ended:
		return
	_end_player_turn()


func _end_player_turn() -> void:
	is_player_turn = false
	is_resolving = true
	_end_turn_btn.disabled = true
	selected_card_view = null
	dragging_card_view = null
	_targeting_arrow.hide_arrow()

	# End-of-turn player powers
	if player_metallicize > 0:
		player_block += player_metallicize
		_spawn_player_float_text("+%d 壁垒" % player_metallicize, Color(0.48, 0.85, 1.0))

	# Player Weak ticks down after player's attacking turn
	if player_weak > 0:
		player_weak -= 1

	# Discard remaining hand
	deck_manager.discard_hand()
	for cv in hand_views:
		cv.queue_free()
	hand_views.clear()

	_refresh_player_ui()
	_run_enemy_turn()


func _run_enemy_turn() -> void:
	if battle_ended:
		return
	var had_player_vuln_before_enemies := player_vulnerable > 0
	_set_log("敌方回合：巨人正在发动攻击！")
	_show_turn_banner("敌方回合 · 巨人来袭")
	await get_tree().create_timer(0.42).timeout

	for ev in enemy_views:
		if battle_ended or not is_inside_tree():
			return
		var edata: EnemyData = ev.enemy_data
		if not edata.is_alive():
			continue

		# Enemy block resets at start of its own turn
		edata.block = 0
		var intent: Dictionary = edata.current_intent
		var itype: String = intent.get("type", "attack")
		var label: String = intent.get("label", "行动")
		_set_log("%s 发动【%s】！" % [edata.enemy_name, label])

		match itype:
			"attack", "heavy_attack":
				ev.play_attack_lunge()
				var dmg := CardData.calc_damage(int(intent.get("damage", 8)), edata.strength, edata.weak, player_vulnerable)
				_vfx_player.play_vfx("flame_slash" if itype == "heavy_attack" else "hit_burst", _get_player_center_global(), 1.0, true, true)
				_damage_player(dmg)
			"multi_attack":
				var hits := int(intent.get("hits", 2))
				for _h in hits:
					if battle_ended:
						break
					ev.play_attack_lunge()
					var dmg := CardData.calc_damage(int(intent.get("damage", 4)), edata.strength, edata.weak, player_vulnerable)
					_vfx_player.play_vfx("hit_burst", _get_player_center_global(), 0.85, true, true)
					_damage_player(dmg)
					await get_tree().create_timer(0.20).timeout
			"defend":
				var blk := int(intent.get("block", 10))
				edata.block += blk
				_vfx_player.play_vfx("holy_shield", ev.get_hit_center_global(), 0.95, false, true)
				ev.spawn_float_text("+%d 格挡" % blk, Color(0.48, 0.84, 1.0))
			"buff":
				var s := int(intent.get("strength", 2))
				var blk := int(intent.get("block", 0))
				edata.strength += s
				_vfx_player.play_vfx("cast_gather", ev.get_hit_center_global(), 0.95, false, true)
				ev.spawn_float_text("力量 +%d" % s, Color(1.0, 0.72, 0.25))
				if blk > 0:
					edata.block += blk
			"attack_defend":
				ev.play_attack_lunge()
				var dmg := CardData.calc_damage(int(intent.get("damage", 8)), edata.strength, edata.weak, player_vulnerable)
				_vfx_player.play_vfx("hit_burst", _get_player_center_global(), 0.95, true, true)
				_damage_player(dmg)
				var blk := int(intent.get("block", 8))
				edata.block += blk
				_vfx_player.play_vfx("holy_shield", ev.get_hit_center_global(), 0.85, false, false)
				ev.spawn_float_text("+%d 格挡" % blk, Color(0.48, 0.84, 1.0))
			"attack_debuff":
				ev.play_attack_lunge()
				var dmg := CardData.calc_damage(int(intent.get("damage", 7)), edata.strength, edata.weak, player_vulnerable)
				_vfx_player.play_vfx("hit_burst", _get_player_center_global(), 0.95, true, true)
				_damage_player(dmg)
				var v_amt := int(intent.get("vulnerable", 0))
				var w_amt := int(intent.get("weak", 0))
				if v_amt > 0:
					player_vulnerable += v_amt
					_spawn_player_float_text("易伤 +%d" % v_amt, Color(1.0, 0.36, 0.45))
				if w_amt > 0:
					player_weak += w_amt
					_spawn_player_float_text("虚弱 +%d" % w_amt, Color(0.75, 0.56, 1.0))

		# Decay enemy's own debuffs and roll next intent
		if edata.vulnerable > 0:
			edata.vulnerable -= 1
		if edata.weak > 0:
			edata.weak -= 1
		edata.roll_next_intent()

		_refresh_player_ui()
		_refresh_all_enemies()

		if GameState.player_hp <= 0:
			_trigger_defeat()
			return

		await get_tree().create_timer(0.42).timeout

	if had_player_vuln_before_enemies and player_vulnerable > 0:
		player_vulnerable -= 1

	_refresh_player_ui()
	_refresh_all_enemies()
	_begin_player_turn()


func _damage_player(amount: int) -> void:
	var blocked := 0
	var hp_loss := amount
	if player_block > 0:
		blocked = mini(player_block, amount)
		player_block -= blocked
		hp_loss = amount - blocked
	if hp_loss > 0:
		GameState.set_player_hp(GameState.player_hp - hp_loss)
		_play_player_hit_shake()
		_spawn_player_float_text("-%d" % hp_loss, Color(1.0, 0.25, 0.25))
	else:
		_spawn_player_float_text("完全格挡!", Color(0.55, 0.88, 1.0))


func _trigger_victory() -> void:
	if battle_ended:
		return
	battle_ended = true
	is_player_turn = false
	_end_turn_btn.disabled = true
	GameState.battles_won += 1
	GameState.mark_active_node_cleared()
	_set_log("胜利！巨人已被彻底讨伐！")
	_show_turn_banner("讨伐成功！准备领取战利品")
	await get_tree().create_timer(0.85).timeout
	if is_inside_tree():
		battle_won.emit()


func _trigger_defeat() -> void:
	if battle_ended:
		return
	battle_ended = true
	is_player_turn = false
	_end_turn_btn.disabled = true
	_set_log("调查兵团阵亡……")
	_show_turn_banner("壁外调查失败")
	await get_tree().create_timer(0.85).timeout
	if is_inside_tree():
		battle_lost.emit()


func _select_default_enemy() -> void:
	for ev in enemy_views:
		if ev.enemy_data.is_alive():
			_set_selected_enemy(ev)
			return
	selected_enemy_view = null


func _select_default_enemy_if_needed() -> void:
	if selected_enemy_view == null or not selected_enemy_view.enemy_data.is_alive():
		_select_default_enemy()


func _set_selected_enemy(ev: EnemyView) -> void:
	selected_enemy_view = ev
	for item in enemy_views:
		item.set_targeted(item == ev)
	_refresh_hand_cards()


func _get_alive_enemy_views() -> Array[EnemyView]:
	var alive: Array[EnemyView] = []
	for ev in enemy_views:
		if ev.enemy_data != null and ev.enemy_data.is_alive():
			alive.append(ev)
	return alive


func _refresh_all_enemies() -> void:
	for ev in enemy_views:
		ev.refresh(player_vulnerable)


func _refresh_player_ui() -> void:
	_player_hp_bar.max_value = GameState.player_max_hp
	_player_hp_bar.value = GameState.player_hp
	_player_hp_label.text = "HP %d / %d" % [GameState.player_hp, GameState.player_max_hp]
	_player_block_badge.visible = player_block > 0
	if player_block > 0:
		_player_block_label.text = "🛡 %d" % player_block
	_energy_label.text = "%d/%d" % [energy, max_energy]

	for ch in _player_status_box.get_children():
		ch.queue_free()
	if player_strength != 0:
		_add_player_chip("力量 %+d" % player_strength, Color(1.0, 0.65, 0.25), "所有攻击伤害 +%d" % player_strength)
	if player_metallicize > 0:
		_add_player_chip("壁垒 %d" % player_metallicize, Color(0.45, 0.85, 1.0), "每回合结束获得 %d 点格挡" % player_metallicize)
	if player_extra_draw > 0:
		_add_player_chip("增援 +%d" % player_extra_draw, Color(0.95, 0.85, 0.42), "每回合额外抽 %d 张牌" % player_extra_draw)
	if player_vulnerable > 0:
		_add_player_chip("易伤 %d" % player_vulnerable, Color(1.0, 0.32, 0.38), "受到伤害提高 50%%（剩余 %d 回合）" % player_vulnerable)
	if player_weak > 0:
		_add_player_chip("虚弱 %d" % player_weak, Color(0.74, 0.56, 1.0), "攻击伤害降低 25%%（剩余 %d 回合）" % player_weak)


func _add_player_chip(txt: String, col: Color, tip: String) -> void:
	var p := PanelContainer.new()
	p.tooltip_text = tip
	var s := StyleBoxFlat.new()
	s.bg_color = Color(col.r * 0.24, col.g * 0.24, col.b * 0.24, 0.95)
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
	_player_status_box.add_child(p)


func _update_pile_counters() -> void:
	_draw_pile_btn.text = "抽牌堆\n%d 张" % deck_manager.draw_pile.size()
	_discard_pile_btn.text = "弃牌堆: %d" % deck_manager.discard_pile.size()
	_exhaust_pile_btn.text = "消耗堆: %d" % deck_manager.exhaust_pile.size()


func _on_deck_reshuffled(count: int) -> void:
	_set_log("抽牌堆已空，将弃牌堆 %d 张牌重新洗入抽牌堆！" % count)


func _on_draw_pile_pressed() -> void:
	_pile_popup.open_cards("抽牌堆", "按牌名排序展示（不透露实际抽牌顺序）", deck_manager.get_draw_pile_sorted(), false)


func _on_discard_pile_pressed() -> void:
	_pile_popup.open_cards("弃牌堆", "抽牌堆耗尽时将自动洗回抽牌堆", deck_manager.discard_pile, false)


func _on_exhaust_pile_pressed() -> void:
	_pile_popup.open_cards("消耗堆", "本场战斗已消耗或已发动的能力牌", deck_manager.exhaust_pile, false)


func _spawn_player_float_text(txt: String, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.position = Vector2(randf_range(35, 110), 95)
	lbl.z_index = 60
	_player_popup_layer.add_child(lbl)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 54.0, 0.78).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.78).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)


func _play_player_hit_shake() -> void:
	var orig := _player_portrait.position
	var tw := create_tween()
	tw.tween_property(_player_portrait, "modulate", Color(1.4, 0.45, 0.45, 1.0), 0.06)
	tw.tween_property(_player_portrait, "position", orig + Vector2(-10, 0), 0.05)
	tw.tween_property(_player_portrait, "position", orig + Vector2(10, 0), 0.05)
	tw.tween_property(_player_portrait, "position", orig, 0.05)
	tw.parallel().tween_property(_player_portrait, "modulate", Color.WHITE, 0.12)


func _show_turn_banner(txt: String) -> void:
	_turn_banner_label.text = txt
	_turn_banner.visible = true
	_turn_banner.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_turn_banner, "modulate:a", 1.0, 0.14)
	tw.tween_interval(0.55)
	tw.tween_property(_turn_banner, "modulate:a", 0.0, 0.22)
	tw.tween_callback(func(): _turn_banner.visible = false)


func _set_log(txt: String) -> void:
	_log_label.text = txt


func _refresh_bgm_button() -> void:
	var title := AudioManager.get_now_playing_title()
	if title == "":
		_bgm_btn.visible = false
		return
	_bgm_btn.visible = true
	if AudioManager.is_muted():
		_bgm_btn.text = "🔇 BGM 已静音"
		_bgm_btn.tooltip_text = "点击恢复播放：%s" % title
	else:
		_bgm_btn.text = "♪ %s" % title.split("（")[0]
		_bgm_btn.tooltip_text = "正在播放：%s（点击静音）" % title


func _on_bgm_btn_pressed() -> void:
	AudioManager.toggle_mute()
	_refresh_bgm_button()


func _get_player_center_global() -> Vector2:
	return _player_portrait.global_position + _player_portrait.size * 0.5


func _pick_attack_vfx(card_id: String) -> String:
	match card_id:
		"thunder_spear", "armor_pierce", "sasha_snipe":
			return "thunder_spark"
		"levi_spin", "attack_titan_punch", "forest_ambush":
			return "flame_slash"
		_:
			return "slash"


func _configure_ambient_particles(layer: int) -> void:
	if _ambient_particles == null:
		return
	match layer:
		1:
			# Sunlit emerald-gold forest motes
			_ambient_particles.color = Color(0.76, 0.96, 0.62, 0.42)
			_ambient_particles.direction = Vector2(0.3, -0.5)
			_ambient_particles.gravity = Vector2(4.0, -6.0)
		2:
			# Twilight ash & wind motes
			_ambient_particles.color = Color(0.80, 0.78, 0.92, 0.36)
			_ambient_particles.direction = Vector2(-1.0, 0.25)
			_ambient_particles.gravity = Vector2(-18.0, 8.0)
		_:
			# Rising fiery Shiganshina embers
			_ambient_particles.color = Color(1.0, 0.48, 0.16, 0.62)
			_ambient_particles.direction = Vector2(0.2, -1.0)
			_ambient_particles.gravity = Vector2(8.0, -34.0)


func _unhandled_input(event: InputEvent) -> void:
	if _pile_popup.visible:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		if selected_card_view != null or dragging_card_view != null:
			selected_card_view = null
			dragging_card_view = null
			_targeting_arrow.hide_arrow()
			_refresh_hand_cards()
			_layout_hand()
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_E:
			_on_end_turn_pressed()
			get_viewport().set_input_as_handled()
