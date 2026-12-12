extends Node3D

const Art = preload("res://scripts/shapes.gd")
const MEMORY = preload("res://experiments/phase/memory.gdshader")
const WOOD := "#733f32"
const GOLD := "#edb762"
const CLIP := Vector3(.81,1.43,-1.322)
const BACK := -.79
const FRONT := .005
const AXIS := Vector2(.70710678,-.70710678)
var past := Node3D.new()
var today := Node3D.new()
var shared := Node3D.new()
var star := Node3D.new()
var materials: Array[ShaderMaterial] = []
var plane := Vector3.ZERO

func _ready() -> void:
	add_child(past)
	add_child(today)
	add_child(shared)
	build_shell()
	dress()
	cabinet()
	letter()
	for pair in [[shared,0],[past,1],[today,-1]]:
		prepare(pair[0],pair[1])

func model(parent: Node3D, asset: PackedScene, pos: Vector3, factor: float, yaw := 0.0) -> Node3D:
	var prop := asset.instantiate() as Node3D
	parent.add_child(prop)
	prop.position = pos
	prop.scale = Vector3.ONE*factor
	prop.rotation.y = yaw
	return prop

func painting(parent: Node3D, pos: Vector3, width: float, quadrant: Vector2) -> void:
	var paper := Art.box(parent,pos,Vector3(width,width,.012),"#ffffff")
	var surface := paper.mesh.material as StandardMaterial3D
	surface.albedo_texture = preload("res://textures/sketches.png")
	surface.uv1_scale = Vector3(.5,.5,1)
	surface.uv1_offset = Vector3(quadrant.x,quadrant.y,0)*.5
	paper.rotation.z = -.12 if quadrant.y == 0 else .12
	Art.box(parent,pos+Vector3(0,width*.5,.014),Vector3(.124,.049,.009),"#e7c496")

func build_shell() -> void:
	var floorboards := Art.cylinder(shared,Vector3(0,.022,0),3.058,.057,"#ac7955")
	floorboards.name = "InlaidFloor"
	Art.box(shared,Vector3(0,1.207,-1.485),Vector3(4.18,2.37,.116),"#7e908c")
	for i in 29:
		Art.box(past,Vector3((i-14)*.14,1.18,-1.418),Vector3(.044,2.23,.012),"#9d9990")
	for x in [-2.04,2.04]:
		Art.box(shared,Vector3(x,1.212,-1.42),Vector3(.097,2.39,.205),WOOD)
		Art.box(shared,Vector3(x,1.212,-1.31),Vector3(.026,2.39,.02),GOLD)
	for h in [.13,.53,2.369]:
		Art.box(shared,Vector3(0,h,-1.397),Vector3(4.18,.111,.12),WOOD)
		Art.box(shared,Vector3(0,h+.034,-1.33),Vector3(4.18,.019,.02),GOLD)
	for i in 12:
		Art.box(shared,Vector3((i-5.5)*.33,.33,-1.406),Vector3(.324,.32,.046),"#895439")
	# The back is the outside of a little observatory.
	for x in [-1.9,-.12,1.9]:
		Art.box(shared,Vector3(x,1.2,-1.57),Vector3(.10,2.35,.093),WOOD)
	for i in 2:
		var plaque := Node3D.new()
		shared.add_child(plaque)
		plaque.position = Vector3(-1+2*i,1.29,-1.566)
		plaque.rotation.y = PI
		Art.box(plaque,Vector3.ZERO,Vector3(1.48,1.56,.058),WOOD)
		Art.box(plaque,Vector3(0,0,.04),Vector3(1.39,1.47,.046),"#223952")
		Art.constellation(plaque,.08,GOLD)
	model(shared,preload("res://models/rooms/arch.glb"),Vector3(-1.14,.785,-1.23),.87)
	var rug := Art.box(shared,Vector3(.36,.066,1.26),Vector3(2.65,.024,.91),"#ffffff")
	rug.mesh.material.albedo_texture = preload("res://textures/runner.png")
	rug.rotation.y = -.13

func dress() -> void:
	model(shared,preload("res://models/rooms/bed.glb"),Vector3(-1.24,.051,.03),.792,-.05)
	model(shared,preload("res://models/rooms/fern.glb"),Vector3(-2.19,.052,-.56),.68)
	model(shared,preload("res://models/rooms/bedside.glb"),Vector3(-.035,.051,-.716),.55)
	model(past,preload("res://models/rooms/stool.glb"),Vector3(1.25,.08,1.27),.58,-.33)
	model(past,preload("res://models/rooms/telescope.glb"),Vector3(1.977,.054,.31),.49,-.7)
	model(past,preload("res://models/rooms/paint.glb"),Vector3(-.36,.08,1.51),.42,.18)
	model(today,preload("res://models/rooms/charts.glb"),Vector3(1.19,.052,-.79),.654,-.09)
	model(today,preload("res://models/rooms/fern.glb"),Vector3(1.42,.791,-.77),.57)
	model(today,preload("res://models/workshop/teal_book.glb"),Vector3(.85,.79,-.716),.34,.145)
	for i in 3:
		var parcel := Node3D.new()
		today.add_child(parcel)
		parcel.position = [Vector3(.89,.082,1.09),Vector3(1.61,.053,.71),Vector3(1.57,.464,.74)][i]
		parcel.rotation.y = [.19,-.21,.16][i]
		Art.box(parcel,Vector3(0,.20,0),Vector3(.62,.399,.53),"#c78a55")
		Art.box(parcel,Vector3(0,.209,0),Vector3(.093,.391,.543),"#e4b37d")
		Art.box(parcel,Vector3(.175,.198,.274),Vector3(.159,.114,.009),"#fff1c7")
	painting(past,Vector3(-.19,1.86,-1.38),.38,Vector2.ZERO)
	painting(past,Vector3(1.81,1.58,-1.38),.29,Vector2(1,0))
	# Pale paint where the wardrobe stood, with a torn corner still on the nail.
	Art.box(today,Vector3(.87,1.34,-1.416),Vector3(1.417,1.56,.011),"#8fa09c")
	Art.box(today,Vector3(.81,1.78,-1.39),Vector3(.177,.105,.014),"#e5d5b3").rotation.z = -.14
	Art.box(shared,Vector3(.81,1.79,-1.345),Vector3(.049,.049,.087),GOLD)

