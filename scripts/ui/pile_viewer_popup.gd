class_name PileViewerPopup
extends Control

signal card_picked(card: CardData)
signal closed

var _title_label: Label
var _subtitle_label: Label
var _preview_upgrade_cb: CheckBox
var _grid: GridContainer
var _close_btn: Button
var _pick_mode: bool = false
var _enable_upgrade_preview: bool = false
var _source_cards: Array[CardData] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	visible = false
	z_index = 120
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.03, 0.04, 0.04, 0.86)
	add_child(dim)

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 70
	panel.offset_top = 44
	panel.offset_right = -70
	panel.offset_bottom = -44
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	vbox.add_child(header)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_box)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 24)
	_title_label.add_theme_color_override("font_color", Color(0.96, 0.85, 0.50))
	title_box.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.add_theme_font_size_override("font_size", 14)
	_subtitle_label.add_theme_color_override("font_color", Color(0.78, 0.78, 0.75))
	title_box.add_child(_subtitle_label)

	_preview_upgrade_cb = CheckBox.new()
	_preview_upgrade_cb.text = "预览全部强化效果 (+)"
	_preview_upgrade_cb.visible = false
	_preview_upgrade_cb.add_theme_font_size_override("font_size", 15)
	_preview_upgrade_cb.add_theme_color_override("font_color", Color(0.55, 0.96, 0.68))
	_preview_upgrade_cb.toggled.connect(_on_preview_upgrade_toggled)
	header.add_child(_preview_upgrade_cb)

	_close_btn = Button.new()
	_close_btn.text = "关闭 [ESC]"
	_close_btn.custom_minimum_size = Vector2(120, 42)
	_close_btn.pressed.connect(close_popup)
	header.add_child(_close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 20)
	_grid.add_theme_constant_override("v_separation", 20)
	center.add_child(_grid)


func open_cards(title: String, subtitle: String, cards: Array[CardData], pick_mode: bool = false, enable_upgrade_preview: bool = false) -> void:
	_pick_mode = pick_mode
	_enable_upgrade_preview = enable_upgrade_preview
	_source_cards = cards.duplicate()
	_title_label.text = "%s（共 %d 张）" % [title, cards.size()]
	_subtitle_label.text = subtitle
	_preview_upgrade_cb.visible = enable_upgrade_preview
	if not enable_upgrade_preview:
		_preview_upgrade_cb.set_pressed_no_signal(false)
	_rebuild_grid()
	visible = true


func set_upgrade_preview_enabled(enabled: bool) -> void:
	if not _enable_upgrade_preview:
		return
	_preview_upgrade_cb.button_pressed = enabled


func is_upgrade_preview_enabled() -> bool:
	return _enable_upgrade_preview and _preview_upgrade_cb.button_pressed


func _on_preview_upgrade_toggled(_pressed: bool) -> void:
	_rebuild_grid()


func _rebuild_grid() -> void:
	for child in _grid.get_children():
		child.queue_free()

	if _source_cards.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "当前牌堆为空"
		empty_lbl.add_theme_font_size_override("font_size", 20)
		empty_lbl.add_theme_color_override("font_color", Color(0.65, 0.65, 0.65))
		_grid.add_child(empty_lbl)
		return

	var show_upgraded := _enable_upgrade_preview and _preview_upgrade_cb.button_pressed
	for orig_card in _source_cards:
		var cv := CardView.new()
		if show_upgraded and orig_card.can_upgrade():
			var preview_card := orig_card.get_upgraded_preview()
			cv.setup(preview_card, "pick" if _pick_mode else "inspect")
			cv.apply_upgrade_preview_highlight(orig_card)
		else:
			cv.setup(orig_card, "pick" if _pick_mode else "inspect")

		if _pick_mode:
			var captured_orig: CardData = orig_card
			cv.card_clicked.connect(func(_v: CardView):
				visible = false
				card_picked.emit(captured_orig)
			)
		_grid.add_child(cv)


func close_popup() -> void:
	if not visible:
		return
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close_popup()
		get_viewport().set_input_as_handled()
