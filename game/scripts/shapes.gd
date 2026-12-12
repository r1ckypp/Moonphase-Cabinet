extends RefCounted

const STARS := [Vector2(-0.45,0.15), Vector2(-0.36,-0.09), Vector2(-0.13,-0.13), Vector2(-0.04,0.09), Vector2(0.14,0.15), Vector2(0.29,0.12), Vector2(0.45,-0.02)]

static func box(parent: Node3D, pos: Vector3, size: Vector3, tint: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	mesh.material = mat
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	parent.add_child(visual)
	visual.position = pos
	return visual

static func cylinder(parent: Node3D, at: Vector3, radius: float, height: float, tint: String) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	mesh.material = mat
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	parent.add_child(visual)
	visual.position = at
	return visual

static func constellation(parent: Node3D, z: float, tint: String) -> void:
	for i in STARS.size():
		var point: Vector2 = STARS[i]
		var star = box(parent, Vector3(point.x,point.y,z), Vector3(0.065,0.065,0.018), tint)
		star.rotation.z = PI/4
		if i > 0:
			var prev: Vector2 = STARS[i-1]
			var mid := (prev + point) / 2
			var line = box(parent,Vector3(mid.x,mid.y,z),Vector3(prev.distance_to(point),0.014,0.01),tint)
			line.rotation.z = (point-prev).angle()

static func crescent(parent: Node3D) -> void:
	var polygon := PackedVector2Array()
	for i in 25:
		var a := deg_to_rad(58 + i * 244.0/24.0)
		polygon.append(Vector2(cos(a),sin(a))*0.33)
	var tip := polygon[0]
	for i in range(1,18):
		var t := i / 18.0
		polygon.append(Vector2(tip.x - 0.32*sin(PI*t), lerpf(-tip.y,tip.y,t)))
	var tris := Geometry2D.triangulate_polygon(polygon)
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for depth in [-0.075,0.075]:
		for index in tris:
			var p := polygon[index]
			mesh.add_vertex(Vector3(p.x,p.y,depth))
	for i in polygon.size():
		var a := polygon[i]
		var b := polygon[(i+1)%polygon.size()]
		for v in [Vector3(a.x,a.y,-0.075),Vector3(b.x,b.y,-0.075),Vector3(b.x,b.y,0.075),Vector3(a.x,a.y,-0.075),Vector3(b.x,b.y,0.075),Vector3(a.x,a.y,0.075)]:
			mesh.add_vertex(v)
	mesh.generate_normals()
	var visual := MeshInstance3D.new()
	visual.mesh = mesh.commit()
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = Color("#ffe29a")
	mat.emission_enabled = true
	mat.emission = Color("#ffc864")
	visual.material_override = mat
	parent.add_child(visual)

