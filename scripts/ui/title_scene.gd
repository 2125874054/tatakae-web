class_name TitleScene
extends Control

signal start_game_requested

var _codex_popup: PileViewerPopup
var _help_overlay: Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _build_ui() -> void:
	# Background AoT banner
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg/bg_title.jpg"):
		bg.texture = load("res://assets/art/bg/bg_title.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.03, 0.04, 0.05, 0.46)
	add_child(shade)

	var root_center := CenterContainer.new()
	root_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root_center)

	var main_panel := PanelContainer.new()
	main_panel.custom_minimum_size = Vector2(780, 560)
	var mps := StyleBoxFlat.new()
	mps.bg_color = Color(0.06, 0.08, 0.07, 0.90)
	mps.border_width_left = 3
	mps.border_width_top = 3
	mps.border_width_right = 3
	mps.border_width_bottom = 3
	mps.border_color = Color(0.82, 0.68, 0.34, 0.92)
	mps.corner_radius_top_left = 16
	mps.corner_radius_top_right = 16
	mps.corner_radius_bottom_left = 16
	mps.corner_radius_bottom_right = 16
	mps.content_margin_left = 36
	mps.content_margin_right = 36
	mps.content_margin_top = 28
	mps.content_margin_bottom = 28
	main_panel.add_theme_stylebox_override("panel", mps)
	root_center.add_child(main_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	main_panel.add_child(vbox)

	# Emblem + Character Trio Banner
	var hero_row := HBoxContainer.new()
	hero_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hero_row.add_theme_constant_override("separation", 22)
	vbox.add_child(hero_row)

	hero_row.add_child(_make_avatar("res://assets/art/characters/mikasa.webp"))
	hero_row.add_child(_make_avatar("res://assets/art/characters/eren.webp"))

	var emblem := TextureRect.new()
	emblem.custom_minimum_size = Vector2(92, 92)
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists("res://assets/art/ui/wings_of_freedom.png"):
		emblem.texture = load("res://assets/art/ui/wings_of_freedom.png")
	hero_row.add_child(emblem)

	hero_row.add_child(_make_avatar("res://assets/art/characters/levi.webp"))
	hero_row.add_child(_make_avatar("res://assets/art/characters/erwin.webp"))

	# Game Title
	var title := Label.new()
	title.text = "塔 塔 开"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(0.98, 0.85, 0.44))
	title.add_theme_color_override("font_outline_color", Color(0.15, 0.06, 0.04))
	title.add_theme_constant_override("outline_size", 6)
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "《进击的巨人》主题 Roguelike 卡牌构筑 · 献出心脏！"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color(0.86, 0.90, 0.84))
	vbox.add_child(subtitle)

	# 3 Expedition Layers Overview
	var layers_row := HBoxContainer.new()
	layers_row.alignment = BoxContainer.ALIGNMENT_CENTER
	layers_row.add_theme_constant_override("separation", 14)
	vbox.add_child(layers_row)

	for l in range(1, GameState.MAX_LAYERS + 1):
		var chip := PanelContainer.new()
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color(0.12, 0.17, 0.13, 0.92)
		cs.border_width_left = 1
		cs.border_width_top = 1
		cs.border_width_right = 1
		cs.border_width_bottom = 1
		cs.border_color = Color(0.68, 0.56, 0.30, 0.78)
		cs.corner_radius_top_left = 8
		cs.corner_radius_top_right = 8
		cs.corner_radius_bottom_left = 8
		cs.corner_radius_bottom_right = 8
		cs.content_margin_left = 12
		cs.content_margin_right = 12
		cs.content_margin_top = 6
		cs.content_margin_bottom = 6
		chip.add_theme_stylebox_override("panel", cs)
		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		var l1 := Label.new()
		l1.text = ExpeditionMapGenerator.get_layer_name(l)
		l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l1.add_theme_font_size_override("font_size", 15)
		l1.add_theme_color_override("font_color", Color(0.98, 0.86, 0.48))
		cv.add_child(l1)
		var l2 := Label.new()
		l2.text = ExpeditionMapGenerator.get_layer_subtitle(l)
		l2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l2.add_theme_font_size_override("font_size", 11)
		l2.add_theme_color_override("font_color", Color(0.76, 0.80, 0.76))
		cv.add_child(l2)
		chip.add_child(cv)
		layers_row.add_child(chip)

	# CTA Buttons
	var btn_box := VBoxContainer.new()
	btn_box.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_box.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_box)

	var start_center := CenterContainer.new()
	btn_box.add_child(start_center)

	var start_btn := Button.new()
	start_btn.text = "⚔  开始第57次壁外调查"
	start_btn.custom_minimum_size = Vector2(320, 56)
	start_btn.add_theme_font_size_override("font_size", 22)
	var s_norm := StyleBoxFlat.new()
	s_norm.bg_color = Color(0.16, 0.36, 0.22, 0.98)
	s_norm.border_width_left = 3
	s_norm.border_width_top = 3
	s_norm.border_width_right = 3
	s_norm.border_width_bottom = 3
	s_norm.border_color = Color(0.98, 0.82, 0.36, 1.0)
	s_norm.corner_radius_top_left = 10
	s_norm.corner_radius_top_right = 10
	s_norm.corner_radius_bottom_left = 10
	s_norm.corner_radius_bottom_right = 10
	start_btn.add_theme_stylebox_override("normal", s_norm)
	var s_hov := s_norm.duplicate()
	s_hov.bg_color = Color(0.22, 0.46, 0.28, 1.0)
	start_btn.add_theme_stylebox_override("hover", s_hov)
	start_btn.pressed.connect(func(): start_game_requested.emit())
	start_center.add_child(start_btn)

	var sub_btns := HBoxContainer.new()
	sub_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	sub_btns.add_theme_constant_override("separation", 16)
	btn_box.add_child(sub_btns)

	var codex_btn := Button.new()
	codex_btn.text = "🃏 卡牌图鉴 (22)"
	codex_btn.custom_minimum_size = Vector2(150, 42)
	codex_btn.pressed.connect(_open_codex)
	sub_btns.add_child(codex_btn)

	var help_btn := Button.new()
	help_btn.text = "📖 玩法指南"
	help_btn.custom_minimum_size = Vector2(130, 42)
	help_btn.pressed.connect(func(): _help_overlay.visible = true)
	sub_btns.add_child(help_btn)

	if not OS.has_feature("web"):
		var quit_btn := Button.new()
		quit_btn.text = "退出游戏"
		quit_btn.custom_minimum_size = Vector2(110, 42)
		quit_btn.pressed.connect(func(): get_tree().quit())
		sub_btns.add_child(quit_btn)

	# Codex popup
	_codex_popup = PileViewerPopup.new()
	add_child(_codex_popup)

	# Help modal
	_build_help_overlay()


