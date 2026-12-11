class_name CardData
extends RefCounted

const TYPE_ATTACK := "attack"
const TYPE_SKILL := "skill"
const TYPE_POWER := "power"

const TARGET_SINGLE_ENEMY := "single_enemy"
const TARGET_ALL_ENEMIES := "all_enemies"
const TARGET_SELF := "self"

const RARITY_STARTER := "starter"
const RARITY_COMMON := "common"
const RARITY_UNCOMMON := "uncommon"
const RARITY_RARE := "rare"

var id: String = ""
var title: String = ""
var card_type: String = TYPE_ATTACK
var rarity: String = RARITY_COMMON
var cost: int = 1
var target_type: String = TARGET_SINGLE_ENEMY
var description: String = ""
var art_path: String = ""
var effects: Array[Dictionary] = []
var exhaust: bool = false
var upgraded: bool = false

var upgrade_cost: int = -1
var upgrade_effects: Array[Dictionary] = []
var upgrade_description: String = ""


func duplicate_card() -> CardData:
	var c := CardData.new()
	c.id = id
	c.title = title
	c.card_type = card_type
	c.rarity = rarity
	c.cost = cost
	c.target_type = target_type
	c.description = description
	c.art_path = art_path
	for eff in effects:
		c.effects.append(eff.duplicate(true))
	c.exhaust = exhaust
	c.upgraded = upgraded
	c.upgrade_cost = upgrade_cost
	for ueff in upgrade_effects:
		c.upgrade_effects.append(ueff.duplicate(true))
	c.upgrade_description = upgrade_description
	return c


func can_upgrade() -> bool:
	return not upgraded and (not upgrade_effects.is_empty() or upgrade_cost >= 0)


func get_upgraded_preview() -> CardData:
	var preview := duplicate_card()
	preview.upgrade()
	return preview


func get_upgrade_diff_summary() -> String:
	if not can_upgrade():
		return "已达最高强化等级"
	var up := get_upgraded_preview()
	var parts: Array[String] = []
	if up.cost != cost:
		parts.append("费用 %d → %d" % [cost, up.cost])

	var op_labels := {
		"damage": "伤害",
		"damage_all": "群体伤害",
		"pierce_damage": "穿甲伤害",
		"block": "格挡",
		"draw": "抽牌",
		"energy": "瓦斯",
		"strength": "力量",
		"vulnerable": "易伤",
		"weak": "虚弱",
		"vulnerable_all": "群体易伤",
		"weak_all": "群体虚弱",
		"heal": "回血",
		"self_damage": "反噬",
		"metallicize": "壁垒",
		"extra_draw": "回合抽牌",
	}

	var matched_ops := {}
	for i in mini(effects.size(), up.effects.size()):
		var e1: Dictionary = effects[i]
		var e2: Dictionary = up.effects[i]
		var op1: String = str(e1.get("op", ""))
		var op2: String = str(e2.get("op", ""))
		if op1 == op2:
			matched_ops[i] = true
			var a1 := int(e1.get("amount", 0))
			var a2 := int(e2.get("amount", 0))
			var h1 := int(e1.get("hits", 1))
			var h2 := int(e2.get("hits", 1))
			var lbl: String = str(op_labels.get(op1, op1))
			if a1 != a2 or h1 != h2:
				if h1 > 1 or h2 > 1:
					parts.append("%s %d×%d → %d×%d" % [lbl, a1, h1, a2, h2])
				else:
					parts.append("%s %d → %d" % [lbl, a1, a2])

	# Newly added effects on upgrade (e.g., blade_reload+ adds draw 1)
	if up.effects.size() > effects.size():
		for j in range(effects.size(), up.effects.size()):
			var ne: Dictionary = up.effects[j]
			var nop: String = str(ne.get("op", ""))
			var lbl: String = str(op_labels.get(nop, nop))
			parts.append("新增 %s +%d" % [lbl, int(ne.get("amount", 0))])

	if parts.is_empty():
		return "卡牌属性获得全面提升"
	return "  ·  ".join(parts)


func upgrade() -> void:
	if not can_upgrade():
		return
	upgraded = true
	if upgrade_cost >= 0:
		cost = upgrade_cost
	if not upgrade_effects.is_empty():
		effects.clear()
		for eff in upgrade_effects:
			effects.append(eff.duplicate(true))
	if upgrade_description != "":
		description = upgrade_description


func get_display_title() -> String:
	return title + ("+" if upgraded else "")


func get_type_label() -> String:
	match card_type:
		TYPE_ATTACK:
			return "攻击"
		TYPE_SKILL:
			return "技能"
		TYPE_POWER:
			return "能力"
		_:
			return "战术"


func get_rarity_label() -> String:
	match rarity:
		RARITY_STARTER:
			return "基础"
		RARITY_COMMON:
			return "普通"
		RARITY_UNCOMMON:
			return "罕见"
		RARITY_RARE:
			return "稀有"
		_:
			return "普通"


func get_dynamic_description(player_strength: int = 0, player_weak: int = 0, target_vulnerable: int = 0) -> String:
	var text := description
	for eff in effects:
		var kind: String = eff.get("op", "")
		if kind == "damage" or kind == "damage_all" or kind == "pierce_damage":
			var base_val: int = int(eff.get("amount", 0))
			var computed := calc_damage(base_val, player_strength, player_weak, target_vulnerable)
			if computed != base_val:
				var token := "%d点伤害" % base_val
				var replacement := "%d(%d)点伤害" % [computed, base_val]
				text = text.replace(token, replacement)
				var token2 := "%d伤害" % base_val
				var replacement2 := "%d(%d)伤害" % [computed, base_val]
				text = text.replace(token2, replacement2)
	return text


static func calc_damage(base_amount: int, attacker_strength: int, attacker_weak: int, defender_vulnerable: int) -> int:
	var dmg: float = float(maxi(0, base_amount + attacker_strength))
	if attacker_weak > 0:
		dmg *= 0.75
	if defender_vulnerable > 0:
		dmg *= 1.5
	return maxi(0, int(floor(dmg)))
