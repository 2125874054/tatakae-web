class_name EnemyDatabase
extends RefCounted

static var _templates: Dictionary = {}


static func _ensure_loaded() -> void:
	if not _templates.is_empty():
		return

	# === NORMAL TITANS ===
	_reg({
		"id": "smiling_titan",
		"name": "微笑无垢巨人",
		"subtitle": "15米级无垢巨人",
		"hp": 36,
		"art": "res://assets/art/enemies/smiling_titan.webp",
		"pattern": [
			{"type": "attack", "damage": 8, "label": "诡笑抓握"},
			{"type": "attack_debuff", "damage": 6, "vulnerable": 1, "label": "压迫凝视"},
			{"type": "attack", "damage": 10, "label": "巨口噬咬"},
		],
	})

	_reg({
		"id": "abnormal_titan",
		"name": "奇行种巨人",
		"subtitle": "高机动奇行种",
		"hp": 30,
		"art": "res://assets/art/enemies/abnormal_titan.webp",
		"pattern": [
			{"type": "multi_attack", "damage": 4, "hits": 2, "label": "狂奔冲撞"},
			{"type": "buff", "strength": 2, "block": 4, "label": "亢奋嘶吼"},
			{"type": "attack", "damage": 11, "label": "飞跃重扑"},
		],
	})

	_reg({
		"id": "crawler_titan",
		"name": "匍匐奇行种",
		"subtitle": "四足突袭巨人",
		"hp": 26,
		"art": "res://assets/art/enemies/crawler_titan.webp",
		"pattern": [
			{"type": "attack", "damage": 7, "label": "低姿突袭"},
			{"type": "defend", "block": 9, "label": "蜷缩护颈"},
			{"type": "attack_debuff", "damage": 6, "weak": 1, "label": "尘土干扰"},
		],
	})

	_reg({
		"id": "cart_titan",
		"name": "车力巨人·皮克",
		"subtitle": "重装火力侦察兵",
		"hp": 46,
		"art": "res://assets/art/enemies/cart_titan.webp",
		"pattern": [
			{"type": "multi_attack", "damage": 4, "hits": 3, "label": "炮台连射"},
			{"type": "attack_defend", "damage": 8, "block": 10, "label": "装甲机动"},
			{"type": "attack_debuff", "damage": 9, "weak": 2, "label": "压制弹幕"},
		],
	})

	_reg({
		"id": "rod_titan",
		"name": "罗德超大型奇行种",
		"subtitle": "120米级灼热巨体",
		"hp": 68,
		"art": "res://assets/art/enemies/rod_titan.webp",
		"pattern": [
			{"type": "defend", "block": 12, "label": "炽热蒸汽壁"},
			{"type": "attack_debuff", "damage": 11, "vulnerable": 2, "label": "高温热浪"},
			{"type": "heavy_attack", "damage": 18, "label": "城墙碾压"},
		],
	})

	_reg({
		"id": "warhammer_titan",
		"name": "战锤巨人",
		"subtitle": "硬质化兵器构筑者",
		"hp": 74,
		"art": "res://assets/art/enemies/warhammer_titan.webp",
		"pattern": [
			{"type": "attack_defend", "damage": 11, "block": 12, "label": "硬质化战锤"},
			{"type": "multi_attack", "damage": 6, "hits": 3, "label": "地刺穿刺阵"},
			{"type": "heavy_attack", "damage": 20, "label": "审判巨锤"},
		],
	})

	# === ELITE TITANS ===
	_reg({
		"id": "jaw_titan",
		"name": "颚之巨人·尤弥尔",
		"subtitle": "【精英】疾风撕裂者",
		"hp": 58,
		"elite": true,
		"art": "res://assets/art/enemies/jaw_titan.webp",
		"pattern": [
			{"type": "multi_attack", "damage": 5, "hits": 2, "label": "利爪连斩"},
			{"type": "attack_debuff", "damage": 9, "vulnerable": 2, "label": "颚齿撕咬"},
			{"type": "buff", "strength": 2, "block": 8, "label": "林间高速机动"},
			{"type": "multi_attack", "damage": 6, "hits": 3, "label": "狂暴扑杀"},
		],
	})

	_reg({
		"id": "beast_titan",
		"name": "兽之巨人·吉克",
		"subtitle": "【精英】投石歼灭者",
		"hp": 84,
		"elite": true,
		"art": "res://assets/art/enemies/beast_titan.webp",
		"pattern": [
			{"type": "buff", "strength": 3, "block": 10, "label": "粉碎巨石准备"},
			{"type": "multi_attack", "damage": 5, "hits": 3, "label": "完美投球齐射"},
			{"type": "attack_debuff", "damage": 12, "weak": 2, "label": "威慑咆哮"},
			{"type": "heavy_attack", "damage": 21, "label": "散弹碎石雨"},
		],
	})

	# === LAYER BOSSES ===
	_reg({
		"id": "female_titan",
		"name": "女型巨人·阿尼",
		"subtitle": "【第57次壁外调查·首领】",
		"hp": 92,
		"boss": true,
		"art": "res://assets/art/enemies/female_titan.webp",
		"pattern": [
			{"type": "attack_defend", "damage": 10, "block": 10, "label": "硬质化格斗架势"},
			{"type": "multi_attack", "damage": 6, "hits": 2, "label": "高段连环回旋踢"},
			{"type": "buff", "strength": 2, "block": 12, "label": "局部硬质化强化"},
			{"type": "attack_debuff", "damage": 13, "vulnerable": 2, "label": "绝命咆哮突袭"},
			{"type": "heavy_attack", "damage": 19, "label": "硬质化重拳击碎"},
		],
	})

	_reg({
		"id": "armored_titan",
		"name": "铠之巨人·莱纳",
		"subtitle": "【第58次壁外调查·首领】",
		"hp": 125,
		"boss": true,
		"art": "res://assets/art/enemies/armored_titan.webp",
		"pattern": [
			{"type": "defend", "block": 18, "label": "全身重甲闭锁"},
			{"type": "attack_defend", "damage": 13, "block": 12, "label": "铁甲冲撞"},
			{"type": "buff", "strength": 3, "block": 10, "label": "决死突击蓄力"},
			{"type": "heavy_attack", "damage": 24, "label": "破城撞击！"},
			{"type": "attack_debuff", "damage": 14, "weak": 2, "label": "震地擒抱"},
		],
	})

	_reg({
		"id": "colossal_titan",
		"name": "超大型巨人·贝尔托特",
		"subtitle": "【第59次壁外调查·最终首领】",
		"hp": 168,
		"boss": true,
		"art": "res://assets/art/enemies/colossal_titan.webp",
		"pattern": [
			{"type": "attack_defend", "damage": 14, "block": 16, "label": "灼热蒸汽喷发"},
			{"type": "attack_debuff", "damage": 15, "vulnerable": 2, "label": "燃烧房屋抛投"},
			{"type": "buff", "strength": 3, "block": 14, "label": "超高温蓄能"},
			{"type": "heavy_attack", "damage": 30, "label": "希干希纳毁灭践踏！"},
			{"type": "multi_attack", "damage": 9, "hits": 3, "label": "暴风蒸汽扫荡"},
		],
	})


