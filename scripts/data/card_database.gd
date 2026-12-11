class_name CardDatabase
extends RefCounted

# Data-driven AoT card library inspired by db0/godot-card-game-framework's
# declarative dictionary scripting approach.

static var _cache: Dictionary = {}


static func _ensure_loaded() -> void:
	if not _cache.is_empty():
		return

	# === STARTER CARDS ===
	_reg({
		"id": "odm_slash",
		"title": "立体机动斩击",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_STARTER,
		"cost": 1,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/cards/card_odm_slash.jpg",
		"desc": "造成 6点伤害。",
		"effects": [{"op": "damage", "amount": 6, "hits": 1}],
		"up_desc": "造成 9点伤害。",
		"up_effects": [{"op": "damage", "amount": 9, "hits": 1}],
	})

	_reg({
		"id": "gas_evade",
		"title": "气体喷射闪避",
		"type": CardData.TYPE_SKILL,
		"rarity": CardData.RARITY_STARTER,
		"cost": 1,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/cards/card_gas_evade.jpg",
		"desc": "获得 5 点格挡。",
		"effects": [{"op": "block", "amount": 5}],
		"up_desc": "获得 8 点格挡。",
		"up_effects": [{"op": "block", "amount": 8}],
	})

	_reg({
		"id": "nape_strike",
		"title": "后颈弱点突刺",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_STARTER,
		"cost": 2,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/cards/card_nape_strike.jpg",
		"desc": "造成 8点伤害，施加 2 层【易伤】。",
		"effects": [
			{"op": "damage", "amount": 8, "hits": 1},
			{"op": "vulnerable", "amount": 2},
		],
		"up_desc": "造成 11点伤害，施加 3 层【易伤】。",
		"up_effects": [
			{"op": "damage", "amount": 11, "hits": 1},
			{"op": "vulnerable", "amount": 3},
		],
	})

	_reg({
		"id": "dedicate_heart",
		"title": "献出心脏！",
		"type": CardData.TYPE_POWER,
		"rarity": CardData.RARITY_STARTER,
		"cost": 1,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/cards/card_dedicate_heart.jpg",
		"desc": "能力：本场战斗获得 2 点【力量】，获得 4 点格挡。",
		"effects": [
			{"op": "strength", "amount": 2},
			{"op": "block", "amount": 4},
		],
		"exhaust": true,
		"up_desc": "能力：本场战斗获得 3 点【力量】，获得 6 点格挡。",
		"up_effects": [
			{"op": "strength", "amount": 3},
			{"op": "block", "amount": 6},
		],
	})

	# === COMMON CARDS ===
	_reg({
		"id": "twin_blades",
		"title": "双刃连击",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_COMMON,
		"cost": 1,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/characters/mikasa.webp",
		"desc": "连续造成 2 次 5点伤害。",
		"effects": [{"op": "damage", "amount": 5, "hits": 2}],
		"up_desc": "连续造成 2 次 7点伤害。",
		"up_effects": [{"op": "damage", "amount": 7, "hits": 2}],
	})

	_reg({
		"id": "sasha_snipe",
		"title": "莎夏精准狙击",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_COMMON,
		"cost": 0,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/characters/sasha.webp",
		"desc": "造成 5点伤害，抽 1 张牌。",
		"effects": [
			{"op": "damage", "amount": 5, "hits": 1},
			{"op": "draw", "amount": 1},
		],
		"up_desc": "造成 8点伤害，抽 1 张牌。",
		"up_effects": [
			{"op": "damage", "amount": 8, "hits": 1},
			{"op": "draw", "amount": 1},
		],
	})

	_reg({
		"id": "tendon_cut",
		"title": "削足牵制斩",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_COMMON,
		"cost": 1,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/characters/jean.webp",
		"desc": "造成 7点伤害，施加 2 层【虚弱】。",
		"effects": [
			{"op": "damage", "amount": 7, "hits": 1},
			{"op": "weak", "amount": 2},
		],
		"up_desc": "造成 10点伤害，施加 3 层【虚弱】。",
		"up_effects": [
			{"op": "damage", "amount": 10, "hits": 1},
			{"op": "weak", "amount": 3},
		],
	})

	_reg({
		"id": "signal_flare",
		"title": "烟雾信号弹",
		"type": CardData.TYPE_SKILL,
		"rarity": CardData.RARITY_COMMON,
		"cost": 1,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/characters/armin.webp",
		"desc": "抽 2 张牌，获得 4 点格挡。",
		"effects": [
			{"op": "draw", "amount": 2},
			{"op": "block", "amount": 4},
		],
		"up_desc": "抽 3 张牌，获得 6 点格挡。",
		"up_effects": [
			{"op": "draw", "amount": 3},
			{"op": "block", "amount": 6},
		],
	})

	_reg({
		"id": "scout_formation",
		"title": "长距离索敌阵型",
		"type": CardData.TYPE_SKILL,
		"rarity": CardData.RARITY_COMMON,
		"cost": 1,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/cards/scout_formation.webp",
		"desc": "获得 8 点格挡，抽 1 张牌。",
		"effects": [
			{"op": "block", "amount": 8},
			{"op": "draw", "amount": 1},
		],
		"up_desc": "获得 11 点格挡，抽 1 张牌。",
		"up_effects": [
			{"op": "block", "amount": 11},
			{"op": "draw", "amount": 1},
		],
	})

	_reg({
		"id": "hange_trap",
		"title": "韩吉捕获陷阱",
		"type": CardData.TYPE_SKILL,
		"rarity": CardData.RARITY_COMMON,
		"cost": 1,
		"target": CardData.TARGET_ALL_ENEMIES,
		"art": "res://assets/art/characters/hange.webp",
		"desc": "对所有敌人施加 2 层【易伤】与 2 层【虚弱】。",
		"effects": [
			{"op": "vulnerable_all", "amount": 2},
			{"op": "weak_all", "amount": 2},
		],
		"up_desc": "对所有敌人施加 3 层【易伤】与 3 层【虚弱】。",
		"up_effects": [
			{"op": "vulnerable_all", "amount": 3},
			{"op": "weak_all", "amount": 3},
		],
	})

	_reg({
		"id": "eren_rush",
		"title": "高速立体突袭",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_COMMON,
		"cost": 1,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/characters/eren.webp",
		"desc": "造成 9点伤害，获得 4 点格挡。",
		"effects": [
			{"op": "damage", "amount": 9, "hits": 1},
			{"op": "block", "amount": 4},
		],
		"up_desc": "造成 12点伤害，获得 6 点格挡。",
		"up_effects": [
			{"op": "damage", "amount": 12, "hits": 1},
			{"op": "block", "amount": 6},
		],
	})

	# === UNCOMMON CARDS ===
	_reg({
		"id": "thunder_spear",
		"title": "雷枪齐射",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_UNCOMMON,
		"cost": 2,
		"target": CardData.TARGET_ALL_ENEMIES,
		"art": "res://assets/art/cards/card_thunder_spear.jpg",
		"desc": "对所有敌人造成 12点伤害，并施加 1 层【易伤】。",
		"effects": [
			{"op": "damage_all", "amount": 12, "hits": 1},
			{"op": "vulnerable_all", "amount": 1},
		],
		"up_desc": "对所有敌人造成 16点伤害，并施加 2 层【易伤】。",
		"up_effects": [
			{"op": "damage_all", "amount": 16, "hits": 1},
			{"op": "vulnerable_all", "amount": 2},
		],
	})

	_reg({
		"id": "armor_pierce",
		"title": "穿甲雷枪突刺",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_UNCOMMON,
		"cost": 1,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/cards/thunder_spear.webp",
		"desc": "无视敌方格挡，造成 11点伤害。",
		"effects": [{"op": "pierce_damage", "amount": 11, "hits": 1}],
		"up_desc": "无视敌方格挡，造成 15点伤害。",
		"up_effects": [{"op": "pierce_damage", "amount": 15, "hits": 1}],
	})

	_reg({
		"id": "forest_ambush",
		"title": "巨木林立体伏击",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_UNCOMMON,
		"cost": 2,
		"target": CardData.TARGET_ALL_ENEMIES,
		"art": "res://assets/art/cards/cover_s1.jpg",
		"desc": "对所有敌人造成 9点伤害，施加 2 层【虚弱】。",
		"effects": [
			{"op": "damage_all", "amount": 9, "hits": 1},
			{"op": "weak_all", "amount": 2},
		],
		"up_desc": "对所有敌人造成 13点伤害，施加 2 层【虚弱】。",
		"up_effects": [
			{"op": "damage_all", "amount": 13, "hits": 1},
			{"op": "weak_all", "amount": 2},
		],
	})

	_reg({
		"id": "blade_reload",
		"title": "更换钢刃与瓦斯",
		"type": CardData.TYPE_SKILL,
		"rarity": CardData.RARITY_UNCOMMON,
		"cost": 0,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/cards/card_gas_evade.jpg",
		"desc": "获得 2 点瓦斯能量。消耗。",
		"effects": [{"op": "energy", "amount": 2}],
		"exhaust": true,
		"up_desc": "获得 2 点瓦斯能量，抽 1 张牌。消耗。",
		"up_effects": [
			{"op": "energy", "amount": 2},
			{"op": "draw", "amount": 1},
		],
	})

	_reg({
		"id": "hardening_wall",
		"title": "硬质化城墙",
		"type": CardData.TYPE_SKILL,
		"rarity": CardData.RARITY_UNCOMMON,
		"cost": 2,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/cards/card_hardening_wall.jpg",
		"desc": "获得 15 点格挡。",
		"effects": [{"op": "block", "amount": 15}],
		"up_desc": "获得 20 点格挡。",
		"up_effects": [{"op": "block", "amount": 20}],
	})

	_reg({
		"id": "field_bandage",
		"title": "战地急救包扎",
		"type": CardData.TYPE_SKILL,
		"rarity": CardData.RARITY_UNCOMMON,
		"cost": 1,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/cards/wings_poster.webp",
		"desc": "恢复 8 点生命，获得 5 点格挡。消耗。",
		"effects": [
			{"op": "heal", "amount": 8},
			{"op": "block", "amount": 5},
		],
		"exhaust": true,
		"up_desc": "恢复 12 点生命，获得 8 点格挡。消耗。",
		"up_effects": [
			{"op": "heal", "amount": 12},
			{"op": "block", "amount": 8},
		],
	})

	_reg({
		"id": "titan_resonance",
		"title": "硬质化共鸣",
		"type": CardData.TYPE_POWER,
		"rarity": CardData.RARITY_UNCOMMON,
		"cost": 1,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/characters/attack_titan.webp",
		"desc": "能力：本场战斗每回合结束时自动获得 5 点格挡。",
		"effects": [{"op": "metallicize", "amount": 5}],
		"exhaust": true,
		"up_desc": "能力：本场战斗每回合结束时自动获得 7 点格挡。",
		"up_effects": [{"op": "metallicize", "amount": 7}],
	})

	# === RARE CARDS ===
	_reg({
		"id": "levi_spin",
		"title": "兵长旋风斩",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_RARE,
		"cost": 1,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/cards/card_levi_spin.jpg",
		"desc": "连续斩击 3 次，每次造成 5点伤害。",
		"effects": [{"op": "damage", "amount": 5, "hits": 3}],
		"up_desc": "连续斩击 3 次，每次造成 7点伤害。",
		"up_effects": [{"op": "damage", "amount": 7, "hits": 3}],
	})

	_reg({
		"id": "attack_titan_punch",
		"title": "进击重拳·塔塔开",
		"type": CardData.TYPE_ATTACK,
		"rarity": CardData.RARITY_RARE,
		"cost": 2,
		"target": CardData.TARGET_SINGLE_ENEMY,
		"art": "res://assets/art/cards/card_titan_punch.jpg",
		"desc": "自身承受 3 点反噬，对敌人造成 22点伤害！",
		"effects": [
			{"op": "self_damage", "amount": 3},
			{"op": "damage", "amount": 22, "hits": 1},
		],
		"up_desc": "自身承受 2 点反噬，对敌人造成 28点伤害！",
		"up_effects": [
			{"op": "self_damage", "amount": 2},
			{"op": "damage", "amount": 28, "hits": 1},
		],
	})

	_reg({
		"id": "erwin_charge",
		"title": "埃尔文的冲锋宣言",
		"type": CardData.TYPE_POWER,
		"rarity": CardData.RARITY_RARE,
		"cost": 2,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/characters/erwin.webp",
		"desc": "能力：每回合额外抽 1 张牌，且立即获得 2 点【力量】。",
		"effects": [
			{"op": "extra_draw", "amount": 1},
			{"op": "strength", "amount": 2},
		],
		"exhaust": true,
		"up_cost": 1,
		"up_desc": "能力：每回合额外抽 1 张牌，且立即获得 3 点【力量】。",
		"up_effects": [
			{"op": "extra_draw", "amount": 1},
			{"op": "strength", "amount": 3},
		],
	})

	_reg({
		"id": "ackerman_awaken",
		"title": "阿克曼血统觉醒",
		"type": CardData.TYPE_POWER,
		"rarity": CardData.RARITY_RARE,
		"cost": 2,
		"target": CardData.TARGET_SELF,
		"art": "res://assets/art/characters/levi.webp",
		"desc": "能力：获得 3 点【力量】，且每回合结束自动获得 4 点格挡。",
		"effects": [
			{"op": "strength", "amount": 3},
			{"op": "metallicize", "amount": 4},
		],
		"exhaust": true,
		"up_desc": "能力：获得 4 点【力量】，且每回合结束自动获得 6 点格挡。",
		"up_effects": [
			{"op": "strength", "amount": 4},
			{"op": "metallicize", "amount": 6},
		],
	})


