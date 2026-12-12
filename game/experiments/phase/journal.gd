extends Control

const SKETCH = preload("res://textures/sketches.png")
const GOLD := Color("f6cf88")
const CREAM := Color("ffefcf")
const INK := Color("55332c")
const RUSSET := Color("985336")
const NIGHT := Color("101c29ed")
const PHASES := ["新月","蛾眉月","上弦月","盈凸月","满月","亏凸月","下弦月","残月","新月"]
const HINTS := [
	"搬家那天，妹妹在旧衣柜后找到了什么？",
	"新月看今天，满月看从前。看看窗右边的墙。",
	"让暖光照到旧墙，衣柜留在今天的冷光里。",
	"点上弦月，再向左拖房间，直到能看见整颗星。"
]
const book := Rect2(1324,775,228,82)
const help_button := Rect2(44,132,200,52)
const track := Rect2(456,772,688,100)
const spread := Rect2(252,127,1096,646)
const close_button := Rect2(1250,166,60,55)
const slot := Vector2(540,309)
var game
var font := ThemeDB.fallback_font

func hovering(p: Vector2) -> bool:
	return book.has_point(p) or (game.page==0 and not game.can_take and help_button.has_point(p)) or track.has_point(p) or p.distance_to(game.project(game.instrument.crown)) < 60 or p.distance_to(game.project(game.instrument.hand))<27 or (game.can_take and p.distance_to(game.project(game.room.star))<52)

func slider_phase(x: float) -> float:
	return clampf((x-496)/608,0,1)

func next_hint() -> void:
	game.hint = (game.hint+1)%HINTS.size()
	queue_redraw()

func text(p: Vector2, s: String, size_px: int, color: Color, center := false, shadow := true) -> void:
	if center: p.x -= font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x*.5
	if shadow:
		draw_string_outline(font,p+Vector2.DOWN,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,5,Color("090c16bb"))
	draw_string(font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,color)

