extends "res://experiments/phase/bedroom.gd"

const LENS := Vector3(1.17,1.372,.93)
const SCREEN := Vector3(-.84,1.599,-1.75)
const RADIUS := 2.057
const STAR_PATH := [Vector2(-.39,.12),Vector2(-.26,.15),Vector2(-.16,.064),Vector2(-.015,.042),Vector2(.034,-.13),Vector2(.29,-.146),Vector2(.37,.078)]
var projector := Node3D.new()
var target := Node3D.new()
var optics := Node3D.new()
var emitters: Array[MeshInstance3D]=[]
var illuminated := false
var lit_source := false
var lit_screen := false
var error := 0.
var blend := 0.
var time := 0.
var motes: Array[MeshInstance3D] = []
var beam := MeshInstance3D.new()
var spot := MeshInstance3D.new()
var zones: Array[Dictionary]=[]
var board := Node3D.new()
const PROJECTOR_MODEL=preload("res://models/props/projector.glb")
const PLAQUE_MODEL=preload("res://models/props/plaque.glb")

func _ready() -> void:
	for group in [today,past,shared,optics]:add_child(group)
	var floorboards := Art.cylinder(shared,Vector3(0,.022,0),3.058,.057,"#ac7955")
	floorboards.name="InlaidFloor"
	wainscot(today,"#70899a","#435d7b")
	wainscot(past,"#2a4661","#592e2a")
	bedroom()
	observatory()
	for pair in [[shared,0],[past,1],[today,-1]]:
		prepare(pair[0],pair[1])
		if pair[1]!=0:
			for prop in pair[0].find_children("*","MeshInstance3D",true,false):
				zones.append({"node":prop,"side":pair[1],"bounds":prop.get_aabb()})
	var glass:=projector.get_node("LampGlass") as MeshInstance3D
	glass.get_active_material(0).set_shader_parameter("tint",Color(2.08,1.37,.71))
	make_light()

# Identical circular wall profiles meet exactly even when their furnishings turn.
func wainscot(group: Node3D,paint: String,trim: String) -> void:
	var step := TAU/64.
	for i in range(-12,13):
		var panel := Node3D.new()
		group.add_child(panel)
		panel.rotation.y=i*step
		var span:=2.*tan(step*.5)
		Art.box(panel,Vector3(0,1.222,-RADIUS),Vector3(span*RADIUS+.003,2.343,.104),paint)
		Art.box(panel,Vector3(0,.338,-1.99),Vector3(span*1.99-.007,.52,.048),trim)
		for h in [.144,.596,2.39]:
			Art.box(panel,Vector3(0,h,-2.013),Vector3(span*2.013+.004,.079,.155),WOOD)
			Art.box(panel,Vector3(0,h+.011,-1.928),Vector3(span*1.928+.003,.016,.019),GOLD)
		if i%4==0:
			Art.box(panel,Vector3(0,1.467,-1.992),Vector3(.024,1.69,.038),trim)
			Art.box(panel,Vector3(0,1.467,-2.119),Vector3(.041,1.68,.041),GOLD)
		if abs(i)==12:
			Art.box(panel,Vector3(sign(i)*.085,1.24,-2.),Vector3(.065,2.37,.147),WOOD)
			Art.box(panel,Vector3(sign(i)*.085,1.24,-1.919),Vector3(.024,2.31,.02),GOLD)

func on_wall(group: Node3D, angle: float) -> Node3D:
	var panel:=Node3D.new()
	group.add_child(panel)
	panel.rotation.y=angle
	return panel

func carpet(group:Node3D,center:Vector3,yaw:float) -> void:
	var rug := Art.box(group,center,Vector3(2.36,.024,.86),"#ffffff")
	rug.mesh.material.albedo_texture=preload("res://textures/runner.png")
	rug.rotation.y=yaw

