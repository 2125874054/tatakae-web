class_name EnemyData
extends RefCounted

var id: String = ""
var enemy_name: String = ""
var subtitle: String = ""
var art_path: String = ""
var is_elite: bool = false
var is_boss: bool = false

var max_hp: int = 40
var hp: int = 40
var block: int = 0
var strength: int = 0
var vulnerable: int = 0
var weak: int = 0

var pattern: Array[Dictionary] = []
var turn_index: int = 0
var current_intent: Dictionary = {}


func duplicate_instance() -> EnemyData:
	var e := EnemyData.new()
	e.id = id
	e.enemy_name = enemy_name
	e.subtitle = subtitle
	e.art_path = art_path
	e.is_elite = is_elite
	e.is_boss = is_boss
	e.max_hp = max_hp
	e.hp = max_hp
	e.block = 0
	e.strength = 0
	e.vulnerable = 0
	e.weak = 0
	for step in pattern:
		e.pattern.append(step.duplicate(true))
	e.turn_index = 0
	e.roll_next_intent()
	return e


func is_alive() -> bool:
	return hp > 0


func roll_next_intent() -> void:
	if pattern.is_empty():
		current_intent = {"type": "attack", "damage": 6, "hits": 1, "label": "扑击"}
		return
	current_intent = pattern[turn_index % pattern.size()].duplicate(true)
	turn_index += 1


func get_intent_preview(player_vulnerable: int = 0) -> Dictionary:
	var t: String = current_intent.get("type", "attack")
	var move_name: String = current_intent.get("label", "行动")
	match t:
		"attack":
			var dmg := CardData.calc_damage(int(current_intent.get("damage", 6)), strength, weak, player_vulnerable)
			return {
				"icon": "⚔",
				"color": Color(0.95, 0.30, 0.25),
				"short": "⚔ %d" % dmg,
				"title": move_name,
				"tooltip": "%s：意图对你造成 %d 点伤害。" % [move_name, dmg],
			}
		"multi_attack":
			var dmg := CardData.calc_damage(int(current_intent.get("damage", 4)), strength, weak, player_vulnerable)
			var hits := int(current_intent.get("hits", 2))
			return {
				"icon": "⚔",
				"color": Color(0.98, 0.38, 0.20),
				"short": "⚔ %d×%d" % [dmg, hits],
				"title": move_name,
				"tooltip": "%s：意图连续攻击 %d 次，每次造成 %d 点伤害。" % [move_name, hits, dmg],
			}
		"heavy_attack":
			var dmg := CardData.calc_damage(int(current_intent.get("damage", 20)), strength, weak, player_vulnerable)
			return {
				"icon": "💥",
				"color": Color(1.0, 0.16, 0.28),
				"short": "💥 %d" % dmg,
				"title": move_name,
				"tooltip": "%s：致命重击！意图造成 %d 点巨额伤害！" % [move_name, dmg],
			}
		"defend":
			var blk := int(current_intent.get("block", 10))
			return {
				"icon": "🛡",
				"color": Color(0.32, 0.68, 0.96),
				"short": "🛡 +%d" % blk,
				"title": move_name,
				"tooltip": "%s：意图硬质化防御，获得 %d 点格挡。" % [move_name, blk],
			}
		"buff":
			var s := int(current_intent.get("strength", 2))
			var blk := int(current_intent.get("block", 0))
			var desc := "%s：意图蓄力咆哮，获得 %d 点【力量】" % [move_name, s]
			if blk > 0:
				desc += "与 %d 点格挡" % blk
			desc += "。"
			return {
				"icon": "⚡",
				"color": Color(0.96, 0.78, 0.26),
				"short": "⚡ +%d力" % s,
				"title": move_name,
				"tooltip": desc,
			}
		"attack_defend":
			var dmg := CardData.calc_damage(int(current_intent.get("damage", 8)), strength, weak, player_vulnerable)
			var blk := int(current_intent.get("block", 6))
			return {
				"icon": "⚔🛡",
				"color": Color(0.92, 0.56, 0.26),
				"short": "⚔%d 🛡%d" % [dmg, blk],
				"title": move_name,
				"tooltip": "%s：意图造成 %d 点伤害，同时获得 %d 点格挡。" % [move_name, dmg, blk],
			}
		"attack_debuff":
			var dmg := CardData.calc_damage(int(current_intent.get("damage", 7)), strength, weak, player_vulnerable)
			var debuff_name := "易伤" if int(current_intent.get("vulnerable", 0)) > 0 else "虚弱"
			var amt := maxi(int(current_intent.get("vulnerable", 0)), int(current_intent.get("weak", 0)))
			return {
				"icon": "☠",
				"color": Color(0.78, 0.36, 0.92),
				"short": "⚔%d +%s" % [dmg, debuff_name],
				"title": move_name,
				"tooltip": "%s：意图造成 %d 点伤害，并施加 %d 层【%s】。" % [move_name, dmg, amt, debuff_name],
			}
		_:
			return {
				"icon": "?",
				"color": Color(0.8, 0.8, 0.8),
				"short": "未知意图",
				"title": move_name,
				"tooltip": "敌人的下一步意图未知。",
			}


func take_damage(amount: int, pierce_block: bool = false) -> Dictionary:
	var blocked := 0
	var hp_loss := amount
	if not pierce_block and block > 0:
		blocked = mini(block, amount)
		block -= blocked
		hp_loss = amount - blocked
	hp = maxi(0, hp - hp_loss)
	return {"blocked": blocked, "hp_loss": hp_loss}
