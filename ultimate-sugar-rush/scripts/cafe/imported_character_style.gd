class_name ImportedCharacterStyle
extends RefCounted

static func apply(root: Node, outline_scale := 1.0, outlines_enabled := true) -> void:
	for mesh_node: MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		for surface in mesh_node.mesh.get_surface_count():
			var source:=mesh_node.get_active_material(surface)
			if source==null: continue
			var material:=source.duplicate(true)
			var material_name:=str(source.resource_name)
			if material is BaseMaterial3D:
				_configure_surface(material,material_name)
				if outlines_enabled and not material_name.to_lower().contains("eyelash"):
					_configure_outline(material,material_name,outline_scale)
				else:
					material.next_pass=null
					material.stencil_mode=BaseMaterial3D.STENCIL_MODE_DISABLED
			mesh_node.set_surface_override_material(surface,material)

static func _configure_surface(material: BaseMaterial3D, material_name: String) -> void:
	var key:=material_name.to_lower()
	material.diffuse_mode=BaseMaterial3D.DIFFUSE_TOON
	material.specular_mode=BaseMaterial3D.SPECULAR_SCHLICK_GGX
	material.metallic_specular=0.65
	material.roughness=0.48
	if "fabric" in key:
		material.roughness=0.72; material.metallic_specular=0.25
	elif "hair" in key:
		material.roughness=0.34; material.metallic_specular=0.55
	elif "metal" in key:
		material.metallic=0.58; material.roughness=0.22; material.metallic_specular=0.9
	elif "base" in key:
		material.roughness=0.38; material.metallic_specular=0.48
	elif "wood" in key:
		material.roughness=0.5; material.metallic_specular=0.35
	material.clearcoat_enabled=true
	material.clearcoat=0.22 if "fabric" in key else 0.48
	material.clearcoat_roughness=0.24 if "fabric" in key else 0.12

static func _configure_outline(material: BaseMaterial3D, material_name: String, outline_scale: float) -> void:
	var base:=material.albedo_color
	var ink:=Color(base.r*0.42,base.g*0.38,base.b*0.44,1.0)
	if base.get_luminance()<0.16: ink=Color("35232f")
	var thickness:=0.0065
	if material_name.to_lower().contains("hair"): thickness=0.008
	material.next_pass=null
	material.stencil_mode=BaseMaterial3D.STENCIL_MODE_OUTLINE
	material.stencil_color=ink
	material.stencil_outline_thickness=thickness*outline_scale
