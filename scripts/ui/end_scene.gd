class_name EndScene
extends Control

signal restart_requested
signal return_to_title_requested

var is_victory: bool = false

var _bg_rect: TextureRect
var _title_label: Label
var _sub_label: Label
var _stats_label: Label
var _bgm_btn: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	refresh()


func _build_ui() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_bg_rect)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.04, 0.04, 0.05, 0.80)
	add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 430)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 42)
	vbox.add_child(_title_label)

	_sub_label = Label.new()
	_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub_label.add_theme_font_size_override("font_size", 18)
	_sub_label.add_theme_color_override("font_color", Color(0.88, 0.88, 0.84))
	vbox.add_child(_sub_label)

	_stats_label = Label.new()
	_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats_label.add_theme_font_size_override("font_size", 17)
	_stats_label.add_theme_color_override("font_color", Color(0.95, 0.90, 0.72))
	vbox.add_child(_stats_label)

	var bgm_center := CenterContainer.new()
	vbox.add_child(bgm_center)
	_bgm_btn = Button.new()
	_bgm_btn.visible = false
	_bgm_btn.custom_minimum_size = Vector2(360, 38)
	_bgm_btn.add_theme_font_size_override("font_size", 14)
	_bgm_btn.pressed.connect(func():
		AudioManager.toggle_mute()
		_refresh_bgm_btn()
	)
	bgm_center.add_child(_bgm_btn)

	var btn_hbox := HBoxContainer.new()
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.add_theme_constant_override("separation", 24)
	vbox.add_child(btn_hbox)

	var retry_btn := Button.new()
	retry_btn.text = "⚔ 再次塔塔开！"
	retry_btn.custom_minimum_size = Vector2(200, 48)
	retry_btn.add_theme_font_size_override("font_size", 18)
	retry_btn.pressed.connect(func(): restart_requested.emit())
	btn_hbox.add_child(retry_btn)

	var title_btn := Button.new()
	title_btn.text = "返回主界面"
	title_btn.custom_minimum_size = Vector2(160, 48)
	title_btn.add_theme_font_size_override("font_size", 18)
	title_btn.pressed.connect(func(): return_to_title_requested.emit())
	btn_hbox.add_child(title_btn)


func setup(victory: bool) -> void:
	is_victory = victory
	if is_node_ready():
		refresh()


func refresh() -> void:
	var bg_path := "res://assets/art/bg/bg_victory.jpg" if is_victory else GameState.get_layer_bg_path()
	if ResourceLoader.exists(bg_path):
		_bg_rect.texture = load(bg_path)

	if is_victory:
		_title_label.text = "壁外调查大胜利！"
		_title_label.add_theme_color_override("font_color", Color(0.98, 0.84, 0.36))
		_sub_label.text = "你率领调查兵团成功突破第57~59次壁外调查，讨伐了超大型巨人！"
	else:
		_title_label.text = "献出了心脏……"
		_title_label.add_theme_color_override("font_color", Color(0.95, 0.32, 0.28))
		_sub_label.text = "调查兵团陨落于 %s。" % GameState.get_expedition_name()

	_stats_label.text = (
		"到达进度：%s\n" % GameState.get_expedition_name() +
		"胜利场次：%d 场   |   讨伐巨人：%d 只\n" % [GameState.battles_won, GameState.titans_slain] +
		"累计出牌：%d 张   |   最终牌组：%d 张" % [GameState.cards_played_total, GameState.master_deck.size()]
	)
	_refresh_bgm_btn()


func _refresh_bgm_btn() -> void:
	var t := AudioManager.get_now_playing_title()
	if not is_victory or t == "":
		_bgm_btn.visible = false
		return
	_bgm_btn.visible = true
	if AudioManager.is_muted():
		_bgm_btn.text = "🔇 通关主题曲已静音（点击恢复）"
	else:
		_bgm_btn.text = "♪ 通关主题曲：%s" % t