func cabinet() -> void:
	var unit := Node3D.new()
	past.add_child(unit)
	unit.position.x = CLIP.x
	var depth := FRONT-BACK
	var mid := BACK + depth*.5
	Art.box(unit,Vector3(0,1.12,mid),Vector3(1.38,2.02,depth),WOOD)
	for h in [.18,2.071,2.17]:
		Art.box(unit,Vector3(0,h,mid),Vector3(1.51,.105,depth+.085),"#55312c")
		Art.box(unit,Vector3(0,h,FRONT+.046),Vector3(1.5,.018,.018),GOLD)
	for side in [-1,1]:
		var x: float = side*.34
		for z in [BACK+.09,FRONT-.09]:
			Art.box(unit,Vector3(side*.58,.12,z),Vector3(.133,.139,.15),WOOD)
		Art.box(unit,Vector3(x,1.13,FRONT+.026),Vector3(.65,1.766,.053),"#9f5740")
		Art.box(unit,Vector3(x,1.13,FRONT+.055),Vector3(.544,1.643,.014),GOLD)
		Art.box(unit,Vector3(x,1.13,FRONT+.069),Vector3(.518,1.619,.023),"#4f5960")
		for h in [.662,1.57]:
			Art.box(unit,Vector3(x,h,FRONT+.082),Vector3(.421,.615,.018),"#344655")
			Art.box(unit,Vector3(x,h,FRONT+.098),Vector3(.096,.096,.014),GOLD).rotation.z=PI/4
		Art.box(unit,Vector3(side*.113,1.12,FRONT+.114),Vector3(.05,.185,.08),GOLD)
		Art.box(unit,Vector3(side*.696,1.13,mid),Vector3(.025,1.64,.62),"#94553b")

func letter() -> void:
	var paper := Node3D.new()
	past.add_child(paper)
	paper.position = CLIP+Vector3(0,0,-.054)
	paper.rotation.z = -.06
	Art.box(paper,Vector3.ZERO,Vector3(.648,.782,.016),"#ffe8b8")
	for h in [-.331,.253]:
		Art.box(paper,Vector3(0,h,.011),Vector3(.53,.015,.006),"#b67246")
	for i in 3:
		Art.box(paper,Vector3(-.04,-.176-.049*i,.013),Vector3(.399-i*.065,.015,.007),"#865337")
	past.add_child(star)
	star.position = CLIP
	for i in 4:
		var ray := Art.box(star,Vector3.ZERO,Vector3(.068,.42 if i%2==0 else .31,.05),GOLD)
		ray.rotation.z = i*PI/4
	Art.box(star,Vector3(0,0,.033),Vector3(.135,.135,.038),"#fff9ca").rotation.z=PI/4

func prepare(node: Node, era: int) -> void:
	if node is MeshInstance3D:
		for i in node.mesh.get_surface_count():
			var original := node.get_active_material(i) as StandardMaterial3D
			var mat := ShaderMaterial.new()
			mat.shader = MEMORY
			mat.set_shader_parameter("floorboards",node.name=="InlaidFloor")
			mat.set_shader_parameter("era",float(era))
			if original:
				mat.set_shader_parameter("tint",original.albedo_color)
				if original.albedo_texture:
					mat.set_shader_parameter("fabric",original.albedo_texture)
				var s := original.uv1_scale
				var o := original.uv1_offset
				mat.set_shader_parameter("mapping",Vector4(s.x,s.y,o.x,o.y))
			node.set_surface_override_material(i,mat)
			materials.append(mat)
	for child in node.get_children():
		prepare(child,era)

func expose(angle: float) -> void:
	# A single signed plane drives both rendering and interaction. At the quarters
	# the same cut through the house exchanges its lit and unlit sides.
	var axis := AXIS * sin(angle)
	plane = Vector3(axis.x,axis.y,-1.04*sin(angle)-3.25*cos(angle))
	for mat in materials:
		mat.set_shader_parameter("terminator",plane)

func distance_at(point: Vector3) -> float:
	var pos := to_global(point)
	return plane.dot(Vector3(pos.x,pos.z,1))

func revealed(camera: Camera3D) -> bool:
	var ray := to_local(camera.global_position)-CLIP
	if ray.z < absf(ray.x)*.42 or ray.z <= 0: return false
	# A grazing view round the side alone must not bypass the time puzzle.
	if distance_at(CLIP)<.05 or distance_at(Vector3(CLIP.x,CLIP.y,BACK))>-.02:
		return false
	for z in [BACK, FRONT+.1]:
		var point: Vector3 = CLIP + ray*((z-CLIP.z)/ray.z)
		if absf(point.x-CLIP.x)<.76 and distance_at(point)>-.016:
			return false
	return true
