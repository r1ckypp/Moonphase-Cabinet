extends "res://campaign/mechanism.gd"

var frozen:=false
var held_open:=false
var flowering:=false
var visiting:=false
var bloom:=0.
var planter:Node3D
var hinges:Array[Node3D]=[]
var wings:Array[Node3D]=[]
var butterfly:Node3D
var center:MeshInstance3D
var seeds:Array[MeshInstance3D]=[]
var window:Node3D

func build() -> void:
	wainscot(today,"#376872","#293450")
	wainscot(past,"#517488","#432f40")
	for group in [today,past]:
		model(group,ARCH,Vector3(0,.54,-1.77),1.)
		model(group,LEAVES,Vector3(1.41,.053,-.78),.84)
		model(group,LEAVES,Vector3(-1.68,.052,.12),.66)
		model(group,CHEST,Vector3(-1.03,.053,-.93),.66,.63)
		model(group,BOOK,Vector3(-1.03,.80,-.93),.34,.53)
		model(group,SEAT,Vector3(1.55,.053,.36),.58,-.4)
		model(group,VINE,Vector3(1.55,.41,.36),.39)
		chart(group,-.72,1)
		chart(group,.72,3)
	window=marker(past,Vector3(0,1.6,-1.27))
	# The pot turns with the blue ring and exists on both nights.
	planter=marker(shared,Vector3.ZERO)
	var stand:=marker(planter,Vector3(0,0,1.22))
	for p in [[.095,.39,.087,WOOD],[.154,.33,.038,GOLD],[.346,.146,.353,NIGHT],[.524,.372,.067,GOLD],[.592,.426,.072,WOOD]]:
		Art.cylinder(stand,Vector3(0,p[0],0),p[1],p[2],p[3])
	model(stand,preload("res://models/props/planter.glb"),Vector3(0,.628,0),.94)
	wire(stand,Vector3(0,1.,0),Vector3(0,1.38,0),.023,"#437951")
	star=marker(stand,Vector3(0,1.38,0))
	star.rotation.x=.92
	for i in 16:
		var branch:=marker(star,Vector3.ZERO)
		branch.rotation.y=i*TAU/8.+(.38 if i>7 else 0.)
		var joint:=marker(branch,Vector3(.04,0,0))
		var scale_p:=.67 if i>7 else 1.
		ball(joint,Vector3(.21*scale_p,0,0),Vector3(.485,.062,.192)*scale_p,"#fff6ce" if i>7 else "#f9b0bf")
		hinges.append(joint)
	center=ball(star,Vector3(0,.089,0),Vector3(.202,.121,.202),GOLD)

func after_build() -> void:
	butterfly=marker(optics,Vector3.ZERO)
	for s in [-1,1]:
		var wing:=marker(butterfly,Vector3.ZERO)
		wings.append(wing)
		for j in 2:
			var pos:=Vector3(s*(.166-.046*j),.097-j*.218,0)
			var angle:float=s*(.79-1.76*j)
			ball(wing,pos,Vector3(.41,.209,.045)*(1.-.22*j),NIGHT).rotation.z=angle
			var silk:=ball(wing,pos+Vector3(0,0,.014),Vector3(.349,.164,.041)*(1.-.22*j),GOLD)
			silk.rotation.z=angle
			emissive(silk,Color(.14,1.58,1.95) if j==0 else Color(.22,.61,1.71))
			emissive(ball(wing,pos+Vector3(.04*s,0,.038),Vector3.ONE*.056,GOLD),Color(2.,1.61,.51))
		wire(butterfly,Vector3(0,.09,0),Vector3(.075*s,.18,0),.009,GOLD)
	ball(butterfly,Vector3.ZERO,Vector3(.059,.239,.069),WOOD)
	for i in 19:
		var seed:=ball(optics,Vector3.ZERO,Vector3.ONE*.024,GOLD)
		emissive(seed,Color(.68,1.96,.36))
		seeds.append(seed)

func toggle_time() -> void:
	frozen=not frozen
	held_open=flowering

func evaluate(f:float) -> void:
	planter.rotation.y=today.rotation.y-shared.rotation.y
	flowering=held_open if frozen else absf(f-.75)<.028
	visiting=absf(f-.5)<.028
	butterfly.visible=visiting
	var lined_up:=absf(wrapf(today.rotation.y+past.rotation.y,-PI,PI))<.11
	illuminated=frozen and flowering and visiting and lined_up and facing(past) and facing(today)
	glow(center,Color(.65,1.9,.36) if frozen else Color("#ffbc4f"))
	if frozen and not held_open:feedback="停住的是花苞，再点沙漏解开。"
	elif not frozen:feedback="花开了，点击左下沙漏。" if flowering else "下弦花开，满月蝶来。"
	elif not visiting:feedback="花期已留住，等一轮满月。"
	elif not lined_up:feedback="拖动花盆，让花与窗正对。"
	else:feedback="转动底座，把窗户转回正面。"

func animate(delta:float) -> void:
	bloom=move_toward(bloom,1. if flowering else 0.,delta*2.2)
	for i in hinges.size():
		hinges[i].rotation.z=lerpf(1.36,.14 if i<8 else .45,bloom)
	var pos:=star.global_position-global_position
	var t:=smoothstep(0.,2.2,opened)
	var origin:=window.global_position-global_position+Vector3(.16*sin(time*2.),.12*cos(time*3.),.1)
	butterfly.position=origin.lerp(pos+Vector3(0,.23,.09),t)+Vector3(.47,.66,0)*sin(PI*t)
	for i in 2:
		wings[i].rotation.y=(1.-2.*i)*(.57+.52*sin(time*13.))*(1.-.63*t)
	for i in seeds.size():
		var a:=i*2.4+time*.62
		seeds[i].visible=frozen
		seeds[i].position=pos+Vector3(.49*cos(a),.26*sin(3.*a+i),.42*sin(a))
		seeds[i].scale=Vector3.ONE*(.018+.014*sin(time*3.+i))
