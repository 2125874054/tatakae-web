class_name CampScene
extends Control

signal camp_completed

var _hp_label: Label
var _status_label: Label
var _heal_btn: Button
var _upgrade_btn: Button
var _leave_btn: Button
var _forged_preview_box: CenterContainer
var _upgrade_popup: PileViewerPopup
var _confirm_overlay: Control
var _confirm_before_slot: CenterContainer
var _confirm_after_slot: CenterContainer
var _confirm_diff_label: Label
var _confirm_ok_btn: Button
var _vfx_player: VfxPlayer

var _pending_upgrade_card: CardData = null
var _action_taken: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists("res://assets/art/bg/bg_shiganshina.webp"):
		bg.texture = load("res://assets/art/bg/bg_shiganshina.webp")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.05, 0.05, 0.04, 0.78)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(700, 440)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "🔥 调查兵团前线补给营地"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(0.98, 0.82, 0.40))
	vbox.add_child(title)

	_hp_label = Label.new()
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_label.add_theme_font_size_override("font_size", 18)
	_hp_label.add_theme_color_override("font_color", Color(0.55, 0.94, 0.62))
	_hp_label.text = "当前生命：%d / %d  |  当前层：%s" % [GameState.player_hp, GameState.player_max_hp, GameState.get_expedition_name()]
	vbox.add_child(_hp_label)

	var choice_hbox := HBoxContainer.new()
	choice_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	choice_hbox.add_theme_constant_override("separation", 30)
	vbox.add_child(choice_hbox)

	var heal_amt := int(round(GameState.player_max_hp * 0.30))
	_heal_btn = Button.new()
	_heal_btn.custom_minimum_size = Vector2(270, 110)
	_heal_btn.text = "❤ 休整包扎\n恢复 %d 点生命值 (30%%)" % heal_amt
	_heal_btn.add_theme_font_size_override("font_size", 18)
	_heal_btn.pressed.connect(func(): _on_heal_pressed(heal_amt))
	choice_hbox.add_child(_heal_btn)

	_upgrade_btn = Button.new()
	_upgrade_btn.custom_minimum_size = Vector2(270, 110)
	_upgrade_btn.text = "⚒ 打磨超硬质钢刃\n强化牌组中 1 张卡牌"
	_upgrade_btn.add_theme_font_size_override("font_size", 18)
	_upgrade_btn.disabled = GameState.get_upgradable_cards().is_empty()
	_upgrade_btn.pressed.connect(_on_upgrade_pressed)
	choice_hbox.add_child(_upgrade_btn)

	_forged_preview_box = CenterContainer.new()
	_forged_preview_box.visible = false
	vbox.add_child(_forged_preview_box)

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.add_theme_color_override("font_color", Color(0.92, 0.90, 0.78))
	_status_label.text = "请选择一项营地整备行动"
	vbox.add_child(_status_label)

	_leave_btn = Button.new()
	_leave_btn.text = "返回壁外调查路线"
	_leave_btn.custom_minimum_size = Vector2(220, 44)
	_leave_btn.visible = false
	_leave_btn.pressed.connect(func(): camp_completed.emit())
	var leave_center := CenterContainer.new()
	leave_center.add_child(_leave_btn)
	vbox.add_child(leave_center)

	# Upgrade picker grid (with "Preview all upgrades" toggle!)
	_upgrade_popup = PileViewerPopup.new()
	_upgrade_popup.card_picked.connect(_on_upgrade_card_selected)
	add_child(_upgrade_popup)

	# Side-by-side upgrade confirmation modal
	_build_confirm_overlay()

	# Upgrade celebratory VFX burst layer (above modal & camp UI)
	_vfx_player = VfxPlayer.new()
	_vfx_player.z_index = 160
	add_child(_vfx_player)


