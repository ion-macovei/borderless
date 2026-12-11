## TurnManager — Advances game time and resolves all queued actions.
## One turn = one day. Costs Iron Coins to advance.
extends Node

signal turn_resolution_started()
signal turn_resolution_finished()

var current_turn: int = 1
var _queued_actions: Array[Dictionary] = []


func advance_turn() -> void:
	if not ResourceManager.can_advance_turn():
		EventBus.notification_pushed.emit("Not enough Iron Coins to advance.", "warning")
		return

	ResourceManager.spend({ ResourceManager.ResourceType.IRON_COINS: ResourceManager.TURN_COST })
	EventBus.turn_ended.emit(current_turn)

	turn_resolution_started.emit()
	await _resolve_all_actions()
	turn_resolution_finished.emit()

	current_turn += 1
	EventBus.turn_advanced.emit(current_turn)
	EventBus.turn_started.emit(current_turn)


func queue_action(action: Dictionary) -> void:
	# action = { type, data, turns_remaining }
	_queued_actions.append(action)
	EventBus.action_queued.emit()


func get_queued_actions() -> Array:
	return _queued_actions


func _resolve_all_actions() -> void:
	var completed: Array[int] = []

	for i in _queued_actions.size():
		var action: Dictionary = _queued_actions[i]
		action["turns_remaining"] -= 1

		if action["turns_remaining"] <= 0:
			_complete_action(action)
			completed.append(i)

	# Remove completed (reverse order to preserve indices)
	completed.reverse()
	for i in completed:
		_queued_actions.remove_at(i)


func _complete_action(action: Dictionary) -> void:
	match action["type"]:
		"build_structure":
			EventBus.structure_built.emit(action["settlement_id"], action["structure_id"])
		"train_unit":
			var unit_type: String = action.get("unit_type", action.get("unit_id", ""))
			var count: int = int(action.get("count", 1))
			GameState.add_unit_to_settlement(action["settlement_id"], unit_type, count)
			EventBus.unit_trained.emit(action["settlement_id"], unit_type)
		"upgrade_structure":
			var sid: String = action["settlement_id"]
			var slot_idx: int = int(action["slot_index"])
			var base_id: String = action["base_id"]
			var new_level: int = int(action["target_level"])
			var new_struct := "%s_lv%d" % [base_id, new_level]
			GameState.replace_structure_at_slot(sid, slot_idx, new_struct)
			EventBus.structure_built.emit(sid, new_struct)
		"move_units":
			# Add the carried units to the destination settlement.
			var to_id: String = action["to"]
			var carried: Array = action.get("units", [])
			if GameState.settlements.has(to_id):
				var dst: Dictionary = GameState.settlements[to_id]
				var dst_units: Array = dst.get("units", [])
				for u in carried:
					var ut: String = u.get("type", "")
					var ct: int = int(u.get("count", 1))
					var merged := false
					for existing in dst_units:
						if existing.get("type", "") == ut:
							existing["count"] = int(existing.get("count", 0)) + ct
							merged = true
							break
					if not merged:
						dst_units.append({ "type": ut, "count": ct })
				dst["units"] = dst_units
			EventBus.units_moved.emit(action["from"], to_id, int(action.get("count", 0)))
		"build_settlement":
			EventBus.settlement_built.emit(action["settlement_data"])
		"battle":
			# Emit battle_started so AutoBattle overlay can catch it.
			# AutoBattle listens to battle_started and runs the sequence,
			# then emits battle_ended when done.
			var attacker: Dictionary = action.get("attacker", {})
			var defender: Dictionary = action.get("defender", {})
			EventBus.battle_started.emit(attacker, defender)
			# Notification so the player knows it's resolving
			EventBus.notification_pushed.emit("Battle resolving...", "info")
