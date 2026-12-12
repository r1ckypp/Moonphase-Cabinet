extends "res://experiments/phase/journal.gd"

const Book = preload("res://campaign/chapters.gd")
const EDGE:=Color("ad905d")
const BLUE:=Color("91bdc9")
const PALE:=Color("d3c3a4")
const DARK:=Color("0c1c28f7")
const LACQUER:=Color("102b39ed")
const SIDES:=[-1,1,0]
var buttons:Dictionary={}
var controls_open:=false
var feedback_open:=false

func _ready() -> void:
	var serif:=SystemFont.new()
	serif.font_names=PackedStringArray(["Songti SC","STSong","Noto Serif CJK SC"])
	font=serif

func lacquer(rect:Rect2,color:Color,border:Color,radius:int,ornament:=false) -> void:
	panel(Rect2(rect.position+Vector2(0,4),rect.size),Color("02070c55"),Color.TRANSPARENT,radius)
	panel(rect,color,border,radius)
	panel(rect.grow(-4),Color.TRANSPARENT,Color(border,.27),maxi(2,radius-4))
	draw_line(rect.position+Vector2(radius,1),rect.position+Vector2(rect.size.x-radius,1),Color("f4dfa038"),1.2,true)
	if ornament:
		for sx in [0.,1.]:
			for sy in [0.,1.]:
				sparkle(rect.position+Vector2(12+sx*(rect.size.x-24),12+sy*(rect.size.y-24)),4.5,border)

func astrolabe(center:Vector2) -> void:
	for i in 32:
		var dir:=Vector2.from_angle(i*TAU/32.)
		draw_line(center+dir*37,center+dir*(43 if i%4==0 else 40),EDGE,1.2,true)
	draw_arc(center,34,0,TAU,72,Color("e0bd78"),1.4,true)
	draw_arc(center,46,0,TAU,72,Color("79623f"),1.,true)
	disk(center,.375,24)
	for x in [-70.,70.]:sparkle(center+Vector2(x,0),7,GOLD)

func pick(point:Vector2) -> String:
	for key in buttons:
		if buttons[key].has_point(point):return key
	return ""

func handle_at(p:Vector2) -> int:
	if not controls_open:return 2
	for i in 3:
		if Rect2(42+116*i,640,109,48).has_point(p):return SIDES[i]
	return 2

func button(id:String,label:String,r:Rect2,primary:=false,enabled:=true,px:=22) -> void:
	var lit:bool=enabled and (id==game.last_hover or r.has_point(get_local_mouse_position()))
	var bg:=Color("765235") if primary else LACQUER
	if lit:bg=bg.lightened(.13)
	if not enabled:bg=Color("18212a")
	lacquer(r,bg,GOLD if primary or lit else EDGE if enabled else Color("5b574e"),9)
	if primary and enabled:
		for x in [r.position.x+14,r.end.x-14]:sparkle(Vector2(x,r.get_center().y),4,GOLD)
	text(r.get_center()+Vector2(0,px*.35),label,px,CREAM if enabled else Color("988f80"),true,false)
	if enabled:buttons[id]=r

func rule(x:float,y:float,w:float) -> void:
	draw_line(Vector2(x,y),Vector2(x+w,y),Color("bfa0696e"),1.2)
	for side in [-1,1]:
		var p:=Vector2(x+w*.5+side*19,y)
		draw_line(p-Vector2(6,0),p+Vector2(6,0),EDGE,1.2,true)
	sparkle(Vector2(x+w*.5,y),7,GOLD)

func title(s:String,sub:String) -> void:
	lacquer(Rect2(1090,78,450,744),DARK,EDGE,18,true)
	panel(Rect2(1102,90,426,720),Color.TRANSPARENT,Color("8d744546"),14)
	astrolabe(Vector2(1315,153))
	text(Vector2(1315,247),s,43,CREAM,true,false)
	text(Vector2(1315,296),sub,20,PALE,true,false)
	rule(1148,330,334)

