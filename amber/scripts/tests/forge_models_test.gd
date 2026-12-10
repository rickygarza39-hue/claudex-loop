extends SceneTree
## Checks the Forge Studios killer models: each loads, stands at its slot height,
## and brings a clip that actually moves the skeleton.
## godot --headless --path . --script res://scripts/tests/forge_models_test.gd

func _find(n: Node, cls: String) -> Node:
	if n.is_class(cls):
		return n
	for c in n.get_children():
		var r := _find(c, cls)
		if r != null:
			return r
	return null


func _initialize() -> void:
	var fails := 0
	for slot in Defs.KILLER_SLOTS:
		if not Models.has_external(slot):
			print("SKIP %s: no imported model" % slot)
			continue
		var n := Models.make(slot)
		root.add_child(n)
		var aabb := Models._aabb_of(n, Transform3D.IDENTITY)
		var target: float = Models.SLOTS[slot][0]
		var ap := _find(n, "AnimationPlayer") as AnimationPlayer
		var sk := _find(n, "Skeleton3D") as Skeleton3D
		var moved := 0.0
		if ap != null and sk != null:
			var clips := ap.get_animation_list()
			var clip: StringName = clips[0] if String(clips[0]) != "RESET" or clips.size() == 1 else clips[1]
			ap.play(clip)
			ap.seek(0.0, true)
			var a := []
			for b in sk.get_bone_count():
				a.append(sk.get_bone_pose_rotation(b))
			ap.seek(ap.get_animation(clip).length * 0.5, true)
			for b in sk.get_bone_count():
				moved += (a[b] as Quaternion).angle_to(sk.get_bone_pose_rotation(b))
		var ok := absf(aabb.size.y - target) < target * 0.1 and moved > 0.1
		if not ok:
			fails += 1
		print("%s %s: height %.2f (want %.2f), skeleton %s, clip motion %.2f" % ["OK  " if ok else "FAIL", slot, aabb.size.y, target, "yes" if sk else "no", moved])
		n.queue_free()
	print("forge models: %d failed" % fails)
	quit(1 if fails else 0)
