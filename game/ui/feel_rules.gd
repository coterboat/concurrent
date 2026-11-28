## v2.8 (first): the rules of a battle's feel (battle_feel.gd plays them). Kept apart because it names no autoload,
## so tests/test_v28f.gd can load it. Picture and sound only: none of this reads or changes an outcome.
extends RefCounted

const SHAKE_PX := 16.0 ## the field's furthest throw at full stakes and full motion
const FLASH_MAX := 0.32 ## the flash's peak at full stakes (additive, warm white)
const QUIET := 0.12 ## under these stakes a throw neither shakes nor flashes: three against two stays quick


static func stakes(a: int, b: int, deciding: bool, capital: bool) -> float:
	## how much this throw matters, 0..1: the men at risk (the smaller side as the fight began, twice over: 3 against
	## 2 is next to nothing, 25 against 20 a great deal, and 20 against 3 a mop-up; counted from the start, so a battle's
	## stakes only climb as it goes), whether it can end the battle, and whether a capital hangs on it. A capital's
	## deciding throw is 1
	if capital and deciding:
		return 1.0
	var size: float = clampf(float(2 * mini(a, b) - 5) / 40.0, 0.0, 0.45)
	return clampf(size + (0.3 if deciding else 0.0) + (0.25 if capital else 0.0), 0.0, 1.0)


static func deciding(a: int, b: int, volleys: int) -> bool:
	## this throw can end the battle: one side has no more men than the volleys about to be fired (each costs the
	## loser one man). A side already down to nothing has nothing left to decide
	return a > 0 and b > 0 and mini(a, b) <= maxi(1, volleys)


static func spent(left: int, start: int) -> bool:
	## a line nearly spent wavers: down to a quarter of what it brought (one man for a small garrison, at most five
	## for a great army), and never before it has lost a man
	return left > 0 and left < start and left <= clampi(start / 4, 1, 5)


static func strength(motion: String) -> float:
	## Films: cutscenes and living paintings (all) shake in full; living paintings only, at 60%; still paintings, not at all
	match motion:
		"off":
			return 0.0
		"paintings":
			return 0.6
	return 1.0


static func layers(men: int) -> Array:
	## [[sound, dB]] laid under a volley by the men firing in it: a skirmish is its muskets alone; a company's
	## volley has a rolling echo under it; an army's, the guns and the drum
	if men <= 8:
		return []
	if men <= 20:
		return [["far_volley", -13.0]]
	if men <= 40:
		return [["far_volley", -10.0], ["cannon", -11.0]]
	return [["far_volley", -9.0], ["cannon_big", -9.0], ["drum_boom", -11.0]]


static func shake_px(s: float, p: float) -> float:
	return 0.0 if s < QUIET else SHAKE_PX * pow(s, 1.4) * p


static func flash_alpha(s: float, p: float) -> float:
	return 0.0 if s < QUIET or p <= 0.0 else (0.05 + (FLASH_MAX - 0.05) * s) * minf(1.0, p * 1.4)


static func heard(human_won: bool, human_lost: bool) -> String:
	## the end of a battle as the player hears it: his men's cheer when they won, their groan when they lost; a
	## battle that isn't his (or between two players at one table) is the winner's cheer, as before
	if human_won == human_lost:
		return ""
	return "cheer" if human_won else "groan"