func bedroom() -> void:
	model(today,preload("res://models/rooms/bed.glb"),Vector3(-.705,.052,.23),.823,-.102)
	model(today,preload("res://models/rooms/bedside.glb"),Vector3(.616,.051,-.93),.686)
	model(today,preload("res://models/workshop/lantern.glb"),Vector3(.624,.816,-.962),.38)
	model(today,preload("res://models/rooms/fern.glb"),Vector3(-1.835,.052,.15),.754,.39)
	model(today,preload("res://models/rooms/stool.glb"),Vector3(1.552,.051,.00),.57,-.26)
	model(today,preload("res://models/rooms/paint.glb"),Vector3(1.26,.053,1.21),.61,-.46)
	model(on_wall(today,-.432),preload("res://models/rooms/arch.glb"),Vector3(0,.792,-1.76),.879)
	carpet(today,Vector3(-.13,.068,1.78),-.12)
	var portrait:=on_wall(today,.953)
	var frame:=Art.box(portrait,Vector3(0,1.545,-1.901),Vector3(.61,.696,.048),GOLD)
	frame.rotation.z=.06
	var print_art := MeshInstance3D.new()
	var sheet:=QuadMesh.new()
	sheet.size=Vector2(.55,.624)
	print_art.mesh=sheet
	var ink:=StandardMaterial3D.new()
	ink.albedo_texture=preload("res://textures/sketches.png")
	ink.uv1_scale=Vector3(.5,.5,1.)
	sheet.material=ink
	frame.add_child(print_art)
	print_art.position.z=.03
	today.add_child(target)
	target.position=SCREEN
	target.rotation.y=atan2(-SCREEN.x,-SCREEN.z)
	target.add_child(board)
	model(board,PLAQUE_MODEL,Vector3(0,-.4425,.024),1.)
	for p in STAR_PATH:
		Art.box(board,Vector3(p.x,p.y,.076),Vector3(.033,.033,.014),"#997e57").rotation.z=PI/4

func observatory() -> void:
	model(past,preload("res://models/rooms/telescope.glb"),Vector3(1.50,.051,-.381),.625,.142)
	model(past,preload("res://models/rooms/charts.glb"),Vector3(.193,.051,-1.299),.802,-.13)
	model(past,preload("res://models/workshop/teal_book.glb"),Vector3(.435,.966,-1.259),.38,-.126)
	model(past,preload("res://models/workshop/cloche.glb"),Vector3(-.175,.954,-1.336),.406,-.11)
	model(past,preload("res://models/rooms/fern.glb"),Vector3(-1.667,.051,.056),.744)
	model(past,preload("res://models/rooms/stool.glb"),Vector3(-.74,.081,1.435),.625,-.216)
	model(on_wall(past,.714),preload("res://models/rooms/arch.glb"),Vector3(0,.663,-1.82),.902)
	model(on_wall(past,-.113),preload("res://models/case/moon.glb"),Vector3(0,1.559,-1.81),.932)
	carpet(past,Vector3(-.50,.066,1.318),-.126)
	model(past,preload("res://models/rooms/bedside.glb"),Vector3(-1.025,.051,-.842),.676,.75)
	model(past,preload("res://models/workshop/oxblood_book.glb"),Vector3(-1.036,.831,-.788),.371,.74)
	model(past,preload("res://models/workshop/scope.glb"),Vector3(-1.034,.857,-.801),.317,.56)
	for j in 32:
		var a := -1.043+(j%15)*.132
		var wall:=on_wall(past,a)
		var edge:=.034 if j%3 else .058
		Art.box(wall,Vector3(0,2.207-(j*7%11)*.127,-1.969),Vector3(edge,edge,.018),GOLD).rotation.z=.785
	# A brass magic lantern sits on a lacquered pedestal.
	past.add_child(projector)
	projector.position=LENS
	projector.rotation.y=atan2(SCREEN.x-LENS.x,SCREEN.z-LENS.z)
	model(projector,PROJECTOR_MODEL,Vector3(0,-.624,-.26),1.)
	var glass:=Art.cylinder(projector,Vector3(0,.015,-.025),.14,.025,"#fff2a6")
	glass.name="LampGlass"
	glass.rotation.x=PI/2
	

func emissive(item: MeshInstance3D, color: Color) -> void:
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=color
	mat.emission_enabled=true
	mat.emission=color
	item.material_override=mat
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func make_light() -> void:
	beam.mesh=CylinderMesh.new()
	beam.mesh.top_radius=.059
	beam.mesh.bottom_radius=.299
	beam.mesh.height=1.
	var haze:=ShaderMaterial.new()
	haze.shader=preload("res://experiments/borrowed_sky/light.gdshader")
	beam.material_override=haze
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	optics.add_child(beam)
	var orb:=SphereMesh.new()
	orb.radius=.055
	orb.height=.11
	spot.mesh=orb
	optics.add_child(spot)
	emissive(spot,Color(1.6,1.19,.411))
	for i in 19:
		var fleck:=MeshInstance3D.new()
		fleck.mesh=orb
		optics.add_child(fleck)
		emissive(fleck,Color(1.45,.98,.31))
		motes.append(fleck)
	target.add_child(star)
	star.position.z=.091
	for i in 7:
		var p:Vector2=STAR_PATH[i]
		var q:Vector2=STAR_PATH[3 if i==6 else i+1]
		var ray:=Art.box(star,Vector3((p.x+q.x)/2.,(p.y+q.y)/2.,0),Vector3(p.distance_to(q),.011,.011),GOLD)
		ray.rotation.z=(q-p).angle()
		emissive(ray,Color(.96,.577,.161))
		for j in 2:
			var mark:=Art.box(star,Vector3(p.x,p.y,.01),Vector3(.022,.099 if j==0 else .084,.015),GOLD)
			mark.rotation.z=j*PI/2
			emissive(mark,Color(1.9,1.65,.722))
			emitters.append(mark)