func vertical(rows:Array) -> void:
	for i in rows.size():
		var row:Array=rows[i]
		button(row[0],row[1],Rect2(1144,365+i*70,342,55),i==0)

func _draw() -> void:
	buttons.clear()
	if game==null:return
	if game.screen not in ["play","show"]:
		draw_rect(Rect2(-5000,-5000,12000,12000),Color("0810204b"))
	match game.screen:
		"home":
			title("月 相 匣","转动房间，拼出遗落的回忆")
			var first:="继续游戏" if game.cleared!=0 else "开始游戏"
			if game.cleared==game.COMPLETE:first="从第一关重玩"
			vertical([["continue",first],["map","关卡选择"],["album","故事书    %d / 5"%count_bits(game.collected)],["settings","声音设置"],["about","关于"],["quit","退出游戏"]])
		"pause":
			title("暂停","第 %d 关   ·   %s"%[game.level+1,Book.TITLES[game.level]])
			vertical([["resume","继续游戏"],["retry","重试本关"],["map","关卡选择"],["album","故事书"],["settings","声音设置"],["home","回到首页"]])
		"map":
			title("关卡选择","已解开   %d / 5"%count_bits(game.cleared))
			for i in Book.TITLES.size():
				var state:="未解锁" if i>game.unlocked() else "可挑战"
				if game.cleared&(1<<i):state="已收藏" if game.collected&(1<<i) else "已通关"
				var label:="0%d    %s    ·    %s"%[i+1,Book.TITLES[i],state]
				button("act%d"%i,label,Rect2(1125,350+i*68,380,61),i==game.cursor_level,i<=game.unlocked(),20)
			button("back","返回",Rect2(1144,708,342,56))
		"about":
			title("关于","如果房间也记得时间")
			var lines:=["有些事，人会忘，房间却记得。","灯罩上的小孔，书里的一片花瓣，","都能把一个晚上留住。","","你是桌前的巫师。转动月相匣，","让两段回忆短暂地相遇。","","月亮不必每一晚都圆满。"]
			for i in lines.size():text(Vector2(1315,385+37*i),lines[i],21,CREAM,true,false)
			button("back","返回",Rect2(1144,708,342,56))
		"settings":
			title("声音设置","音量自动保存")
			for i in 2:
				var v:int=game.music_level if i==0 else game.effects_level
				var id:="volsong" if i==0 else "volfx"
				var y:=393+142*i
				text(Vector2(1315,y),["钢琴配乐","机关与旋律"][i],23,CREAM,true,false)
				button(id+"-","−",Rect2(1145,y+21,60,51),false,v>0,28)
				button(id+"+","+",Rect2(1425,y+21,60,51),false,v<5,28)
				for j in 5:draw_circle(Vector2(1243+j*36,y+47),8,GOLD if j<v else Color("364961"))
			button("back","返回",Rect2(1144,708,342,56))
		"play":hud()
		"album":album()
		"show":
			lacquer(Rect2(578,794,444,64),DARK,EDGE,18,true)
			text(Vector2(800,834),"机关已解开   ·   空格继续",22,GOLD,true,false)
		"win":
			var i:int=game.level
			title("记忆重现","0%d   /   %s"%[i+1,Book.TITLES[i]])
			story(i,Vector2(1315,398),18,47,CREAM)
			var saved:bool=bool(game.collected&(1<<i))
			button("keep",("已收藏    " if saved else "收藏到故事书    ·    ")+Book.ITEMS[i],Rect2(1131,554,368,54),false,not saved,20)
			button("next","下一关    →" if i<game.LAST else "看尾声    →",Rect2(1131,631,368,61),true)
			button("map","关卡选择",Rect2(1131,711,175,50),false,true,20)
			button("retry","再玩一次",Rect2(1324,711,175,50),false,true,20)
		"end":
			title("月落之后","五个机关都已解开")
			text(Vector2(1315,405),"灯熄了，花合上了。",24,CREAM,true,false)
			text(Vector2(1315,454),"沙漏里还留着一点花开的光。",21,CREAM,true,false)
			text(Vector2(1315,511),"故事书已收藏    %d / 5"%count_bits(game.collected),19,GOLD,true,false)
			button("album","翻开故事书",Rect2(1144,557,342,55),true)
			button("map","重温关卡",Rect2(1144,629,342,55))
			button("home","回到首页",Rect2(1144,701,342,55))
	if game.save_error:text(Vector2(800,39),"无法写入本地存档，进度暂存在本次游戏中。",19,GOLD,true)

