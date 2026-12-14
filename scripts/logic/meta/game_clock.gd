class_name GameClock
extends RefCounted
## Zeitrechnung mit Schutz gegen Zurückstellen der Uhr: Der Stand merkt sich den höchsten
## gesehenen Zeitpunkt (Profile.last_seen). Liegt die Uhr davor, wird mit dem gemerkten
## Zeitpunkt gerechnet, es entsteht also erst wieder Ertrag, wenn die Zeit aufgeholt hat.

const DAY := 86400
## Tageswechsel um 4 Uhr Ortszeit: wer nach Mitternacht spielt, bleibt im selben Tag.
const DAY_START_HOUR := 4
const WARN_SECONDS := 600
## Wer die Uhr einmal aus Versehen weit vorgestellt hatte, wartet höchstens so lange.
const MAX_LOCKOUT := 3 * DAY


static func now() -> int:
	return int(Time.get_unix_time_from_system())


static func utc_offset() -> int:
	return int(Time.get_time_zone_from_system().get("bias", 0)) * 60


static func day_index(at: int, offset: int = utc_offset()) -> int:
	return floori((at + offset - DAY_START_HOUR * 3600) / float(DAY))


static func seconds_until_next_day(at: int, offset: int = utc_offset()) -> int:
	return DAY - posmod(at + offset - DAY_START_HOUR * 3600, DAY)


static func effective(p: Profile, at: int) -> int:
	return maxi(at, p.last_seen)


static func is_rolled_back(p: Profile, at: int) -> bool:
	return at < p.last_seen - WARN_SECONDS


## Merkt sich den Zeitpunkt und liefert den, mit dem gerechnet werden soll.
static func observe(p: Profile, at: int) -> int:
	if p.last_seen - at > MAX_LOCKOUT:
		p.last_seen = at + MAX_LOCKOUT
		p.last_collect = mini(p.last_collect, p.last_seen)
	p.last_seen = maxi(p.last_seen, at)
	return p.last_seen
