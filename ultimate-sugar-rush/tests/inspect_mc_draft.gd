extends SceneTree

func _initialize() -> void: call_deferred("run")

func run() -> void:
	var packed:=load("res://assets/3d/characters/mc_draft.glb") as PackedScene
	if packed==null:
		push_error("Draft character did not import as a PackedScene"); quit(1); return
	var model:=packed.instantiate(); root.add_child(model); await process_frame
	var meshes:=model.find_children("*","MeshInstance3D",true,false)
	var skeletons:=model.find_children("*","Skeleton3D",true,false)
	var players:=model.find_children("*","AnimationPlayer",true,false)
	var bounds:=AABB(); var first:=true
	for mesh_node: MeshInstance3D in meshes:
		var transformed:=mesh_node.global_transform * mesh_node.get_aabb()
		bounds=transformed if first else bounds.merge(transformed); first=false
		print("MESH ",mesh_node.name," surfaces=",mesh_node.mesh.get_surface_count()," aabb=",mesh_node.get_aabb())
		for surface in mesh_node.mesh.get_surface_count():
			var material:=mesh_node.get_active_material(surface)
			var arrays:=mesh_node.mesh.surface_get_arrays(surface)
			var vertices:=arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var surface_bounds:=AABB()
			if not vertices.is_empty():
				surface_bounds=AABB(vertices[0],Vector3.ZERO)
				for vertex in vertices: surface_bounds=surface_bounds.expand(vertex)
			if material is BaseMaterial3D:
				print("  MATERIAL ",surface," ",material.resource_name," albedo=",material.albedo_color," roughness=",material.roughness," metallic=",material.metallic," vertices=",vertices.size()," bounds=",surface_bounds)
			else:
				print("  MATERIAL ",surface," ",material.resource_name if material else "<none>")
	print("SUMMARY meshes=",meshes.size()," skeletons=",skeletons.size()," animation_players=",players.size()," bounds=",bounds)
	for skeleton: Skeleton3D in skeletons:
		print("SKELETON ",skeleton.name," bones=",skeleton.get_bone_count())
		for bone_index in skeleton.get_bone_count():
			var bone_name:=skeleton.get_bone_name(bone_index)
			if bone_name.begins_with("DEF-upper_arm") or bone_name.begins_with("DEF-forearm") or bone_name.begins_with("DEF-thigh") or bone_name.begins_with("DEF-spine"):
				print("  DEFORM_BONE ",bone_index," ",bone_name)
	for player: AnimationPlayer in players: print("ANIMATIONS ",player.get_animation_list())
	quit(0)
