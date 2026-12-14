class_name TalFormat
extends RefCounted
## Zahlen und Zeiten in der Schreibweise der Spielsprache; die Beispiele sind die deutschen.


## 150000 wird "150.000".
static func number(n: int) -> String:
	var digits := str(absi(n))
	var out := ""
	var mark := Sprache.thousands_mark()
	while digits.length() > 3:
		out = mark + digits.right(3) + out
		digits = digits.left(digits.length() - 3)
	return ("-" if n < 0 else "") + digits + out


## Eine Nachkommastelle, ganze Werte ohne.
static func decimal(value: float) -> String:
	var tenths := roundi(value * 10.0)
	if tenths % 10 == 0:
		return number(int(tenths / 10.0))
	return "%s%s%s%d" % ["-" if tenths < 0 else "", number(int(absi(tenths) / 10.0)), Sprache.decimal_mark(), absi(tenths) % 10]


static func percent(share: float) -> String:
	var p := share * 100.0
	return Sprache.t("%s %%") % decimal(p)


static func duration(seconds: int) -> String:
	var s := maxi(seconds, 0)
	if s < 60:
		return "%d s" % s
	var minutes := int(s / 60.0)
	if minutes < 60:
		return "%d min" % minutes
	var hours := int(minutes / 60.0)
	if minutes % 60 == 0:
		return "%d h" % hours
	return "%d h %d min" % [hours, minutes % 60]


## Restzeit, die auch über Tage reicht: "3 Tage 4 h".
static func remaining(seconds: int) -> String:
	var days := int(seconds / float(GameClock.DAY))
	if days < 1:
		return duration(seconds)
	var hours := int((seconds - days * GameClock.DAY) / 3600.0)
	return (Sprache.t("1 Tag %d h") % hours) if days == 1 else (Sprache.t("%d Tage %d h") % [days, hours])