func panel(rect: Rect2, color: Color, border: Color, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_border_width_all(1)
	style.border_color = border
	draw_style_box(style,rect)

func sparkle(p: Vector2, r: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 16:
		points.append(p+Vector2.from_angle(i*PI/8)*r*(.27 if i%2 else (.7 if i%4 else 1.)))
	draw_colored_polygon(points,color)

func disk(p: Vector2, fraction: float, r: float) -> void:
	draw_circle(p,r,Color("2b3c52"),true,-1,true)
	if fraction>0 and fraction<1:
		var points := PackedVector2Array()
		var side := 1 if fraction<=.5 else -1
		for j in 2:
			for i in 33:
				var a := (i/32.-.5)*PI
				points.append(p+Vector2(cos(a)*side*(1. if j==0 else cos(fraction*TAU)),sin(a)*(1 if j==0 else -1))*r)
		draw_colored_polygon(points,CREAM)
	draw_arc(p,r,0,TAU,64,GOLD,1.3,true)

func _draw() -> void:
	if game == null: return
	if game.open:
		journal()
		return
	sparkle(Vector2(62,60),16,GOLD)
	text(Vector2(91,71),"衣柜后的星星",32,CREAM)
	var caption: String = HINTS[game.hint]
	if game.can_take: caption = "旧墙上的信笺露出来了。点一下那颗星。"
	if game.page==1: caption = "星星发夹  ·  翻开右下角的故事书"
	if game.page==2: caption = "记忆已补全  ·  按 R 重新体验"
	text(Vector2(49,114),caption,21,CREAM)
	if game.page==0 and not game.can_take:
		panel(help_button,NIGHT,Color("a5865a"),24)
		text(Vector2(144,165),["H   查看提示","H   再想一想","H   查看解法","H   收起提示"][game.hint],20,GOLD,true,false)
	if game.can_take:
		var point: Vector2 = game.project(game.room.star)
		var pulse := sin(game.elapsed*3.1)
		draw_arc(point,34+pulse*3,0,TAU,60,GOLD,1.8,true)
		sparkle(point,19+2*pulse,Color("fff6be"))
		sparkle(point+Vector2(27,-24),6-pulse*2,CREAM)
	text(Vector2(48,809),"左键拖动   旋转卧室",20,CREAM)
	text(Vector2(48,844),"滚轮 / 右键拖动   调节月相",20,CREAM)
	panel(track,NIGHT,Color("b0915d"),28)
	var phase: float = game.phase
	var n := roundi(phase*8)
	panel(Rect2(731,727,138,41),NIGHT,Color("a5865a"),20)
	text(Vector2(800,755),PHASES[n],21,CREAM,true,false)
	for i in 9:
		disk(Vector2(496+i*76,810),i/8.,17 if i==n else 12)
	draw_line(Vector2(496,846),Vector2(1104,846),Color("a4784b"),1.5,true)
	var handle := Vector2(496+phase*608,846)
	sparkle(handle,10,GOLD)
	text(Vector2(411,829),"今夜",20,CREAM,true)
	text(Vector2(1189,829),"今夜",20,CREAM,true)
	panel(book,Color("422c2af5"),GOLD,14)
	for i in [-1,1]:
		var x: float = 1372+i*12
		draw_rect(Rect2(x-11,798,22,32),CREAM)
		draw_line(Vector2(x-6,807),Vector2(x+6,807),RUSSET,2.)
		draw_line(Vector2(x-6,814),Vector2(x+6,814),RUSSET,2.)
	if game.page==1:
		var t := smoothstep(0.,.75,game.elapsed-game.taken_at)
		var pos: Vector2 = game.flight_start.lerp(Vector2(1372,805),t)
		pos.y -= sin(t*PI)*135
		sparkle(pos,25+sin(game.elapsed*3)*2,RUSSET)
		sparkle(pos,21+sin(game.elapsed*3)*2,Color("ffcb53"))
	text(Vector2(1414,824),"故事书  B",23,CREAM)

func journal() -> void:
	draw_rect(Rect2(-5000,-5000,12000,12000),Color("060c18ce"))
	panel(spread.grow(13),Color("552d25"),GOLD,21)
	panel(spread,Color("bc8b59"),INK,9)
	for x in [257,801]:
		panel(Rect2(x,133,542,631),Color("fff0cf"),Color("ce9d65"),8)
		draw_rect(Rect2(x+21,153,500,589),Color("c49b64"),false,1.5)
	for i in 42:
		draw_line(Vector2(800-i,138),Vector2(800-i,758),Color(.3,.12,.03,.20*(1-i/42.)))
		draw_line(Vector2(800+i,138),Vector2(800+i,758),Color(.3,.12,.03,.20*(1-i/42.)))
	text(Vector2(528,223),"雨夜首演",32,INK,true,false)
	var region := Rect2(Vector2.ZERO,Vector2(SKETCH.get_size())*.5)
	draw_texture_rect_region(SKETCH,Rect2(347,253,362,362),region)
	text(Vector2(528,665),"姐姐没能赶上那晚的演出。",23,INK,true,false)
	text(Vector2(528,706),"可妹妹说，她带着姐姐上了台。",23,INK,true,false)
	if game.page==2:
		sparkle(slot,26,RUSSET)
		sparkle(slot,22,Color("ffc543"))
		text(Vector2(1069,247),"夹在发间的北斗",30,INK,true,false)
		var stars := [Vector2(-129,-24),Vector2(-88,-33),Vector2(-56,-11),Vector2(-22,0),Vector2(43,37),Vector2(101,20),Vector2(80,-24)]
		for i in 7:
			var pos: Vector2 = Vector2(1084,343)+stars[i]
			if i>0: draw_line(pos,Vector2(1084,343)+stars[i-1],RUSSET,1.6,true)
			sparkle(pos,13 if i==0 else 7,RUSSET)
		draw_line(Vector2(1164,319),Vector2(1062,343),RUSSET,1.6,true)
		lines(["「数数看，北斗今晚只剩六颗。」","「第七颗，借你戴一晚。」","","搬家那天，旧衣柜被抬走，","她才又见到姐姐的字。","","这一次，她没把星星还回去。"],445)
	else:
		draw_circle(slot,26,Color("ffebc6"))
		draw_arc(slot,26,0,TAU,64,RUSSET,2.,true)
		sparkle(slot,19,Color("c09a68"))
		text(Vector2(1069,248),"搬家那天",30,INK,true,false)
		lines(["窗边的衣柜已经搬空。","墙上只剩半截纸和一枚钉子。","","她记得那里曾经有封信，","还别着一件很小的东西。","","满月时，信还在。","可那时，衣柜也还在。"],314)
		text(Vector2(1069,672),"点发间的星，别上发夹" if game.page==1 else "回到月相匣，寻找信上的小物件",21,RUSSET,true,false)
	text(Vector2(1280,203),"×",36,INK,true,false)
	text(Vector2(800,833),"B / Esc   合上故事书",21,CREAM,true)

func lines(content: Array, y: int) -> void:
	for line in content:
		text(Vector2(1069,y),line,22,INK,true,false)
		y += 39