static func _reg(d: Dictionary) -> void:
	var e := EnemyData.new()
	e.id = d["id"]
	e.enemy_name = d["name"]
	e.subtitle = d["subtitle"]
	e.max_hp = int(d["hp"])
	e.hp = e.max_hp
	e.art_path = d["art"]
	e.is_elite = bool(d.get("elite", false))
	e.is_boss = bool(d.get("boss", false))
	for step in d["pattern"]:
		e.pattern.append(step)
	_templates[e.id] = e


static func create_enemy(enemy_id: String, hp_scale: float = 1.0) -> EnemyData:
	_ensure_loaded()
	if not _templates.has(enemy_id):
		push_error("EnemyDatabase: unknown enemy id: " + enemy_id)
		return null
	var e: EnemyData = _templates[enemy_id].duplicate_instance()
	if hp_scale != 1.0:
		e.max_hp = maxi(10, int(round(e.max_hp * hp_scale)))
		e.hp = e.max_hp
	return e


static func create_encounter(layer: int, node_type: String) -> Array[EnemyData]:
	_ensure_loaded()
	var list: Array[EnemyData] = []
	match node_type:
		"boss":
			if layer == 1:
				list.append(create_enemy("female_titan"))
			elif layer == 2:
				list.append(create_enemy("armored_titan"))
			else:
				list.append(create_enemy("colossal_titan"))
		"elite":
			if layer == 1:
				list.append(create_enemy("jaw_titan"))
			elif layer == 2:
				list.append(create_enemy("beast_titan"))
			else:
				list.append(create_enemy("beast_titan", 1.15))
				list.append(create_enemy("jaw_titan", 0.9))
		_:
			# Normal encounter pools per layer
			var pools: Array = []
			if layer == 1:
				pools = [
					["smiling_titan"],
					["abnormal_titan", "crawler_titan"],
					["smiling_titan", "crawler_titan"],
				]
			elif layer == 2:
				pools = [
					["cart_titan", "crawler_titan"],
					["rod_titan"],
					["abnormal_titan", "smiling_titan"],
				]
			else:
				pools = [
					["warhammer_titan"],
					["cart_titan", "abnormal_titan"],
					["rod_titan", "crawler_titan"],
				]
			var chosen: Array = pools[randi() % pools.size()]
			var scale := 1.0 + float(layer - 1) * 0.12
			for eid in chosen:
				list.append(create_enemy(String(eid), scale))
	return list