func _make_avatar(path: String) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(74, 74)
	p.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.10, 0.12, 0.10, 1.0)
	st.border_width_left = 2
	st.border_width_top = 2
	st.border_width_right = 2
	st.border_width_bottom = 2
	st.border_color = Color(0.78, 0.66, 0.36, 0.92)
	st.corner_radius_top_left = 37
	st.corner_radius_top_right = 37
	st.corner_radius_bottom_left = 37
	st.corner_radius_bottom_right = 37
	p.add_theme_stylebox_override("panel", st)
	var tr := TextureRect.new()
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(path):
		tr.texture = load(path)
	p.add_child(tr)
	return p


func _open_codex() -> void:
	var all_cards: Array[CardData] = []
	for cid in CardDatabase.get_all_card_ids():
		all_cards.append(CardDatabase.create_card(cid))
	_codex_popup.open_cards("调查兵团全卡牌图鉴", "包含基础、普通、罕见与稀有共 22 张进击的巨人主题卡牌", all_cards, false)


func _build_help_overlay() -> void:
	_help_overlay = Control.new()
	_help_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help_overlay.visible = false
	_help_overlay.z_index = 110
	add_child(_help_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.04, 0.04, 0.84)
	_help_overlay.add_child(dim)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help_overlay.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(720, 440)
	cc.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	panel.add_child(vb)

	var h := Label.new()
	h.text = "📖 《塔塔开》操作与战斗规则"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_theme_font_size_override("font_size", 24)
	h.add_theme_color_override("font_color", Color(0.98, 0.85, 0.46))
	vb.add_child(h)

	var body := Label.new()
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 15)
	body.text = (
		"1. 【回合与瓦斯能量】每回合自动回复 3 点瓦斯能量并抽取 5 张手牌。抽牌堆耗尽时，弃牌堆会自动洗回抽牌堆。\n" +
		"2. 【出牌操作】可按住卡牌向上拖拽（单体攻击可拖至巨人身上瞄准），也可单击选牌后再单击目标/再次单击出牌。右键可取消选牌，按 [E] 键结束回合。\n" +
		"3. 【巨人意图】每个巨人头顶实时显示下回合行动意图（⚔攻击、💥重击、🛡防御、⚡力量强化、☠施加易伤/虚弱），悬停可查看详细说明。\n" +
		"4. 【状态效果】力量：增加每次攻击伤害；易伤：受攻击伤害 +50%；虚弱：造成攻击伤害 -25%；格挡：抵消本回合伤害。\n" +
		"5. 【三层壁外调查】每场战斗胜利后可从 3 张随机卡牌中选 1 张构筑牌组（或跳过），途经兵团营地可回血或强化卡牌。依次通关第57、58、59次壁外调查并击败超大型巨人即可获胜！"
	)
	vb.add_child(body)

	var close_c := CenterContainer.new()
	vb.add_child(close_c)
	var close_b := Button.new()
	close_b.text = "知道了，准备出击！"
	close_b.custom_minimum_size = Vector2(200, 44)
	close_b.pressed.connect(func(): _help_overlay.visible = false)
	close_c.add_child(close_b)
