class_name HitStop
extends RefCounted
## Arrêt sur image à l'instant du contact : le jeu se fige quelques dizaines de millisecondes.
## C'est le retour qui donne du poids à un coup. Durées volontairement courtes : au-delà, le combat colle.

## Coup normal qui ne tue pas.
const LIGHT := 0.05
## Coup critique : entre le coup normal et la mort.
const CRITICAL := 0.08
## Coup fatal : la mort pèse plus lourd qu'un coup.
const HEAVY := 0.11
## Mise à mort brutale : l'ennemi est tranché, le temps se suspend nettement.
const BRUTAL := 0.17
## Échelle de temps pendant le gel. Pas tout à fait zéro : un filet de mouvement subsiste.
const FROZEN_SCALE := 0.02

static var _frozen_until_msec := 0


## Fige le jeu pour `duration` secondes. Deux gels qui se chevauchent ne s'additionnent pas :
## le plus long des deux gagne, pour qu'une volée de coups ne bloque pas le jeu.
static func freeze(tree: SceneTree, duration: float) -> void:
	if tree == null or duration <= 0.0:
		return
	var now := Time.get_ticks_msec()
	var requested_end := now + int(duration * 1000.0)
	if requested_end <= _frozen_until_msec:
		return
	_frozen_until_msec = requested_end
	Engine.time_scale = FROZEN_SCALE
	# `ignore_time_scale` : sans lui, le minuteur serait ralenti par le gel qu'il doit lever.
	var timer := tree.create_timer(duration, true, false, true)
	timer.timeout.connect(_release.bind(requested_end))


static func is_frozen() -> bool:
	return Time.get_ticks_msec() < _frozen_until_msec


## Lève le gel, sauf si un gel plus long a été demandé entre-temps.
static func _release(expected_end: int) -> void:
	if expected_end < _frozen_until_msec:
		return
	_frozen_until_msec = 0
	Engine.time_scale = 1.0


## Filet de sécurité : à appeler quand on quitte une expédition ou qu'on recharge une scène.
static func reset() -> void:
	_frozen_until_msec = 0
	Engine.time_scale = 1.0