func _build_confirm_overlay() -> void:
	_confirm_overlay = Control.new()
	_confirm_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.visible = false
	_confirm_overlay.z_index = 140
	_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_confirm_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.03, 0.03, 0.88)
	_confirm_overlay.add_child(dim)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(740, 480)
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.07, 0.10, 0.09, 0.97)
	ps.border_width_left = 3
	ps.border_width_top = 3
	ps.border_width_right = 3
	ps.border_width_bottom = 3
	ps.border_color = Color(0.95, 0.80, 0.36, 0.96)
	ps.corner_radius_top_left = 14
	ps.corner_radius_top_right = 14
	ps.corner_radius_bottom_left = 14
	ps.corner_radius_bottom_right = 14
	ps.content_margin_left = 28
	ps.content_margin_right = 28
	ps.content_margin_top = 24
	ps.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", ps)
	cc.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)

	var heading := Label.new()
	heading.text = "⚒ 钢刃强化确认"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color(0.98, 0.85, 0.44))
	vbox.add_child(heading)

	# Side-by-side comparison row
	var compare_row := HBoxContainer.new()
	compare_row.alignment = BoxContainer.ALIGNMENT_CENTER
	compare_row.add_theme_constant_override("separation", 34)
	vbox.add_child(compare_row)

	# Left: Before card
	var left_col := VBoxContainer.new()
	left_col.alignment = BoxContainer.ALIGNMENT_CENTER
	left_col.add_theme_constant_override("separation", 8)
	compare_row.add_child(left_col)

	var before_tag := Label.new()
	before_tag.text = "强化前"
	before_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	before_tag.add_theme_font_size_override("font_size", 15)
	before_tag.add_theme_color_override("font_color", Color(0.76, 0.78, 0.76))
	left_col.add_child(before_tag)

	_confirm_before_slot = CenterContainer.new()
	_confirm_before_slot.custom_minimum_size = Vector2(176, 244)
	left_col.add_child(_confirm_before_slot)

	# Center: Arrow
	var mid_col := VBoxContainer.new()
	mid_col.alignment = BoxContainer.ALIGNMENT_CENTER
	compare_row.add_child(mid_col)

	var arrow_lbl := Label.new()
	arrow_lbl.text = "━━▶"
	arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow_lbl.add_theme_font_size_override("font_size", 32)
	arrow_lbl.add_theme_color_override("font_color", Color(0.98, 0.82, 0.34))
	mid_col.add_child(arrow_lbl)

	# Right: After card
	var right_col := VBoxContainer.new()
	right_col.alignment = BoxContainer.ALIGNMENT_CENTER
	right_col.add_theme_constant_override("separation", 8)
	compare_row.add_child(right_col)

	var after_tag := Label.new()
	after_tag.text = "强化后 (+)"
	after_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	after_tag.add_theme_font_size_override("font_size", 16)
	after_tag.add_theme_color_override("font_color", Color(0.45, 0.96, 0.65))
	right_col.add_child(after_tag)

	_confirm_after_slot = CenterContainer.new()
	_confirm_after_slot.custom_minimum_size = Vector2(176, 244)
	right_col.add_child(_confirm_after_slot)

	# Diff highlight badge
	var diff_panel := PanelContainer.new()
	var ds := StyleBoxFlat.new()
	ds.bg_color = Color(0.10, 0.24, 0.16, 0.94)
	ds.border_width_left = 1
	ds.border_width_top = 1
	ds.border_width_right = 1
	ds.border_width_bottom = 1
	ds.border_color = Color(0.42, 0.92, 0.62, 0.85)
	ds.corner_radius_top_left = 8
	ds.corner_radius_top_right = 8
	ds.corner_radius_bottom_left = 8
	ds.corner_radius_bottom_right = 8
	ds.content_margin_left = 16
	ds.content_margin_right = 16
	ds.content_margin_top = 6
	ds.content_margin_bottom = 6
	diff_panel.add_theme_stylebox_override("panel", ds)
	var diff_center := CenterContainer.new()
	diff_center.add_child(diff_panel)
	vbox.add_child(diff_center)

	_confirm_diff_label = Label.new()
	_confirm_diff_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_confirm_diff_label.add_theme_font_size_override("font_size", 16)
	_confirm_diff_label.add_theme_color_override("font_color", Color(0.62, 0.98, 0.74))
	diff_panel.add_child(_confirm_diff_label)

	# Confirm / Back buttons
	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 26)
	vbox.add_child(btn_row)

	var back_btn := Button.new()
	back_btn.text = "↩ 返回重选"
	back_btn.custom_minimum_size = Vector2(160, 46)
	back_btn.add_theme_font_size_override("font_size", 17)
	back_btn.pressed.connect(_on_confirm_back_pressed)
	btn_row.add_child(back_btn)

	_confirm_ok_btn = Button.new()
	_confirm_ok_btn.text = "✓ 确认强化"
	_confirm_ok_btn.custom_minimum_size = Vector2(200, 46)
	_confirm_ok_btn.add_theme_font_size_override("font_size", 18)
	var ok_style := StyleBoxFlat.new()
	ok_style.bg_color = Color(0.15, 0.40, 0.24, 0.98)
	ok_style.border_width_left = 2
	ok_style.border_width_top = 2
	ok_style.border_width_right = 2
	ok_style.border_width_bottom = 2
	ok_style.border_color = Color(0.98, 0.82, 0.36, 1.0)
	ok_style.corner_radius_top_left = 9
	ok_style.corner_radius_top_right = 9
	ok_style.corner_radius_bottom_left = 9
	ok_style.corner_radius_bottom_right = 9
	_confirm_ok_btn.add_theme_stylebox_override("normal", ok_style)
	var ok_hov := ok_style.duplicate()
	ok_hov.bg_color = Color(0.20, 0.50, 0.30, 1.0)
	_confirm_ok_btn.add_theme_stylebox_override("hover", ok_hov)
	_confirm_ok_btn.pressed.connect(_on_confirm_upgrade_pressed)
	btn_row.add_child(_confirm_ok_btn)


