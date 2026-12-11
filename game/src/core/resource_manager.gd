## ResourceManager — Tracks and modifies all six game resources.
## Iron Coins replace Silver Shields. All costs go through here.
extends Node

# Resource types
enum ResourceType {
	IRON_COINS,
	FOOD,
	LUMBER,
	STONE,
	METAL,
	VALOR
}

const RESOURCE_NAMES: Dictionary = {
	ResourceType.IRON_COINS: "Iron Coins",
	ResourceType.FOOD:       "Food",
	ResourceType.LUMBER:     "Lumber",
	ResourceType.STONE:      "Stone",
	ResourceType.METAL:      "Metal",
	ResourceType.VALOR:      "Valor",
}

# Starting resources (matching Demacia Rising early game feel)
var _resources: Dictionary = {
	ResourceType.IRON_COINS: 500,
	ResourceType.FOOD:       3,
	ResourceType.LUMBER:     200,
	ResourceType.STONE:      40,
	ResourceType.METAL:      40,
	ResourceType.VALOR:      0,
}

# Food max capacity (scales with farms built)
var food_capacity: int = 3

# Cost to advance a turn (scales with kingdom size later)
const TURN_COST: int = 10


func get_resource(type: ResourceType) -> int:
	return _resources.get(type, 0)


func get_all() -> Dictionary:
	return _resources.duplicate()


func has_enough(costs: Dictionary) -> bool:
	for type in costs:
		if _resources.get(type, 0) < costs[type]:
			return false
	return true


func spend(costs: Dictionary) -> bool:
	if not has_enough(costs):
		for type in costs:
			if _resources.get(type, 0) < costs[type]:
				EventBus.resource_insufficient.emit(
					RESOURCE_NAMES[type],
					costs[type],
					_resources.get(type, 0)
				)
		return false
	for type in costs:
		_resources[type] -= costs[type]
	EventBus.resources_changed.emit(_resources.duplicate())
	return true


func add(type: ResourceType, amount: int) -> void:
	_resources[type] = _resources.get(type, 0) + amount
	# Clamp food to capacity
	if type == ResourceType.FOOD:
		_resources[type] = min(_resources[type], food_capacity)
	EventBus.resources_changed.emit(_resources.duplicate())


func add_batch(gains: Dictionary) -> void:
	for type in gains:
		_resources[type] = _resources.get(type, 0) + gains[type]
	EventBus.resources_changed.emit(_resources.duplicate())


func can_advance_turn() -> bool:
	return _resources.get(ResourceType.IRON_COINS, 0) >= TURN_COST
