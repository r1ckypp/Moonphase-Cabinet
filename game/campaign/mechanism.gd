extends "res://experiments/borrowed_sky/stage.gd"

const BRASS:="#e5ad58"
const NIGHT:="#1a3c51"
const ARCH=preload("res://models/rooms/arch.glb")
const LEAVES=preload("res://models/rooms/fern.glb")
const VINE=preload("res://models/workshop/vine.glb")
const CHEST=preload("res://models/rooms/charts.glb")
const SEAT=preload("res://models/rooms/stool.glb")
const BOOK=preload("res://models/workshop/oxblood_book.glb")
var feedback:=""
var activated:=false
var opened:=0.
var aligned:=false

func _ready() -> void:
	# The original projection scene preallocates its own optical parts.
	var inherited_parts := [star,projector,target,board,beam,spot]
	for group in [today,past,shared,optics]:add_child(group)
	Art.cylinder(shared,Vector3(0,.022,0),3.058,.057,"#ab7753").name="InlaidFloor"
	build()
	for pair in [[shared,0],[past,1],[today,-1]]:
		prepare(pair[0],pair[1])
		if pair[1]!=0:
			for prop in pair[0].find_children("*","MeshInstance3D",true,false):
				zones.append({"node":prop,"side":pair[1],"bounds":prop.get_aabb()})
				if prop.has_meta("bright"):glow(prop,prop.get_meta("bright"))
	after_build()
	for part in inherited_parts:
		if not part.get_parent():part.free()

func build() -> void:
	pass

func after_build() -> void:
	pass

func activate() -> void:
	activated=true

func set_volume(_level:float) -> void:
	pass

func marker(parent:Node3D, pos:Vector3) -> Node3D:
	var pivot:=Node3D.new()
	parent.add_child(pivot)
	pivot.position=pos
	return pivot

func ball(parent:Node3D,pos:Vector3,size:Vector3,tint:String) -> MeshInstance3D:
	var obj:=MeshInstance3D.new()
	var sphere:=SphereMesh.new()
	sphere.radial_segments=20
	sphere.rings=10
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(tint)
	sphere.material=mat
	obj.mesh=sphere
	parent.add_child(obj)
	obj.position=pos
	obj.scale=size
	return obj

func wire(parent:Node3D,a:Vector3,b:Vector3,r:float,tint:String) -> MeshInstance3D:
	var piece:=Art.cylinder(parent,(a+b)*.5,r,a.distance_to(b),tint)
	piece.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
	return piece

func glow(mesh:MeshInstance3D,light:Color) -> void:
	var mat:=mesh.get_active_material(0) as ShaderMaterial
	if mat: mat.set_shader_parameter("tint",light)

func chart(group:Node3D,a:float,id:int,y:=1.53) -> void:
	var wall:=on_wall(group,a)
	Art.box(wall,Vector3(0,y,-1.916),Vector3(.743,.822,.046),WOOD)
	Art.box(wall,Vector3(0,y,-1.881),Vector3(.708,.787,.026),GOLD)
	var print_art:=MeshInstance3D.new()
	var page:=QuadMesh.new()
	page.size=Vector2(.66,.732)
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=preload("res://textures/sketches.png")
	mat.uv1_scale=Vector3(.5,.5,1.)
	mat.uv1_offset=Vector3(id%2,floori(id*.5),0)*.5
	page.material=mat
	print_art.mesh=page
	wall.add_child(print_art)
	print_art.position=Vector3(0,y,-1.86)

func show_at(fraction:float, blue:float, amber:float, base:float) -> void:
	today.rotation.y=blue
	past.rotation.y=amber
	shared.rotation.y=base
	var side:=1. if fraction<=.5 else -1.
	var cut:=Vector3(.984*side,-.18*side,-3.19*cos(TAU*fraction))
	if plane!=cut:
		plane=cut
		for mat in materials:mat.set_shader_parameter("terminator",plane)
	error=absf(wrapf(blue-amber,-PI,PI))
	aligned=error<.085
	evaluate(fraction)

func evaluate(_fraction:float) -> void:
	pass

func signed(node:Node3D) -> float:
	return distance_to_plane(node.global_position)

func facing(group:Node3D) -> bool:
	return absf(wrapf(group.rotation.y,-PI,PI))<1.22

func _process(delta:float) -> void:
	time+=delta
	if activated:opened+=delta
	animate(delta)

func animate(_delta:float) -> void:
	pass
