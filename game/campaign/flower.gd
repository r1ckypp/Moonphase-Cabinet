extends "res://campaign/mechanism.gd"

const FLOWER:=Vector3(1.08,1.349,-.26)
const MIRROR:=Vector3(-1.19,1.349,.68)
const MIRROR_MODEL=preload("res://models/props/mirror.glb")
const PLANTER_MODEL=preload("res://models/props/planter.glb")
var petals:Array[Node3D]=[]
var core:MeshInstance3D
var flower:Node3D
var reflected:=false
var in_season:=false
var bloom:=0.
var pollen:Array[MeshInstance3D]=[]

func build() -> void:
	wainscot(today,"#528a79","#395c48")
	wainscot(past,"#935c51","#592e2d")
	model(on_wall(today,-.4),ARCH,Vector3(0,.651,-1.735),.962)
	model(today,VINE,Vector3(1.796,.055,.447),.79)
	model(today,LEAVES,Vector3(.534,.051,-1.327),.746)
	model(today,preload("res://models/rooms/bench.glb"),Vector3(-1.014,.051,-.516),.758,.54)
	model(today,preload("res://models/case/can.glb"),Vector3(1.297,.056,1.03),.62,-.62)
	model(past,CHEST,Vector3(-.955,.051,-.982),.763,.671)
	model(past,BOOK,Vector3(-.956,.947,-.901),.412,.34)
	model(past,LEAVES,Vector3(-1.882,.051,-.186),.68)
	model(past,SEAT,Vector3(.368,.062,1.393),.718,-.19)
	model(past,preload("res://models/rooms/bedside.glb"),Vector3(.81,.06,-1.11),.82)
	chart(past,-.39,3)
	carpet(past,Vector3(-.427,.065,1.48),.05)
	# A brass half-moon calendar records the only bloom observed in the journal.
	var dial:=on_wall(past,.493)
	for i in 2:
		Art.cylinder(dial,Vector3(0,1.648,-1.891+i*.035),.459-i*.047,.052,[GOLD,NIGHT][i]).rotation.x=PI/2
	for i in 24:
		var y:float=(i-11.5)*.028
		var w:=sqrt(.344*.344-y*y)
		Art.box(dial,Vector3(-w*.5,1.648+y,-1.814),Vector3(w,.0285,.014),"#fff2b9")
	var mirror:=marker(past,MIRROR)
	projector=mirror
	model(mirror,MIRROR_MODEL,Vector3(0,-.53,0),1.)
	mirror.rotation.y=1.06
	var pot:=marker(today,Vector3(FLOWER.x,0,FLOWER.z))
	model(pot,PLANTER_MODEL,Vector3.ZERO,1.)
	wire(pot,Vector3(0,.58,0),Vector3(0,FLOWER.y,0),.024,"#558354")
	flower=marker(today,FLOWER)
	flower.rotation.x=1.04
	star=flower
	for i in 16:
		var stem:=marker(flower,Vector3.ZERO)
		stem.rotation.y=TAU*i/8.+(.32 if i>=8 else 0.)
		var hinge:=marker(stem,Vector3(.055,0,0))
		var size:=1. if i<8 else .688
		ball(hinge,Vector3(.24*size,0,0),Vector3(.53,.069,.225)*size,"#f6ced2" if i<8 else "#fff2dc")
		petals.append(hinge)
	core=ball(flower,Vector3(0,.105,0),Vector3(.231,.143,.231),"#ffab57")

func after_build() -> void:
	beam.mesh=CylinderMesh.new()
	beam.mesh.top_radius=.084
	beam.mesh.bottom_radius=.176
	beam.mesh.height=1.
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://experiments/borrowed_sky/light.gdshader")
	beam.material_override=mat
	beam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	optics.add_child(beam)
	spot=ball(optics,Vector3.ZERO,Vector3.ONE*.115,GOLD)
	emissive(spot,Color(2.,1.31,.6))
	for i in 25:
		var seed:=ball(optics,Vector3.ZERO,Vector3.ONE*.033,GOLD)
		emissive(seed,Color(2.,1.14,.36))
		pollen.append(seed)
	animate(0.)

func evaluate(fraction:float) -> void:
	in_season=absf(fraction-.75)<.028
	lit_source=signed(projector)>.23
	lit_screen=signed(flower)<-.251
	reflected=lit_screen and lit_source and aligned
	illuminated=reflected and in_season and facing(today) and facing(past)
	if not lit_source:feedback="金侧的铜镜没能接住月光。"
	elif not lit_screen:feedback="花苞还没完全露出来。"
	elif not aligned:feedback="光点偏离了花心。"
	elif not in_season:feedback="光对准了，花期还没到。"
	else:feedback="转到花房的正面。"
	optics.visible=lit_source
	var from:=past.to_global(MIRROR)-global_position
	var to:=past.to_global(FLOWER)-global_position
	if reflected:to=flower.global_position-global_position
	var n:=(from-to).normalized()
	beam.position=(from+to)*.5
	beam.basis=Basis(n.cross(Vector3.UP),n*from.distance_to(to),Vector3.UP)
	spot.position=to
	glow(core,Color(2.,1.65,.48) if illuminated else Color("#d9a244"))

func animate(delta:float) -> void:
	var goal:=1. if illuminated else .38 if reflected else .08
	bloom=move_toward(bloom,goal,delta*1.73)
	for i in petals.size():
		petals[i].rotation.z=lerpf(1.41,.042 if i<8 else .37,bloom)+.034*sin(time*2.+i)
	for i in pollen.size():
		var t:=fposmod(opened*.45+.619*i,1.)
		pollen[i].visible=activated
		pollen[i].position=spot.position+Vector3(.43*cos(i*2.4+t),t*.924,.394*sin(i*2.4+t))
		pollen[i].scale=Vector3.ONE*(.002+.045*sin(t*PI))
