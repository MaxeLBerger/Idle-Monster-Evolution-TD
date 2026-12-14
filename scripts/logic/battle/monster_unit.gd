class_name MonsterUnit
extends RefCounted

var id: String
var stage: int = 1
var level: int = 1
var boost: int = 1
var slot: int = 0
var pos: Vector2
var stats: Dictionary
var cooldown: float = 0.0
var spent: int = 0
