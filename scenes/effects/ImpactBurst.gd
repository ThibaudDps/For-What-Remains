class_name ImpactBurst
extends Node2D
## Éclat d'impact dessiné par code : des carrés noirs projetés depuis le point de contact.
## Il est placé derrière les personnages, pour que le coup semble les traverser.
## Aucun asset requis ; se libère tout seul.

const LIFETIME := 0.42

var _shards: Array[Dictionary] = []
var _age := 0.0


## `power` 1.0 = coup normal, 2.0 = coup fatal (plus de carrés, plus loin).
func setup(direction: Vector2, power: float, rng_seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var base_angle := direction.angle() if not direction.is_zero_approx() else 0.0
	var spread := 0.9 if power < 1.5 else TAU * 0.5
	var count := int(roundf(7.0 * power))
	for i in count:
		var angle := base_angle + rng.randf_range(-spread, spread)
		var speed := rng.randf_range(90.0, 150.0 * power)
		_shards.append({
			"pos": Vector2.ZERO,
			"vel": Vector2(cos(angle), sin(angle)) * speed,
			"size": rng.randf_range(3.0, 6.0) * (1.0 if power < 1.5 else 1.4),
		})


func _process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
		return
	for shard in _shards:
		shard["pos"] = (shard["pos"] as Vector2) + (shard["vel"] as Vector2) * delta
		shard["vel"] = (shard["vel"] as Vector2) * pow(0.03, delta)
	queue_redraw()


func _draw() -> void:
	var fade := 1.0 - _age / LIFETIME
	for shard in _shards:
		var size: float = (shard["size"] as float) * fade
		if size <= 0.5:
			continue
		var pos: Vector2 = (shard["pos"] as Vector2) - Vector2(size, size) * 0.5
		draw_rect(Rect2(pos, Vector2(size, size)), Color(0.04, 0.04, 0.04))
