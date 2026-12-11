class_name ExpeditionMapGenerator
extends RefCounted

const NODE_BATTLE := "battle"
const NODE_ELITE := "elite"
const NODE_CAMP := "camp"
const NODE_BOSS := "boss"

const NUM_COLS := 5
const NUM_ROWS := 6 # Rows 0..4 are expedition floors, Row 5 is Boss


static func get_layer_name(layer: int) -> String:
	return "第%d次壁外调查" % (layer + 56)


static func get_layer_subtitle(layer: int) -> String:
	match layer:
		1:
			return "巨木之森突围战 · 首领：女型巨人"
		2:
			return "玛利亚之墙前哨战 · 首领：铠之巨人"
		3:
			return "希干希纳区决战 · 首领：超大型巨人"
		_:
			return "壁外远征"


static func get_layer_bg(layer: int) -> String:
	match layer:
		1:
			return "res://assets/art/bg/bg_layer1.jpg"
		2:
			return "res://assets/art/bg/bg_layer2.jpg"
		_:
			return "res://assets/art/bg/bg_layer3.jpg"


static func generate_layer_map(layer: int) -> Dictionary:
	# Grid-based planar non-crossing DAG carved by random scouting walks.
	# Guarantees:
	# 1. Genuine per-layer/per-run randomness in lane shape, forks, and node counts.
	# 2. Strictly ZERO edge crossings between adjacent rows (planar order preserved).
	# 3. Strategic trade-offs: one flank leans High-Risk/High-Reward (Elites), the other leans Safe/Rest (Camps).
	# 4. Presence of independent corridor nodes (in_degree == 1 and out_degree == 1) that commit the player to a line.

	var active_grid: Dictionary = {} # key "r_c" -> true
	var edges: Dictionary = {}       # key "r_c" -> Array[int] (next cols at r+1)
	var row_edges: Array = []        # row_edges[r] = Array[Vector2i(from_col, to_col)]
	for _r in range(NUM_ROWS - 1):
		row_edges.append([])

	# 1. Choose 3 distinct starting columns on Row 0 (randomized spread across 5 lanes)
	var start_patterns: Array = [
		[0, 2, 4],
		[0, 2, 3],
		[1, 2, 4],
		[0, 1, 4],
		[0, 3, 4],
	]
	var start_cols: Array = start_patterns[randi() % start_patterns.size()].duplicate()

	# Pick one outer lane (first or last starter) to act as a committed/independent corridor for most floors
	var independent_idx: int = 0 if randf() < 0.5 else (start_cols.size() - 1)

	# 2. Carve 3 primary paths from Row 0 -> Row 4 (strictly non-crossing)
	for p_idx in start_cols.size():
		var col: int = int(start_cols[p_idx])
		active_grid["0_%d" % col] = true
		var is_corridor := (p_idx == independent_idx)

		for r in range(0, NUM_ROWS - 2): # r = 0, 1, 2, 3 -> next row r+1 in 1..4
			var key := "%d_%d" % [r, col]
			var candidates: Array[int] = []
			if is_corridor and r <= 2:
				# Keep this corridor mostly straight so nodes stay independent (1-in, 1-out)
				candidates.append(col)
				if r == 2 and randf() < 0.35:
					var inward := col + (1 if col == 0 else (-1 if col == NUM_COLS - 1 else 0))
					if inward != col:
						candidates.append(inward)
			else:
				for dc in [-1, 0, 1]:
					var nc: int = col + int(dc)
					if nc >= 0 and nc < NUM_COLS:
						candidates.append(nc)

			# Filter strictly against crossing any existing edge on row r -> r+1
			var valid: Array[int] = []
			for nc in candidates:
				if not _would_cross(row_edges[r], col, nc):
					valid.append(nc)
			if valid.is_empty():
				valid.append(col)

			# Weight straight movement higher than diagonal to avoid spiderweb tangles
			var chosen_next := _pick_weighted_next(col, valid, is_corridor)
			_add_grid_edge(edges, row_edges, active_grid, r, col, chosen_next)
			col = chosen_next

	# 3. Add 1 or 2 controlled tactical fork branches (strictly non-crossing, sparing the independent corridor)
	var forks_added := 0
	var target_forks := 1 + (randi() % 2) # 1 or 2 strategic forks per layer
	var fork_rows: Array = [0, 1, 2, 3]
	fork_rows.shuffle()
	for fr in fork_rows:
		if forks_added >= target_forks:
			break
		var r: int = int(fr)
		var cols_in_row := _get_active_cols_in_row(active_grid, r)
		cols_in_row.shuffle()
		for c in cols_in_row:
			if forks_added >= target_forks:
				break
			var k := "%d_%d" % [r, c]
			var existing_next: Array = edges.get(k, [])
			if existing_next.size() >= 2:
				continue
			# Prefer forking into a neighboring column that creates a real tactical choice
			var deltas := [-1, 1]
			deltas.shuffle()
			for dc in deltas:
				var nc: int = c + dc
				if nc < 0 or nc >= NUM_COLS:
					continue
				if existing_next.has(nc):
					continue
				if _would_cross(row_edges[r], c, nc):
					continue
				# Only fork into an already-active next node or carve a short clean branch to Boss
				var next_key := "%d_%d" % [r + 1, nc]
				if active_grid.has(next_key):
					# Avoid making every node cross-linked; keep some corridors isolated
					var cur_in := _count_incoming(row_edges[r], nc)
					if cur_in >= 2:
						continue
					_add_grid_edge(edges, row_edges, active_grid, r, c, nc)
					forks_added += 1
					break
				elif r <= 2 and _get_active_cols_in_row(active_grid, r + 1).size() < 4:
					# Carve a fresh side branch node that continues forward without crossing
					_add_grid_edge(edges, row_edges, active_grid, r, c, nc)
					var cur_c := nc
					for rr in range(r + 1, NUM_ROWS - 2):
						var step_cands: Array[int] = []
						for sdc in [0, -1, 1]:
							var snc: int = cur_c + int(sdc)
							if snc >= 0 and snc < NUM_COLS and not _would_cross(row_edges[rr], cur_c, snc):
								step_cands.append(snc)
						var s_next := _pick_weighted_next(cur_c, step_cands, true)
						_add_grid_edge(edges, row_edges, active_grid, rr, cur_c, s_next)
						cur_c = s_next
					forks_added += 1
					break

	# 4. Build final node dictionary & rows array
	var nodes: Dictionary = {}
	var rows: Array = []
	for r in range(NUM_ROWS - 1):
		var row_ids: Array[String] = []
		var cols_in_row := _get_active_cols_in_row(active_grid, r)
		for c in cols_in_row:
			var nid := "L%d_R%d_C%d" % [layer, r, c]
			# Planar column X with gentle organic jitter that never reorders columns
			var x_base: float = 0.14 + 0.18 * float(c)
			var x_jitter: float = randf_range(-0.022, 0.022)
			var y_norm: float = 0.89 - 0.78 * float(r) / float(NUM_ROWS - 1)
			var next_ids: Array[String] = []
			var key := "%d_%d" % [r, c]
			if r == NUM_ROWS - 2:
				next_ids.append("L%d_R%d_C2" % [layer, NUM_ROWS - 1])
			else:
				var next_cols: Array = edges.get(key, []).duplicate()
				next_cols.sort()
				for nc in next_cols:
					next_ids.append("L%d_R%d_C%d" % [layer, r + 1, int(nc)])
			nodes[nid] = {
				"id": nid,
				"layer": layer,
				"row": r,
				"col": c,
				"type": NODE_BATTLE,
				"x_norm": clampf(x_base + x_jitter, 0.10, 0.90),
				"y_norm": y_norm,
				"next": next_ids,
				"cleared": false,
				"independent": false,
				"lane_role": "balanced",
			}
			row_ids.append(nid)
		rows.append(row_ids)

	# Boss node at top center (Row 5)
	var boss_id := "L%d_R%d_C2" % [layer, NUM_ROWS - 1]
	nodes[boss_id] = {
		"id": boss_id,
		"layer": layer,
		"row": NUM_ROWS - 1,
		"col": 2,
		"type": NODE_BOSS,
		"x_norm": 0.50,
		"y_norm": 0.11,
		"next": [] as Array[String],
		"cleared": false,
		"independent": false,
		"lane_role": "boss",
	}
	rows.append([boss_id] as Array[String])

	# 5. Compute in-degree / out-degree and mark independent corridor nodes (1-in, 1-out on middle floors)
	var in_deg: Dictionary = {}
	for nid in nodes.keys():
		in_deg[nid] = 0
	for nid in nodes.keys():
		for to_id in nodes[nid]["next"]:
			if in_deg.has(to_id):
				in_deg[to_id] += 1

	for nid in nodes.keys():
		var nd: Dictionary = nodes[nid]
		var r: int = int(nd["row"])
		if r >= 1 and r <= NUM_ROWS - 2:
			var out_d: int = (nd["next"] as Array).size()
			var in_d: int = int(in_deg.get(nid, 0))
			nd["independent"] = (in_d == 1 and out_d == 1)

	# 6. Assign strategic trade-off node types (Risk vs Rest flank bias + Slay the Spire pacing rules)
	_assign_strategic_node_types(nodes, rows, in_deg)

	return {
		"layer": layer,
		"name": get_layer_name(layer),
		"subtitle": get_layer_subtitle(layer),
		"nodes": nodes,
		"rows": rows,
	}