func distance_to_plane(p:Vector3) -> float:
	return plane.dot(Vector3(p.x,p.z,1.))

func show_at(fraction:float, bedroom_yaw:float, study_yaw:float, base_yaw:float) -> void:
	today.rotation.y=bedroom_yaw
	past.rotation.y=study_yaw
	shared.rotation.y=base_yaw
	# Slides a chord across the whole disc. Opposite quarters swap both halves.
	var f:=fraction*TAU
	var axis:=Vector2(.984,-.18)*(1. if fraction<=.5 else -1.)
	var cut:=Vector3(axis.x,axis.y,-3.19*cos(f))
	if plane!=cut:
		plane=cut
		for mat in materials:mat.set_shader_parameter("terminator",plane)
	var start:=LENS.rotated(Vector3.UP,study_yaw)
	var finish:=SCREEN.rotated(Vector3.UP,study_yaw)
	var goal:=SCREEN.rotated(Vector3.UP,bedroom_yaw)
	var direction:=(finish-start).normalized()
	start+=direction*.212
	finish-=direction*.126
	lit_source=distance_to_plane(start)>.097
	lit_screen=distance_to_plane(goal)<-.48
	error=absf(wrapf(study_yaw-bedroom_yaw,-PI,PI))
	illuminated=lit_source and lit_screen and error<.077 and distance_to_plane(finish)<-.023
	optics.visible=lit_source
	if lit_source:
		var end:=finish
		if not illuminated:
			var hit:=distance_to_plane(start)/maxf(.001,distance_to_plane(start)-distance_to_plane(finish))
			end=start.lerp(finish,minf(hit,1.))
		var n:=(start-end).normalized()
		var lateral:=n.cross(Vector3.UP).normalized()
		beam.position=(start+end)*.5
		beam.basis=Basis(lateral,n*end.distance_to(start),lateral.cross(n))
		spot.position=end
		spot.visible=not illuminated
	star.visible=illuminated
	if not illuminated:blend=0.

func _process(delta:float) -> void:
	time+=delta
	if optics.visible:
		var towards:=spot.position-beam.position
		for i in motes.size():
			var t:=fposmod(time*.28+i*.619,1.)
			var a:=i*2.4+time*.76
			var drift:=(beam.basis.x*cos(a)+beam.basis.z*sin(a))*(.022+t*.156)
			motes[i].position=beam.position+towards*(2.*t-1.)+drift
			motes[i].scale=Vector3.ONE*(.01+.178*sin(PI*t))
	if illuminated:
		blend=minf(1.,blend+delta*2.1)
		for i in emitters.size():
			emitters[i].scale=Vector3.ONE*maxf(.005,smoothstep(0.,.265,blend-i*.046))

# Test the same world cut as the shader and latch the picked room until release.
func side_at(camera:Camera3D,screen:Vector2) -> int:
	var origin:=camera.project_ray_origin(screen)
	var ray:=camera.project_ray_normal(screen)
	var floor_point:=origin+ray*((1.051-origin.y)/ray.y)
	var radius:=Vector2(floor_point.x,floor_point.z).length()
	var nearest:=INF
	var side:=0
	if radius>=3.04 and radius<3.26 and floor_point.z>0.:
		return -1 if radius<3.14 else 1
	if radius<=3.05:
		nearest=origin.distance_squared_to(floor_point)
		side=1 if distance_to_plane(floor_point)>0 else -1
	for zone in zones:
		var obj:MeshInstance3D=zone.node
		var local_ray:=obj.global_basis.inverse()*ray
		var local_start:=obj.to_local(origin)
		var point=zone.bounds.intersects_ray(local_start,local_ray)
		if point==null: continue
		var world:=obj.to_global(point)
		var dist:=origin.distance_squared_to(world)
		if dist<nearest and distance_to_plane(world)*zone.side>=0:
			side=zone.side
			nearest=dist
	return side
