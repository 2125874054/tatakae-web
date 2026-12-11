extends Control

const TITLE_SCENE := preload("res://scenes/ui/title_scene.tscn")
const MAP_SCENE := preload("res://scenes/map/map_scene.tscn")
const BATTLE_SCENE := preload("res://scenes/battle/battle_scene.tscn")
const REWARD_SCENE := preload("res://scenes/ui/reward_scene.tscn")
const CAMP_SCENE := preload("res://scenes/ui/camp_scene.tscn")
const END_SCENE := preload("res://scenes/ui/end_scene.tscn")

var _scene_host: Control
var _current_view: Control
var _master_deck_popup: PileViewerPopup


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_scene_host = Control.new()
	_scene_host.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_scene_host)

	_master_deck_popup = PileViewerPopup.new()
	add_child(_master_deck_popup)

	_show_title()


func _swap_scene(packed: PackedScene) -> Control:
	if _current_view != null and is_instance_valid(_current_view):
		_current_view.queue_free()
	_current_view = packed.instantiate() as Control
	_scene_host.add_child(_current_view)
	return _current_view


func _show_title() -> void:
	AudioManager.stop_bgm(0.35)
	var view := _swap_scene(TITLE_SCENE) as TitleScene
	view.start_game_requested.connect(_on_start_new_run)


func _on_start_new_run() -> void:
	AudioManager.stop_bgm(0.35)
	GameState.start_new_run()
	_show_map()


func _show_map() -> void:
	AudioManager.stop_bgm(0.45)
	var view := _swap_scene(MAP_SCENE) as MapScene
	view.node_entered.connect(_on_map_node_entered)
	view.open_master_deck_requested.connect(_open_master_deck)
	view.return_to_title_requested.connect(_show_title)


func _on_map_node_entered(node_data: Dictionary) -> void:
	var ntype: String = node_data.get("type", ExpeditionMapGenerator.NODE_BATTLE)
	if ntype == ExpeditionMapGenerator.NODE_CAMP:
		AudioManager.stop_bgm(0.35)
		var camp := _swap_scene(CAMP_SCENE) as CampScene
		camp.camp_completed.connect(_show_map)
	else:
		if ntype == ExpeditionMapGenerator.NODE_BOSS:
			AudioManager.play_boss_bgm(GameState.current_layer)
		else:
			AudioManager.stop_bgm(0.35)
		var battle := _swap_scene(BATTLE_SCENE) as BattleScene
		battle.battle_won.connect(_on_battle_won)
		battle.battle_lost.connect(_on_battle_lost)
		battle.open_master_deck_requested.connect(_open_master_deck)


func _on_battle_won() -> void:
	AudioManager.stop_bgm(0.55)
	var reward := _swap_scene(REWARD_SCENE) as RewardScene
	reward.reward_completed.connect(_on_reward_completed)
	reward.open_master_deck_requested.connect(_open_master_deck)


func _on_reward_completed() -> void:
	if GameState.is_active_node_boss():
		var has_next := GameState.advance_after_boss()
		if has_next:
			_show_map()
		else:
			_show_end(true)
	else:
		_show_map()


func _on_battle_lost() -> void:
	_show_end(false)


func _show_end(victory: bool) -> void:
	if victory:
		AudioManager.play_victory_bgm()
	else:
		AudioManager.stop_bgm(0.5)
	var view := _swap_scene(END_SCENE) as EndScene
	view.setup(victory)
	view.restart_requested.connect(_on_start_new_run)
	view.return_to_title_requested.connect(_show_title)


func _open_master_deck() -> void:
	_master_deck_popup.open_cards(
		"调查兵团当前总牌组",
		"当前生命 %d / %d · 所在关卡：%s" % [GameState.player_hp, GameState.player_max_hp, GameState.get_expedition_name()],
		GameState.master_deck,
		false
	)
