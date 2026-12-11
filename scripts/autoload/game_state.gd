extends Node

signal state_changed

const MAX_LAYERS := 3
const INITIAL_MAX_HP := 80
const BASE_ENERGY := 3
const BASE_DRAW_COUNT := 5

var player_max_hp: int = INITIAL_MAX_HP
var player_hp: int = INITIAL_MAX_HP
var master_deck: Array[CardData] = []

var current_layer: int = 1
var current_map: Dictionary = {}
var current_node_id: String = ""
var active_node: Dictionary = {}
var visited_node_ids: Array[String] = []

# Run summary stats
var battles_won: int = 0
var titans_slain: int = 0
var cards_played_total: int = 0
var run_active: bool = false


func start_new_run() -> void:
	randomize()
	player_max_hp = INITIAL_MAX_HP
	player_hp = INITIAL_MAX_HP
	master_deck = CardDatabase.create_starter_deck()
	current_layer = 1
	battles_won = 0
	titans_slain = 0
	cards_played_total = 0
	run_active = true
	_generate_current_layer()
	state_changed.emit()


func _generate_current_layer() -> void:
	current_map = ExpeditionMapGenerator.generate_layer_map(current_layer)
	current_node_id = ""
	active_node = {}
	visited_node_ids.clear()


func get_expedition_name(layer: int = -1) -> String:
	var l := current_layer if layer < 0 else layer
	return ExpeditionMapGenerator.get_layer_name(l)


func get_expedition_subtitle(layer: int = -1) -> String:
	var l := current_layer if layer < 0 else layer
	return ExpeditionMapGenerator.get_layer_subtitle(l)


func get_layer_bg_path(layer: int = -1) -> String:
	var l := current_layer if layer < 0 else layer
	return ExpeditionMapGenerator.get_layer_bg(l)


func get_reachable_node_ids() -> Array[String]:
	var out: Array[String] = []
	if current_map.is_empty():
		return out
	var rows: Array = current_map.get("rows", [])
	var nodes: Dictionary = current_map.get("nodes", {})
	if current_node_id == "":
		if rows.size() > 0:
			for nid in rows[0]:
				out.append(String(nid))
	else:
		var node: Dictionary = nodes.get(current_node_id, {})
		for nid in node.get("next", []):
			out.append(String(nid))
	return out


func select_node(node_id: String) -> Dictionary:
	var nodes: Dictionary = current_map.get("nodes", {})
	if not nodes.has(node_id):
		return {}
	active_node = nodes[node_id]
	return active_node


func mark_active_node_cleared() -> void:
	if active_node.is_empty():
		return
	var nid: String = active_node["id"]
	current_map["nodes"][nid]["cleared"] = true
	current_node_id = nid
	if not visited_node_ids.has(nid):
		visited_node_ids.append(nid)
	state_changed.emit()


func is_active_node_boss() -> bool:
	return active_node.get("type", "") == ExpeditionMapGenerator.NODE_BOSS


func is_active_node_elite() -> bool:
	return active_node.get("type", "") == ExpeditionMapGenerator.NODE_ELITE


func advance_after_boss() -> bool:
	# Returns true if advanced to next expedition layer, false if entire 3-layer campaign is won!
	if current_layer >= MAX_LAYERS:
		run_active = false
		return false
	current_layer += 1
	# Heal 50% of missing HP between expeditions (like Slay the Spire act transition)
	var missing := player_max_hp - player_hp
	if missing > 0:
		heal_player(maxi(10, int(round(missing * 0.5))))
	_generate_current_layer()
	state_changed.emit()
	return true


func heal_player(amount: int) -> int:
	var before := player_hp
	player_hp = mini(player_max_hp, player_hp + maxi(0, amount))
	state_changed.emit()
	return player_hp - before


func set_player_hp(new_hp: int) -> void:
	player_hp = clampi(new_hp, 0, player_max_hp)
	state_changed.emit()


func add_card_to_deck(card: CardData) -> void:
	if card == null:
		return
	master_deck.append(card.duplicate_card())
	state_changed.emit()


func get_upgradable_cards() -> Array[CardData]:
	var out: Array[CardData] = []
	for c in master_deck:
		if c.can_upgrade():
			out.append(c)
	return out