func count_bits(v:int) -> int:
	var count:=0
	for i in Book.TITLES.size():
		if v&(1<<i):count+=1
	return count

func story(i:int,p:Vector2,px:int,gap:int,color:Color) -> void:
	for line in Book.STORIES[i]:
		text(p,line,px,color,true,false)
		p.y+=gap

func hud() -> void:
	var i:int=game.level
	lacquer(Rect2(22,18,391,255),Color("0c1c28e8"),EDGE,15,true)
	sparkle(Vector2(384,43),7,GOLD)
	text(Vector2(43,56),"0%d   /   05     ·     %s"%[i+1,Book.THEMES[i]],18,GOLD)
	text(Vector2(42,106),Book.TITLES[i],34,CREAM)
	rule(43,122,341)
	text(Vector2(43,154),Book.TASKS[i],20,CREAM)
	text(Vector2(43,187),Book.NOTES[i],18,PALE)
	button("hint",["提示   H","再想想   H","看解法   H","收起   H"][game.hint],Rect2(42,211,152,46),false,true,19)
	if game.hint>0:
		var clue:String=Book.HINTS[i][game.hint-1]
		lacquer(Rect2(41,270,345,99),DARK,EDGE,12,true)
		text(Vector2(60,309),clue.left(15),19,CREAM,false,false)
		text(Vector2(60,341),clue.substr(15),19,CREAM,false,false)
	button("back","菜单   Esc",Rect2(1393,44,160,47),false,true,20)
	button("album","故事书   B",Rect2(1393,105,160,47),false,true,20)
	if i==4:
		var p:Vector2=game.project(game.glass)
		buttons["freeze"]=Rect2(p-Vector2(62,111),Vector2(124,215))
		var green:=Color("b8f888") if game.room.frozen else GOLD
		var label_rect:=Rect2(p.x-88,391,176,44)
		lacquer(label_rect,DARK,green,16)
		text(label_rect.get_center()+Vector2(0,7),"解除定格   F" if game.room.frozen else "定格花期   F",19,green,true,false)
		buttons["freeze_label"]=label_rect
		if not feedback_open:
			lacquer(Rect2(595,640,410,48),DARK,EDGE,15)
			text(Vector2(800,671),game.status(),20,green,true,false)
	if controls_open:
		lacquer(Rect2(23,704,332,136),Color("0c1c28d9"),Color("9c815566"),13)
		for j in 3:
			var rect:=Rect2(42+116*j,640,109,48)
			var color:Color=[BLUE,GOLD,CREAM][j]
			var selected:bool=game.selected==SIDES[j]
			lacquer(rect,Color("294757") if selected else NIGHT,color if selected else EDGE,12)
			if selected:sparkle(Vector2(rect.get_center().x,rect.position.y-7),5,color)
			text(rect.get_center()+Vector2(0,7),["蓝侧","金侧","底座"][j],20,color,true,false)
		text(Vector2(44,727),"拖动房间或按钮   单独旋转",18,CREAM)
		text(Vector2(44,755),"Shift + 拖动   转动底座",18,CREAM)
		text(Vector2(44,783),"R   复原本关",18,CREAM)
	button("controls","收起   −" if controls_open else "操作   +",Rect2(42,793,150,40),false,true,18)
	lacquer(track,NIGHT,EDGE,20,true)
	var n:=roundi(game.phase*8)
	if n%2==0 and absf(game.phase-n*.125)>=.028:
		n+=1 if game.phase>n*.125 else -1
	for j in 9:
		disk(Vector2(496+76*j,810),j/8.,17 if n==j else 10)
	draw_line(Vector2(496,846),Vector2(1104,846),EDGE,1.3)
	for j in 25:
		var x:=496+j*25.333
		draw_line(Vector2(x,841),Vector2(x,846),Color("b99a6266"),1.)
	sparkle(Vector2(496+608*game.phase,846),10,GOLD)
	var label:String=PHASES[n]+"   ·   滚轮调节"
	lacquer(Rect2(673,718,254,45),Color("132c39f5"),EDGE,13)
	text(Vector2(800,748),label,19,CREAM,true,false)
	if game.can_take:
		var point:Vector2=game.focus_point()
		draw_arc(point,48+sin(game.elapsed*3.)*4.,0,TAU,64,GOLD,2.,true)
		sparkle(point+Vector2(35,-33),9,CREAM)
	if feedback_open:
		var feedback:String=game.status()
		if game.message_time>0:feedback=game.message
		lacquer(Rect2(1180,696,378,170),DARK,EDGE,15,true)
		text(Vector2(1369,749),feedback,19,CREAM,true,false)
	button("feedback","收起提示   −" if feedback_open else "提示   +",Rect2(1393,696,165,40),false,true,18)
	button("verify",Book.ACTIONS[i]+"   ↵" if game.can_take else "试一试   ↵",Rect2(1211,771,316,65),game.can_take)

