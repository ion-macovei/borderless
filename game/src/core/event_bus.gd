## EventBus — Global signal hub for cross-system communication.
## All game systems emit and listen here instead of direct references.
extends Node

# --- Turn signals ---
signal turn_started(turn_number: int)
signal turn_ended(turn_number: int)
signal turn_advanced(turn_number: int)

# --- Resource signals ---
signal resources_changed(resources: Dictionary)
signal resource_insufficient(resource_type: String, needed: int, available: int)

# --- Settlement signals ---
signal settlement_selected(settlement: Node)
signal settlement_deselected()
signal settlement_built(settlement_data: Dictionary)
signal structure_built(settlement_id: String, structure_id: String)
signal structure_build_started(settlement_id: String, structure_id: String, turns_remaining: int)

# --- Unit signals ---
signal unit_trained(settlement_id: String, unit_type: String)
signal units_moved(from_settlement: String, to_territory: String, unit_count: int)

# --- Combat signals ---
signal battle_started(attacker_data: Dictionary, defender_data: Dictionary)
signal battle_ended(result: Dictionary)

# --- Action queue ---
signal action_queued()

# --- UI signals ---
signal panel_open_requested(panel_type: String, data: Dictionary)
signal panel_close_requested(panel_type: String)
signal objective_updated(title: String, text: String)
signal notification_pushed(message: String, type: String)
