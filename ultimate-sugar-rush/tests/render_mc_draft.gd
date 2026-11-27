extends SceneTree

func _initialize() -> void: call_deferred("run")

func run() -> void:
	var stage:=Node3D.new(); root.add_child(stage)
	var model=(load("res://assets/3d/characters/mc_draft.glb") as PackedScene).instantiate(); model.name="MCDraftStyled"; stage.add_child(model)
	ImportedCharacterStyle.apply(model)
	MCDraftMaterials.apply(model)
	var ground:=MeshInstance3D.new(); var ground_mesh:=CylinderMesh.new(); ground_mesh.top_radius=1.05; ground_mesh.bottom_radius=1.05; ground_mesh.height=0.08; ground.mesh=ground_mesh; ground.position.y=-0.04
	var ground_material:=StandardMaterial3D.new(); ground_material.albedo_color=Color("f6d8df"); ground_material.roughness=0.62; ground.material_override=ground_material; stage.add_child(ground)
	var world:=WorldEnvironment.new(); var environment:=Environment.new(); environment.background_mode=Environment.BG_COLOR; environment.background_color=Color("f7e8df"); environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR; environment.ambient_light_color=Color("ffe9dc"); environment.ambient_light_energy=0.28; environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC; environment.tonemap_exposure=0.72; world.environment=environment; stage.add_child(world)
	var key:=DirectionalLight3D.new(); key.rotation_degrees=Vector3(-45,-28,0); key.light_color=Color("fff0d8"); key.light_energy=0.72; key.shadow_enabled=true; stage.add_child(key)
	var fill:=DirectionalLight3D.new(); fill.rotation_degrees=Vector3(-20,145,0); fill.light_color=Color("dfd7ff"); fill.light_energy=0.18; stage.add_child(fill)
	var camera:=Camera3D.new(); camera.position=Vector3(0,0.85,3.35); camera.look_at_from_position(camera.position,Vector3(0,0.82,0)); camera.fov=27; camera.current=true; stage.add_child(camera)
	await create_timer(0.4).timeout; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../tmp/mc_draft_styled.png")
	model.rotation_degrees.y=35
	await create_timer(0.25).timeout; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../tmp/mc_draft_styled_angle.png")
	model.rotation_degrees.y=0
	_pose_for_weight_check(model)
	await create_timer(0.25).timeout; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../tmp/mc_draft_weight_test.png")
	quit(0)

func _pose_for_weight_check(model: Node) -> void:
	var skeletons:=model.find_children("*","Skeleton3D",true,false)
	if skeletons.is_empty(): return
	var skeleton:=skeletons[0] as Skeleton3D
	_rotate_bone(skeleton,"DEF-upper_arm.L",Vector3(0,0,deg_to_rad(-12)))
	_rotate_bone(skeleton,"DEF-forearm.L",Vector3(deg_to_rad(-8),0,0))
	_rotate_bone(skeleton,"DEF-upper_arm.R",Vector3(0,0,deg_to_rad(12)))
	_rotate_bone(skeleton,"DEF-forearm.R",Vector3(deg_to_rad(-8),0,0))

func _rotate_bone(skeleton: Skeleton3D, bone_name: StringName, rotation: Vector3) -> void:
	var bone_index:=skeleton.find_bone(bone_name)
	if bone_index<0: return
	skeleton.set_bone_pose_rotation(bone_index,Quaternion.from_euler(rotation))