static func _would_cross(existing_row_edges: Array, from_c: int, to_c: int) -> bool:
	for e in existing_row_edges:
		var ev: Vector2i = e
		if (from_c < ev.x and to_c > ev.y) or (from_c > ev.x and to_c < ev.y):
			return true
	return false


static func _pick_weighted_next(cur_col: int, valid: Array[int], prefer_straight: bool) -> int:
	if valid.is_empty():
		return cur_col
	if valid.size() == 1:
		return valid[0]
	if valid.has(cur_col):
		var straight_prob := 0.78 if prefer_straight else 0.54
		if randf() < straight_prob:
			return cur_col
	var others: Array[int] = []
	for c in valid:
		if c != cur_col:
			others.append(c)
	if others.is_empty():
		return cur_col
	return others[randi() % others.size()]


static func _add_grid_edge(edges: Dictionary, row_edges: Array, active_grid: Dictionary, r: int, from_c: int, to_c: int) -> void:
	var fk := "%d_%d" % [r, from_c]
	var tk := "%d_%d" % [r + 1, to_c]
	active_grid[fk] = true
	active_grid[tk] = true
	if not edges.has(fk):
		edges[fk] = []
	if not (edges[fk] as Array).has(to_c):
		(edges[fk] as Array).append(to_c)
		(row_edges[r] as Array).append(Vector2i(from_c, to_c))