func _on_heal_pressed(amount: int) -> void:
	if _action_taken:
		return
	_action_taken = true
	var gained := GameState.heal_player(amount)
	GameState.mark_active_node_cleared()
	_hp_label.text = "当前生命：%d / %d" % [GameState.player_hp, GameState.player_max_hp]
	_status_label.text = "休整完毕！恢复了 %d 点生命值，准备重新出发！" % gained
	_vfx_player.play_vfx("cast_gather", size * 0.5, 1.1, false, true)
	_finish_camp()


func _on_upgrade_pressed() -> void:
	if _action_taken:
		return
	var upgradable := GameState.get_upgradable_cards()
	if upgradable.is_empty():
		return
	_upgrade_popup.open_cards(
		"选择要强化的卡牌",
		"点击卡牌预览「强化前 → 强化后」对比；也可勾选右上角一键预览全部强化效果",
		upgradable,
		true,
		true
	)


func _on_upgrade_card_selected(card: CardData) -> void:
	if _action_taken or card == null or not card.can_upgrade():
		return
	_pending_upgrade_card = card
	_open_confirm_modal(card)


func _open_confirm_modal(card: CardData) -> void:
	for ch in _confirm_before_slot.get_children():
		ch.queue_free()
	for ch in _confirm_after_slot.get_children():
		ch.queue_free()

	var before_cv := CardView.new()
	before_cv.setup(card, "inspect")
	_confirm_before_slot.add_child(before_cv)

	var preview_data := card.get_upgraded_preview()
	var after_cv := CardView.new()
	after_cv.setup(preview_data, "inspect")
	after_cv.apply_upgrade_preview_highlight(card)
	_confirm_after_slot.add_child(after_cv)

	_confirm_diff_label.text = "强化收益：%s" % card.get_upgrade_diff_summary()
	_confirm_overlay.visible = true


func _on_confirm_back_pressed() -> void:
	_confirm_overlay.visible = false
	_pending_upgrade_card = null
	# Reopen upgrade grid preserving the user's "Preview all upgrades" toggle state
	var upgradable := GameState.get_upgradable_cards()
	if not upgradable.is_empty():
		_upgrade_popup.visible = true


func _on_confirm_upgrade_pressed() -> void:
	if _action_taken or _pending_upgrade_card == null:
		return
	var card := _pending_upgrade_card
	var diff_txt := card.get_upgrade_diff_summary()
	_action_taken = true
	_confirm_overlay.visible = false
	_upgrade_popup.visible = false

	card.upgrade()
	GameState.mark_active_node_cleared()

	# Showcase the newly forged upgraded card right on the camp panel with golden VFX burst!
	for ch in _forged_preview_box.get_children():
		ch.queue_free()
	var forged_cv := CardView.new()
	forged_cv.setup(card, "inspect")
	forged_cv.apply_upgrade_preview_highlight(card)
	_forged_preview_box.add_child(forged_cv)
	_forged_preview_box.visible = true

	_status_label.text = "强化完成！已锻造为【%s】（%s）" % [card.get_display_title(), diff_txt]
	_vfx_player.play_vfx("cast_gather", size * 0.5, 1.3, false, true)
	_finish_camp()


func _finish_camp() -> void:
	_heal_btn.disabled = true
	_upgrade_btn.disabled = true
	_heal_btn.visible = false
	_upgrade_btn.visible = false
	_leave_btn.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if _confirm_overlay.visible and event.is_action_pressed("ui_cancel"):
		_on_confirm_back_pressed()
		get_viewport().set_input_as_handled()