func album() -> void:
	var i:int=game.reading
	var owned:bool=bool(game.collected&(1<<i))
	draw_rect(Rect2(-4000,-4000,9000,9000),Color("050912af"))
	lacquer(spread.grow(13),Color("5c352a"),GOLD,16,true)
	panel(spread,Color("d8b987"),INK,10)
	for x in [257,801]:
		panel(Rect2(x,133,542,631),Color("f6e6c8"),RUSSET,9)
		draw_rect(Rect2(x+21,153,500,589),Color("bd9560"),false,1.5)
	for j in 39:
		for dx in [-1,1]:
			draw_line(Vector2(800+dx*j,140),Vector2(800+dx*j,756),Color(.25,.13,.02,.18*(1.-j/39.)))
	text(Vector2(529,224),"月相匣   ·   故事书",27,INK,true,false)
	text(Vector2(1070,228),Book.TITLES[i],32,INK,true,false)
	if owned:
		keepsake(i)
		text(Vector2(529,690),Book.ITEMS[i],23,RUSSET,true,false)
		story(i,Vector2(1068,357),22,65,INK)
		text(Vector2(1068,626),Book.POSTSCRIPTS[i],18,RUSSET,true,false)
	else:
		draw_arc(Vector2(529,445),114,0,TAU,96,Color("b5976b"),2.)
		sparkle(Vector2(529,445),44,Color("b5976b"))
		text(Vector2(529,679),"这一页还空着",22,RUSSET,true,false)
		text(Vector2(1070,404),"通关后可选「收藏到故事书」。",23,INK,true,false)
		text(Vector2(1070,457),"随时可以回去重玩，补上这一页。",20,RUSSET,true,false)
	text(Vector2(1070,701),"%d   /   5"%(i+1),20,RUSSET,true,false)
	button("left","上一页",Rect2(421,809,197,57))
	button("back","合上故事书   B",Rect2(680,809,240,57),true)
	button("right","下一页",Rect2(982,809,197,57))

# Ink illustrations on the four collected pages.
func oval(center:Vector2, radii:Vector2, angle:float, color:Color) -> void:
	var points:=PackedVector2Array()
	for j in 40:
		points.append(center+(Vector2.from_angle(j*TAU/40.)*radii).rotated(angle))
	draw_colored_polygon(points,color)
	points.append(points[0])
	draw_polyline(points,Color("613f31a6"),1.6,true)

