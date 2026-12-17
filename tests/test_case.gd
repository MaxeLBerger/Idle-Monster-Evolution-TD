class_name TestCase
extends RefCounted

var checks: int = 0
var failures: PackedStringArray = []


func ok(cond: bool, what: String = "Bedingung") -> void:
	checks += 1
	if not cond:
		failures.append(what)


func eq(actual: Variant, expected: Variant, what: String = "Wert") -> void:
	ok(actual == expected, "%s: erwartet %s, war %s" % [what, expected, actual])
