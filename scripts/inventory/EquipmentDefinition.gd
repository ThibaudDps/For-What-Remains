class_name EquipmentDefinition
extends Resource

enum SlotFamily { WEAPON, ARMOR, RELIC, ECHO }
enum Rarity { COMMON, UNCOMMON, RARE, ANCIENT, ETHEREAL }

const IDENTIFICATION_COST := 5
const RARITY_SELL_VALUES: Array[int] = [3, 8, 18, 150, 350]
const RARITY_RESONANCE_COSTS: Array[int] = [2, 4, 8, 12, 20]
const RARITY_NAMES: Array[String] = ["Commun", "Inhabituel", "Rare", "Ancien", "Éthéré"]

@export var item_id: StringName = &"equipment_unknown"
@export var display_name := "Équipement inconnu"
@export_multiline var description := ""
@export var icon: Texture2D
@export var slot_family := SlotFamily.WEAPON
@export var rarity := Rarity.COMMON
@export_range(1, 20, 1) var resonance_cost := 1
@export_range(0, 20, 1) var power := 0
@export_range(0, 20, 1) var vitality := 0
@export_range(0, 20, 1) var haste := 0
@export_range(1, 500, 1) var sell_value := 1


func get_bonus_text() -> String:
	var bonuses: Array[String] = []
	if power > 0:
		bonuses.append("Puissance +%d" % power)
	if vitality > 0:
		bonuses.append("Vitalité +%d" % vitality)
	if haste > 0:
		bonuses.append("Hâte +%d" % haste)
	return ", ".join(bonuses) if not bonuses.is_empty() else "Aucun bonus"


func get_rarity_name() -> String:
	return rarity_name(rarity)


func apply_identified_rarity(identified_rarity: Rarity) -> void:
	rarity = identified_rarity
	var tier := int(rarity)
	if tier > 0:
		match slot_family:
			SlotFamily.WEAPON:
				power += tier
			SlotFamily.ARMOR:
				vitality += tier
			SlotFamily.RELIC:
				power += ceili(tier * 0.5)
				vitality += floori(tier * 0.5)
			SlotFamily.ECHO:
				haste += tier
	resonance_cost = rarity_resonance_cost(rarity)
	sell_value = maxi(sell_value, rarity_sell_value(rarity))


static func rarity_name(value: Rarity) -> String:
	var index := clampi(int(value), 0, RARITY_NAMES.size() - 1)
	return RARITY_NAMES[index]


static func identification_cost(_value: Rarity) -> int:
	return IDENTIFICATION_COST


static func rarity_sell_value(value: Rarity) -> int:
	var index := clampi(int(value), 0, RARITY_SELL_VALUES.size() - 1)
	return RARITY_SELL_VALUES[index]


static func rarity_resonance_cost(value: Rarity) -> int:
	var index := clampi(int(value), 0, RARITY_RESONANCE_COSTS.size() - 1)
	return RARITY_RESONANCE_COSTS[index]