func keepsake(index:int) -> void:
	var p:=Vector2(529,445)
	var gold:=Color("dd9e47")
	var teal:=Color("275265")
	draw_circle(p,173,Color("ecd5ac"))
	for r in [166,178]:draw_arc(p,r,0,TAU,120,EDGE,1.5,true)
	for j in 24:
		var dir:=Vector2.from_angle(j*TAU/24.)
		if j%3==0:sparkle(p+dir*172,10,RUSSET)
		else:draw_circle(p+dir*172,2.2,EDGE)
	match index:
		0:
			for s in [-1,1]:
				draw_line(p+Vector2(0,-124),p+Vector2(s*71,-62),INK,6,true)
			draw_colored_polygon(PackedVector2Array([p+Vector2(-73,-69),p+Vector2(73,-69),p+Vector2(109,76),p+Vector2(-109,76)]),teal)
			for j in 2:
				oval(p+Vector2(0,-69+145*j),Vector2(74+36*j,14+6*j),0,gold)
			for a in [Vector2(-68,-22),Vector2(-41,-32),Vector2(-18,-16),Vector2(8,-19),Vector2(22,21),Vector2(61,15),Vector2(66,-9)]:
				sparkle(p+a,13,GOLD)
				draw_circle(p+a,5,CREAM)
		1:
			panel(Rect2(p-Vector2(68,111),Vector2(136,232)),teal,INK,7)
			draw_rect(Rect2(p-Vector2(59,102),Vector2(118,214)),GOLD,false,2.)
			draw_line(p+Vector2(0,-90),p+Vector2(18,-139),gold,7,true)
			draw_circle(p-Vector2(0,87),6,GOLD)
			draw_line(p+Vector2(0,-9),p+Vector2(7,91),Color("aabe7c"),4,true)
			for s in [-1,1]:
				oval(p+Vector2(21*s,49+s*10),Vector2(26,10),-.66*s,Color("aec592"))
			for j in 8:
				var a:=j*PI/4.
				oval(p+Vector2(0,-16)+Vector2.from_angle(a)*24,Vector2(22,10),a,Color("ffdfcb"))
			draw_circle(p-Vector2(0,16),13,gold)
		2:
			for s in [-1,1]:
				draw_line(p,p+Vector2(29*s,-87),INK,3,true)
				draw_circle(p+Vector2(29*s,-87),5,RUSSET)
				for j in 2:
					var c:=p+Vector2((66-j*21)*s,-33+j*81)
					oval(c,Vector2(74-j*18,42-j*9),s*(-.62+j*1.56),teal)
					oval(c,Vector2(62-j*18,33-j*9),s*(-.62+j*1.56),Color("55a7b5"))
					sparkle(c,19,GOLD)
			oval(p,Vector2(11,57),0,INK)
		3:
			var dir:=Vector2(.675,.738)
			draw_line(p-dir*68,p+dir*115,INK,22,true)
			draw_line(p-dir*68,p+dir*115,gold,14,true)
			for j in [68,99]:
				draw_line(p+dir*j,p+dir*j+dir.orthogonal()*36,gold,19,true)
			for s in [-1,1]:
				var center:Vector2=p-dir*76+dir.orthogonal()*37*s
				draw_arc(center,38,0,TAU,72,INK,17,true)
				draw_arc(center,38,0,TAU,72,gold,12,true)
			draw_circle(p-dir*22,20,RUSSET)
			sparkle(p-dir*22,16,GOLD)
		4:
			for side in [-1,1]:
				var end:=p+Vector2(0,110*side)
				draw_line(end-Vector2(80,0),end+Vector2(80,0),INK,17,true)
				draw_colored_polygon(PackedVector2Array([p,end+Vector2(65,0),end-Vector2(65,0)]),teal)
				var sand:=p+Vector2(0,side*73)
				draw_colored_polygon(PackedVector2Array([p,sand+Vector2(41,0),sand-Vector2(41,0)]),Color("afdf57"))
				draw_line(p+Vector2(77*side,-105),p+Vector2(77*side,105),gold,7,true)
			sparkle(p,17,GOLD)