static func _get_active_cols_in_row(active_grid: Dictionary, r: int) -> Array[int]:
	var cols: Array[int] = []
	for c in range(NUM_COLS):
		if active_grid.has("%d_%d" % [r, c]):
			cols.append(c)
	return cols


static func _count_incoming(existing_row_edges: Array, to_c: int) -> int:
	var n := 0
	for e in existing_row_edges:
		if (e as Vector2i).y == to_c:
			n += 1
	return n


static func _assign_strategic_node_types(nodes: Dictionary, rows: Array, _in_deg: Dictionary) -> void:
	# Flip which flank is High-Risk (Elite heavy) vs Safe (Camp heavy) each layer/run!
	var elite_on_left := randf() < 0.5

	# Build parent lookup so we never place two Camps or two Elites back-to-back on the same path
	var parents: Dictionary = {}
	for nid in nodes.keys():
		parents[nid] = []
	for nid in nodes.keys():
		for to_id in nodes[nid]["next"]:
			if parents.has(to_id):
				(parents[to_id] as Array).append(nid)

	# Row 0: always Battle (opening skirmish)
	for nid in rows[0]:
		nodes[nid]["type"] = NODE_BATTLE

	# Middle rows 1..4: assign with clear flank identity + randomness
	var elite_count := 0
	var camp_count := 0

	for r in range(1, NUM_ROWS - 1):
		var row_ids: Array = rows[r]
		for nid in row_ids:
			var nd: Dictionary = nodes[nid]
			var c: int = int(nd["col"])
			var is_elite_flank := (c <= 1) if elite_on_left else (c >= 3)
			var is_camp_flank := (c >= 3) if elite_on_left else (c <= 1)

			if is_elite_flank:
				nd["lane_role"] = "risk"
			elif is_camp_flank:
				nd["lane_role"] = "safe"
			else:
				nd["lane_role"] = "balanced"

			var parent_has_camp := _any_parent_is(nodes, parents[nid], NODE_CAMP)
			var parent_has_elite := _any_parent_is(nodes, parents[nid], NODE_ELITE)

			var chosen := NODE_BATTLE
			if r == 1:
				# Early choice: safe flank can offer early camp, risk flank stays battle
				if is_camp_flank and not parent_has_camp and randf() < 0.65:
					chosen = NODE_CAMP
			elif r == 2:
				# Mid-early trade-off: risk flank spawns Elite, safe flank spawns Battle or Camp
				if is_elite_flank and not parent_has_elite:
					chosen = NODE_ELITE
				elif is_camp_flank and not parent_has_camp and randf() < 0.55:
					chosen = NODE_CAMP
				elif not is_elite_flank and not is_camp_flank and randf() < 0.35:
					chosen = NODE_CAMP
			elif r == 3:
				# Mid-late: recovery chance before final approach, or elite on balanced/risk
				if not parent_has_camp and (is_camp_flank or (not is_elite_flank and randf() < 0.60)):
					chosen = NODE_CAMP
				elif is_elite_flank and not parent_has_elite and randf() < 0.55:
					chosen = NODE_ELITE
			elif r == 4:
				# Pre-Boss floor: dramatic final trade-off! Elite gatekeeper vs pre-Boss Camp vs Battle
				if is_elite_flank and not parent_has_elite:
					chosen = NODE_ELITE
				elif not parent_has_camp and (is_camp_flank or randf() < 0.55):
					chosen = NODE_CAMP
				else:
					chosen = NODE_BATTLE

			nd["type"] = chosen
			if chosen == NODE_ELITE:
				elite_count += 1
			elif chosen == NODE_CAMP:
				camp_count += 1

	# Guarantee every layer has at least 2 Elites and at least 2 Camps so route trade-offs are always rich
	if elite_count < 2:
		for r in [2, 4, 3]:
			if elite_count >= 2:
				break
			for nid in rows[r]:
				if nodes[nid]["type"] == NODE_BATTLE and not _any_parent_is(nodes, parents[nid], NODE_ELITE):
					nodes[nid]["type"] = NODE_ELITE
					elite_count += 1
					break

	if camp_count < 2:
		for r in [3, 4, 1]:
			if camp_count >= 2:
				break
			for nid in rows[r]:
				if nodes[nid]["type"] == NODE_BATTLE and not _any_parent_is(nodes, parents[nid], NODE_CAMP):
					nodes[nid]["type"] = NODE_CAMP
					camp_count += 1
					break


