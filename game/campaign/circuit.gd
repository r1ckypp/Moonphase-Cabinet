extends "res://campaign/mechanism.gd"

const LEAD:=[Vector3(1.809,.125,1.094),Vector3(1.679,.112,1.572),Vector3(.684,.112,1.862),Vector3(.188,.112,1.406),Vector3(.283,.112,.934),Vector3(.86,.112,.527),Vector3(1.303,.11,-.22)]
const EASEL_MODEL=preload("res://models/props/easel.glb")
const LAMP_MODEL=preload("res://models/props/lamp.glb")
const BATTERY_MODEL=preload("res://models/props/battery.glb")
var cable:Array[MeshInstance3D]=[]
var bulb:MeshInstance3D
var lamp_light:=OmniLight3D.new()
var socket:Node3D
var battery:Node3D
var spark:MeshInstance3D
var wings:Array[Node3D]=[]
var plate:MeshInstance3D
var connected:=true
var retained:=false
var paper:Node3D

func build() -> void:
	wainscot(today,"#705979","#392d4f")
	wainscot(past,"#406574","#393036")
	chart(today,.82,0,1.614)
	model(on_wall(today,-.57),ARCH,Vector3(0,.771,-1.79),.836)
	model(today,preload("res://models/rooms/paint.glb"),Vector3(-1.661,.052,.304),.583,.496)
	model(today,SEAT,Vector3(-.687,.067,1.374),.663,-.35)
	model(today,LEAVES,Vector3(.861,.051,-.65),1.01)
	model(past,CHEST,Vector3(.514,.052,-1.24),.72,-.385)
	model(past,VINE,Vector3(.742,.877,-1.36),.573)
	model(past,preload("res://models/workshop/cabinet.glb"),Vector3(-1.,.055,-.823),.424,.591)
	model(past,BOOK,Vector3(.36,.881,-1.122),.379,-.148)
	chart(past,-.546,2,1.675)
	# Easel with a light-sensitive panel.
	paper=marker(today,Vector3(-.83,1.263,-.427))
	paper.rotation.y=.156
	star=paper
	model(paper,EASEL_MODEL,Vector3(0,-1.194,-.075),1.).rotation.y=PI
	plate=Art.box(paper,Vector3(0,0,.075),Vector3(1.201,1.062,.016),"#e1c397")
	for side in [-1,1]:
		var wing:=marker(paper,Vector3(0,0,.124))
		wings.append(wing)
		for j in 2:
			var lobe:=ball(wing,Vector3(side*(.224-.058*j),.127-.302*j,0),Vector3(.508-.149*j,.266,.056),"#4896ba")
			lobe.rotation.z=side*(.781-1.78*j)
			lobe.set_meta("bright",Color(.21,1.37,1.67))
			var dot:=ball(wing,lobe.position+Vector3(.031*side,0,.041),Vector3(.111,.113,.025),GOLD)
			dot.set_meta("bright",Color(1.79,1.27,.45))
		wire(wing,Vector3(0,.12,0),Vector3(.093*side,.241,0),.012,BRASS)
		ball(wing,Vector3(0,0,.046),Vector3(.08,.32,.038),GOLD)
	# The cable path rendered on the floor also supplies every continuity sample.
	for i in LEAD.size()-1:
		cable.append(wire(past,LEAD[i],LEAD[i+1],.036,"#f8b951"))
		cable.append(ball(past,LEAD[i],Vector3.ONE*.078,GOLD))
	battery=marker(past,LEAD[0])
	model(battery,BATTERY_MODEL,Vector3(0,-.045,0),1.)
	socket=marker(past,LEAD[-1])
	model(socket,LAMP_MODEL,Vector3(0,.045,0),1.)
	bulb=ball(socket,Vector3(0,1.31,0),Vector3.ONE*.18,"#ffdd73")
	past.add_child(lamp_light)
	lamp_light.position=LEAD[-1]+Vector3(0,1.482,.2)
	lamp_light.light_color=Color("#ffcb72")
	lamp_light.omni_range=5.
	lamp_light.light_energy=3.4

func after_build() -> void:
	spark=ball(optics,Vector3.ZERO,Vector3.ONE*.135,GOLD)
	emissive(spark,Color(2.4,1.23,.47))

func evaluate(_fraction:float) -> void:
	retained=signed(battery)>.241 and signed(socket)>.326
	var low:=INF
	var previous:=signed(battery)
	var last:Vector3=past.to_global(LEAD[0])
	for p in LEAD:
		var here:=past.to_global(p)
		var d:=distance_to_plane(here)
		if previous>=0 and d<0:
			spark.global_position=last.lerp(here,previous/(previous-d))
		low=minf(low,d)
		previous=d
		last=here
	connected=low>=0.
	lit_screen=signed(paper)<-.464 and facing(today)
	illuminated=retained and low<-.038 and lit_screen and facing(past)
	lamp_light.visible=connected
	glow(bulb,Color(2.24,1.8,.84) if connected else Color("#466072"))
	for piece in cable:glow(piece,Color(1.93,1.11,.33) if connected else Color("#dc6b39"))
	for wing in wings:wing.visible=not connected
	glow(plate,Color("#e9cca0") if connected else Color("#20264c"))
	spark.visible=retained and not connected
	if connected:feedback="电线完好，强光淹没了画。"
	elif not retained:feedback="要让电源和灯座都留下。"
	elif not facing(past):feedback="转到底座正面看断点。"
	elif low>=-.038:feedback="让缺口再大一点。"
	else:feedback="断电了，让画布露出来。"

func animate(_delta:float) -> void:
	spark.scale=Vector3.ONE*(.08+.043*absf(sin(5.*time)))
	for i in wings.size():
		var sign_x:=1 if i==0 else -1
		wings[i].rotation.y=sign_x*(.34+.32*sin(time*7.)) if activated else 0.
		wings[i].position.y=minf(.69,opened*.55)
		wings[i].position.z=.124+minf(.76,opened*.56)