static func _reg(d: Dictionary) -> void:
	var c := CardData.new()
	c.id = d["id"]
	c.title = d["title"]
	c.card_type = d["type"]
	c.rarity = d["rarity"]
	c.cost = int(d["cost"])
	c.target_type = d["target"]
	c.art_path = d["art"]
	c.description = d["desc"]
	c.exhaust = bool(d.get("exhaust", false))
	for eff in d["effects"]:
		c.effects.append(eff)
	c.upgrade_cost = int(d.get("up_cost", -1))
	c.upgrade_description = String(d.get("up_desc", ""))
	for ueff in d.get("up_effects", []):
		c.upgrade_effects.append(ueff)
	_cache[c.id] = c


static func create_card(card_id: String, upgraded: bool = false) -> CardData:
	_ensure_loaded()
	if not _cache.has(card_id):
		push_error("CardDatabase: unknown card id: " + card_id)
		return null
	var c: CardData = _cache[card_id].duplicate_card()
	if upgraded:
		c.upgrade()
	return c


static func create_starter_deck() -> Array[CardData]:
	_ensure_loaded()
	var deck: Array[CardData] = []
	for i in 4:
		deck.append(create_card("odm_slash"))
	for i in 4:
		deck.append(create_card("gas_evade"))
	deck.append(create_card("nape_strike"))
	deck.append(create_card("dedicate_heart"))
	return deck