static func _any_parent_is(nodes: Dictionary, parent_ids: Array, target_type: String) -> bool:
	for pid in parent_ids:
		if nodes.has(pid) and nodes[pid]["type"] == target_type:
			return true
	return false


static func has_any_edge_crossing(map_data: Dictionary) -> bool:
	var nodes: Dictionary = map_data.get("nodes", {})
	var rows: Array = map_data.get("rows", [])
	for r in range(rows.size() - 2): # Check rows 0..3 -> 1..4 (row 4 converges to single boss)
		var segs: Array[Vector2i] = []
		for nid in rows[r]:
			var fn: Dictionary = nodes[nid]
			var fc: int = int(fn["col"])
			for to_id in fn["next"]:
				var tc: int = int(nodes[to_id]["col"])
				for prev in segs:
					if (fc < prev.x and tc > prev.y) or (fc > prev.x and tc < prev.y):
						return true
				segs.append(Vector2i(fc, tc))
	return false


static func count_independent_nodes(map_data: Dictionary) -> int:
	var nodes: Dictionary = map_data.get("nodes", {})
	var n := 0
	for nid in nodes.keys():
		if bool(nodes[nid].get("independent", false)):
			n += 1
	return n


static func get_node_label(node_type: String) -> String:
	match node_type:
		NODE_BATTLE:
			return "巨人遭遇"
		NODE_ELITE:
			return "精英巨人"
		NODE_CAMP:
			return "兵团营地"
		NODE_BOSS:
			return "调查首领"
		_:
			return "据点"


static func get_node_icon(node_type: String) -> String:
	match node_type:
		NODE_BATTLE:
			return "⚔"
		NODE_ELITE:
			return "☠"
		NODE_CAMP:
			return "🔥"
		NODE_BOSS:
			return "👑"
		_:
			return "●"
