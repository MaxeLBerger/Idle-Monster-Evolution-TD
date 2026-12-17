extends SceneTree
## Bewegungsprüfung im laufenden Szenenbaum, damit auch die gebundenen
## Tweens aktiv sind. Läuft mit --fixed-fps 60 ohne Grafikfenster.


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var passed := 0
	var failed := 0
	for calm: bool in [false, true]:
		ValleyView.calm_motion = calm
		ValleyView.low_detail = calm
		for id: String in MapData.ids():
			var view := ValleyView.new()
			root.add_child(view)
			view.build(MapData.new(id), calm, calm)
			var before := {}
			for node in view.get_children():
				if node is MeshInstance3D:
					before[node] = node.transform
			# Mindestens ein Tropfen der Grotte muss seinen Fall begonnen haben.
			for i in 65:
				await process_frame
			var moved := 0
			for node: MeshInstance3D in before:
				if not node.transform.is_equal_approx(before[node]):
					moved += 1
			var valid := not before.is_empty() and (moved == 0 if calm else moved > 0)
			if valid:
				passed += 1
			else:
				failed += 1
			print("  %s %s ruhig=%s bewegt=%d" % ["ok" if valid else "FEHL", id, calm, moved])
			view.free()
			await process_frame
	print("SUMMARY suite=ambient_motion passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)

