class_name RewardScene
extends Control

signal reward_completed
signal open_master_deck_requested

var _title_label: Label
var _sub_label: Label
var _cards_hbox: HBoxContainer
var _status_label: Label
var _skip_btn: Button
var _picked: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	populate_rewards()


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var bg_path := GameState.get_layer_bg_path()
	if ResourceLoader.exists(bg_path):
		bg.texture = load(bg_path)
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.05, 0.05, 0.84)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 520)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 20)
	panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 32)
	_title_label.add_theme_color_override("font_color", Color(0.98, 0.84, 0.42))
	vbox.add_child(_title_label)

	_sub_label = Label.new()
	_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_label.add_theme_font_size_override("font_size", 16)
	_sub_label.add_theme_color_override("font_color", Color(0.84, 0.88, 0.82))
	vbox.add_child(_sub_label)

	_cards_hbox = HBoxContainer.new()
	_cards_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards_hbox.add_theme_constant_override("separation", 38)
	_cards_hbox.custom_minimum_size = Vector2(0, 248)
	vbox.add_child(_cards_hbox)

	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.add_theme_color_override("font_color", Color(0.48, 0.96, 0.64))
	_status_label.text = "点击任意一张卡牌将其编入你的调查兵团牌组"
	vbox.add_child(_status_label)

	var btn_hbox := HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.add_theme_constant_override("separation", 24)
	vbox.add_child(btn_hbox)

	var deck_btn := Button.new()
	deck_btn.text = "查看当前牌组 (%d)" % GameState.master_deck.size()
	deck_btn.custom_minimum_size = Vector2(180, 44)
	deck_btn.pressed.connect(func(): open_master_deck_requested.emit())
	btn_hbox.add_child(deck_btn)

	_skip_btn = Button.new()
	_skip_btn.text = "跳过选牌，继续前进"
	_skip_btn.custom_minimum_size = Vector2(190, 44)
	_skip_btn.pressed.connect(_on_skip_pressed)
	btn_hbox.add_child(_skip_btn)


func populate_rewards() -> void:
	_picked = false
	var is_boss := GameState.is_active_node_boss()
	var is_elite := GameState.is_active_node_elite()

	if is_boss:
		_title_label.text = "首领讨伐成功！%s 完成！" % GameState.get_expedition_name()
		_sub_label.text = "挑选 1 张稀有战利品卡牌加入牌组（进入下一层前将恢复部分生命）"
	elif is_elite:
		_title_label.text = "精英巨人讨伐成功！"
		_sub_label.text = "从高稀有度战术补给中选择 1 张卡牌加入你的牌组"
	else:
		_title_label.text = "战斗胜利 · 战利品选牌"
		_sub_label.text = "选择 1 张新卡牌强化你的牌组，或跳过保持牌组精炼"

	for ch in _cards_hbox.get_children():
		ch.queue_free()

	var choices := CardDatabase.get_reward_choices(3, is_elite, is_boss)
	for card in choices:
		var cv := CardView.new()
		cv.setup(card, "pick")
		cv.card_clicked.connect(_on_card_picked)
		_cards_hbox.add_child(cv)


func _on_card_picked(cv: CardView) -> void:
	if _picked:
		return
	_picked = true
	_skip_btn.disabled = true
	GameState.add_card_to_deck(cv.card_data)
	_status_label.text = "已将【%s】加入牌组！正在返回远征路线……" % cv.card_data.get_display_title()
	await get_tree().create_timer(0.55).timeout
	if is_inside_tree():
		reward_completed.emit()


func _on_skip_pressed() -> void:
	if _picked:
		return
	_picked = true
	reward_completed.emit()