static func get_reward_choices(count: int = 3, is_elite: bool = false, is_boss: bool = false) -> Array[CardData]:
	_ensure_loaded()
	var commons: Array[String] = []
	var uncommons: Array[String] = []
	var rares: Array[String] = []
	for id in _cache.keys():
		var c: CardData = _cache[id]
		match c.rarity:
			CardData.RARITY_COMMON:
				commons.append(id)
			CardData.RARITY_UNCOMMON:
				uncommons.append(id)
			CardData.RARITY_RARE:
				rares.append(id)

	var picked_ids: Array[String] = []
	var result: Array[CardData] = []
	var guard := 0
	while result.size() < count and guard < 60:
		guard += 1
		var roll := randf()
		var pool: Array[String]
		if is_boss:
			if roll < 0.65:
				pool = rares
			else:
				pool = uncommons
		elif is_elite:
			if roll < 0.30:
				pool = rares
			elif roll < 0.78:
				pool = uncommons
			else:
				pool = commons
		else:
			if roll < 0.12:
				pool = rares
			elif roll < 0.48:
				pool = uncommons
			else:
				pool = commons

		if pool.is_empty():
			continue
		var chosen_id: String = pool[randi() % pool.size()]
		if picked_ids.has(chosen_id):
			continue
		picked_ids.append(chosen_id)
		var card := create_card(chosen_id)
		# Small chance for pre-upgraded card from Elite/Boss
		if (is_elite or is_boss) and randf() < 0.25:
			card.upgrade()
		result.append(card)
	return result


static func get_all_card_ids() -> Array[String]:
	_ensure_loaded()
	var out: Array[String] = []
	for k in _cache.keys():
		out.append(String(k))
	return out
