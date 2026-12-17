class_name UnitFactory
extends RefCounted
## Einzige Stelle, die Figuren baut. Auch das Lager nutzt sie für Porträts.
## Baupläne werden einmal je Art und Stufe gebaut, alle Figuren teilen Meshes und Materialien.
## Unbekannte IDs (neue Inhalte ohne eigenes Modell) bekommen eine Ersatzfigur.

const FALLBACK_COLOR := Color("c98bd0")
const FALLBACK_FOG := Color("8d93b8")

static var _plans: Dictionary = {}


## `start` legt die Animationsphase fest (Prüfungen); ohne ihn wippt jede Figur anders.
static func monster(id: String, stage: int, start: float = -1.0) -> UnitFigure:
	var s := clampi(stage, 1, MonsterCatalog.MAX_STAGE)
	var key := "monster:%s:%d" % [id, s]
	if not _plans.has(key):
		_plans[key] = _monster_plan(id, s)
	var figure := UnitFigure.new()
	figure.name = "%s_%d" % [id, s]
	figure.hero_id = id
	figure.hero_stage = s
	figure.setup(_plans[key], start)
	return figure


static func enemy(id: String) -> UnitFigure:
	var def: Dictionary = EnemyCatalog.ALL.get(id, {})
	var size := float(def.get("size", 0.45))
	var color: Color = def.get("color", FALLBACK_FOG)
	var model: String = id if EnemyModels.REFERENCE.has(id) else "nebling"
	var key := "enemy:%s" % id
	if not _plans.has(key):
		var plan := EnemyModels.build(model, color)
		var factor := size / float(EnemyModels.REFERENCE[model])
		plan.scale = factor
		plan.height *= factor
		plan.radius *= factor
		plan.hover *= factor
		_plans[key] = plan
	var figure := UnitFigure.new()
	figure.name = id
	figure.setup(_plans[key])
	return figure


## Richtet Licht und Kamera für ein Porträt ein. In viewport muss die Figur schon hängen
## (oder danach hinzukommen); der Viewport braucht eine eigene Welt (own_world_3d).
static func portrait_setup(viewport: Node, figure: UnitFigure) -> Camera3D:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("c4ccff")
	env.environment.ambient_light_energy = 0.55
	viewport.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -32, 0)
	sun.light_color = Color("fff0d8")
	viewport.add_child(sun)
	var camera := portrait_camera(figure)
	viewport.add_child(camera)
	camera.current = true
	return camera


## Kamera, die eine Figur (quadratisches Bild) ganz und formatfüllend zeigt.
static func portrait_camera(figure: UnitFigure, fov: float = 24.0) -> Camera3D:
	var camera := Camera3D.new()
	camera.fov = fov
	var box := figure.bounds()
	var center := box.get_center()
	var dir := Vector3(0.28, 0.32, 1.0).normalized()
	var basis := Basis.looking_at(-dir)
	var slope := tan(deg_to_rad(fov * 0.5)) * 0.94
	var distance := 0.5
	for i in 8:
		var corner := (box.get_endpoint(i) - center) * basis
		# Ecken der Hüllbox etwas einrücken: die Figuren sind rund.
		distance = maxf(distance, corner.z + maxf(absf(corner.x), absf(corner.y)) * 0.9 / slope)
	camera.position = center + dir * distance
	camera.basis = basis
	return camera


static func _monster_plan(id: String, stage: int) -> FigureBlueprint:
	var def: Dictionary = MonsterCatalog.ALL.get(id, {})
	var color: Color = def.get("color", FALLBACK_COLOR)
	match id:
		"moosling": return ModelMoosling.build(stage, color)
		"glutfunk": return ModelGlutfunk.build(stage, color)
		"troepfling": return ModelTroepfling.build(stage, color)
		"wolkling": return ModelWolkling.build(stage, color)
		"kiesling": return ModelKiesling.build(stage, color)
		"pilzling": return ModelPilzling.build(stage, color)
		"leuchtling": return ModelLeuchtling.build(stage, color)
		"zirpel": return ModelZirpel.build(stage, color)
		"perling": return ModelPerling.build(stage, color)
		"kristalling": return ModelKristalling.build(stage, color)
		"pusteling": return ModelPusteling.build(stage, color)
		"flammling": return ModelFlammling.build(stage, color)
		"rankling": return ModelRankling.build(stage, color)
		"frostling": return ModelFrostling.build(stage, color)
		"glimmer": return ModelGlimmer.build(stage, color)
		"bernling": return ModelBernling.build(stage, color)
		"falkling": return ModelFalkling.build(stage, color)
		"zunderling": return ModelZunderling.build(stage, color)
		"klettling", "russling", "wogling", "schuerfling", "segling", "taktling":
			return HeroCompanions.build(id, stage, color)
	return ModelFallback.build(stage, color)
