extends "res://ui/ink.gd"
const P=preload("res://ui/poses.gd")
const R=preload("res://core/roster.gd")
var sprites=[]
var glow_tex:GradientTexture2D
var replica=Sprite2D.new()

func setup_replica():
	replica.visible=false
	replica.centered=false
	replica.material=ShaderMaterial.new()
	replica.material.shader=preload("res://ui/echo.gdshader")
	add_child(replica)

func glow(pos,r,c):
	draw_texture_rect(glow_tex,Rect2(pos-Vector2.ONE*r,Vector2.ONE*r*2),false,c)

func update_replica(g,show_fight,e,fade):
	replica.visible=show_fight and g.phase=="fight" and not e.is_empty()
	if not replica.visible:return
	var f=g.p[e.id]
	# Congelar la pose que conectó aunque el jugador ya haya encadenado otro ataque.
	var idx=P.index({"kind":R.FACU,"state":"attack","book":f.book,"move":e.move,"age":e.age,"y":e.y},g.tick)
	var tex=sprites[0][idx]
	var h=f.bio.height*P.H[0][idx]
	var scale_factor=h/tex.get_height()
	var progress=minf(1.0,1.0-(e.due-g.tick)/float(R.ECHO_DELAY))
	replica.texture=tex
	replica.scale=Vector2(e.face,1)*scale_factor
	replica.position=Vector2(e.x+e.face*lerpf(-125,111,progress),FLOOR_Y-e.y-26*sin(progress*PI))
	replica.offset=Vector2(-tex.get_width()*P.ANCHOR[0][idx],-tex.get_height())
	replica.material.set_shader_parameter("phase",progress)
	replica.material.set_shader_parameter("opacity",fade)

# Los puntos se expresan en el espacio local del luchador, mirando hacia la derecha.
# Para cada antebrazo guardamos codo y reloj/guante, en unidades lógicas sobre el suelo.
const ARMS={
	0:[-88,375,-38,412,70,362,125,409], 1:[11,363,62,411,114,366,134,424],
	2:[-30,371,31,411,61,363,95,411], 3:[-32,374,22,413,40,367,80,410],
	4:[1,403,49,456], 5:[-12,201,44,241,85,196,101,248],
	6:[-163,414,-130,453,116,376,152,335], 7:[-56,368,-8,410,202,445,247,453],
	8:[234,408,306,411], 9:[-41,363,8,415,78,381,99,425],
	10:[-42,373,13,416,86,377,111,419], 11:[-81,337,-42,397,82,419,50,423],
	12:[-95,352,-120,309], 13:[-130,256,-153,218,136,247,84,266],
	14:[-144,335,-75,310,4,367,57,364], 15:[-76,311,-15,291],
	17:[-30,177,-30,71], 20:[-78,358,-28,387,82,395,40,376],
	21:[-104,345,-145,330,81,344,105,325], 24:[-89,375,-36,415,65,356,117,408],
	25:[-50,350,2,375,73,346,123,398], 26:[-84,370,-24,402,70,352,118,395],
	27:[-49,373,4,408,25,353,67,399], 28:[-71,362,-18,401,13,349,48,396],
	29:[-110,326,-152,281,112,305,147,277], 30:[-42,377,2,410,128,402,151,419],
	31:[-92,359,-78,308,68,363,87,313], 32:[-25,354,29,407,66,371,86,420],
	33:[-13,367,21,407,67,376,80,427], 34:[-50,374,-7,410,44,367,59,413],
	36:[4,383,57,414], 37:[-14,212,30,241,69,214,88,247],
	38:[-143,339,-81,359,13,349,43,393],
	42:[-86,130,-105,46,159,238,106,241], 43:[-99,112,-122,42],
	44:[-112,108,-117,37,129,213,178,204], 45:[-83,249,-54,204,115,218,115,267],
	46:[-62,292,-35,265,171,339,202,401], 47:[-31,375,-19,331,165,520,216,588],
	48:[-136,374,-118,320,112,328,122,405], 49:[224,415,303,422],
	50:[-113,360,-30,363,88,329,111,398], 51:[-29,396,-112,346],
	52:[223,412,147,393,-64,366,-65,314], 53:[-130,357,-51,345,93,335,112,409]
}

func circuits(pos,idx,face,t):
	if not ARMS.has(idx):return
	var coords=ARMS[idx]
	for i in range(0,coords.size(),4):
		var a=pos+Vector2(face*coords[i],-coords[i+1])
		var b=pos+Vector2(face*coords[i+2],-coords[i+3])
		var n=(b-a).normalized().orthogonal()*face
		glow(b,71,Color("ff092ebe"))
		for sign_dir in [-1,1]:
			var offset=n*sign_dir
			var path=PackedVector2Array([a+offset*9,a.lerp(b,.32)+offset*9,a.lerp(b,.48)+offset*3,b+offset*3])
			draw_polyline(path,Color("a60022"),7,true)
			draw_polyline(path,RED,5,true)
			draw_polyline(path,Color("fff1bc"),1.8,true)
			draw_circle(path[0],4,RED)
			draw_circle(path[0],2,PAPER)
		var pulse=a.lerp(b,fposmod(t/13.0,1.0))
		glow(pulse,20,PAPER)
		if i==0:
			ring(b,24,RED,3,t*.14,4.5)
			ring(b,29,PAPER,2,t*.14+PI,.9)

func chip_bolt(a,b,t,seed_id,strength):
	var path=PackedVector2Array([a])
	var normal=(b-a).normalized().orthogonal()
	for j in range(1,10):
		path.append(a.lerp(b,j*.1)+normal*sin(t*1.2+seed_id+j*17.2)*13)
	path.append(b)
	draw_polyline(path,Color(RED,strength*.75),8,true)
	draw_polyline(path,Color(PAPER,strength),2.5,true)

func watch_charge(pos,f,t):
	var u=clampf(float(f.age)/f.book.overclock.start,0,1)
	var wrist=pos+Vector2(f.face*(-28 if u<.83 else -145),-387 if u<.83 else -330)
	glow(wrist,60+110*u,Color("ff0623db"))
	for i in 3:
		ring(wrist,42+i*12,Color(PAPER,.84),3,i*TAU/3+t*.1,u*1.8)
	for i in 12:
		var v=Vector2.from_angle(i*TAU/12)
		draw_line(wrist+v*57,wrist+v*(71 if i%3==0 else 63),RED,3)
	if u>.8:
		circuits(pos,21,f.face,t)
		chip_bolt(wrist,pos+Vector2(f.face*106,-326),t,2,.8)

func plate(vertices,fill,edge,width=3):
	var path=PackedVector2Array(vertices)
	draw_colored_polygon(path,fill)
	path.append(path[0])
	draw_polyline(path,edge,width,true)

# Guantelete holográfico. Brazal, dorso, cuatro placas de nudillos y pulgar.
func gauntlet(pos,f,t,idx):
	var m=f.book.magnet
	var u=float(f.age)/m.start
	var fade=1.0-smoothstep(m.start+m.active,m.start+m.active+7,f.age)
	if fade<=0:return
	var charge=smoothstep(.16,1,u)
	var striking=idx==49
	var hand=Vector2(370,-417) if striking else Vector2(-94,-301) if idx==48 else Vector2(0,-363)
	var size=(1.0 if striking else .22+.43*charge)*fade
	var origin=pos+Vector2(hand.x*f.face,hand.y)
	glow(origin,254*size,Color("ff002bcf"))
	draw_set_transform(origin,0 if striking else .83*f.face,Vector2(f.face*(.87 if striking else 1.0),1)*size)
	if striking:
		for i in 14:
			var length=175+fposmod(i*73+t*15,81)
			var y=sin(i*16.5)*80
			if y<0:length=minf(length,196)
			slab(-length,y,length-32,3+i%5,Color(RED,.76) if i%3 else Color(PAPER,.72),18)
	if not striking:
		for side in [-1,1]:
			chip_bolt(Vector2(-175,side*31),Vector2(134,side*122),t,side*81,.8)
	var shade=Color("860525cb")
	var core=Color("f91537c7")
	var flare=Color("ff7d70")
	plate([Vector2(-183,-52),Vector2(-22,-72),Vector2(10,81),Vector2(-178,58)],shade,RED,6)
	for k in 3:
		var x=-161+k*39
		plate([Vector2(x,-62),Vector2(x+28,-67),Vector2(x+37,68),Vector2(x+9,62)],core,flare)
		line(x+6,-49,x+12,47,PAPER,3)
	plate([Vector2(-55,-70),Vector2(34,-99),Vector2(116,-97),Vector2(151,-32),Vector2(144,65),Vector2(81,99),Vector2(-48,67)],shade,PAPER,5)
	plate([Vector2(-48,-62),Vector2(34,-89),Vector2(92,-86),Vector2(116,-48),Vector2(97,51),Vector2(47,67),Vector2(-43,42)],core,RED,6)
	for j in 4:
		var x=[117,129,126,111][j]
		var y=-98+j*43
		plate([Vector2(x-38,y+8),Vector2(x+20,y),Vector2(x+51,y+6),Vector2(x+60,y+25),Vector2(x+50,y+43),Vector2(x-25,y+42)],shade,RED,5)
		plate([Vector2(x-17,y+9),Vector2(x+34,y+4),Vector2(x+51,y+23),Vector2(x+40,y+33),Vector2(x-11,y+34)],core,flare)
		line(x+42,y+7,x+52,y+23,PAPER,5)
		line(x+52,y+23,x+44,y+34,PAPER,4)
		line(x-5,y+14,x+10,y+12,PAPER,3)
	plate([Vector2(-27,43),Vector2(20,31),Vector2(51,52),Vector2(119,61),Vector2(141,87),Vector2(113,108),Vector2(47,103),Vector2(-27,67)],core,flare,5)
	line(49,58,85,61,PAPER,3)
	line(85,61,108,85,PAPER,3)
	if striking:
		for j in [-1,1]:
			var last=Vector2(126,98*j)
			chip_bolt(Vector2(-156,55*j),Vector2(-21,105*j),t,j*37,.83)
			chip_bolt(Vector2(-21,105*j),last,t,j*52,.83)
	# Emisor central con el motivo de circuito de Overclock.
	var center=Vector2(23,-17)
	glow(center,86,RED)
	for j in 3:
		ring(center,39,Color("ffe6bf"),4,t*.07+j*TAU/3,1.65)
	ring(center,30,PAPER,2)
	for j in 2:
		var x=-4+j*21
		draw_polyline(PackedVector2Array([Vector2(x,-33),Vector2(x+17,-17),Vector2(x,-1)]),PAPER,7,true)
	draw_set_transform(Vector2.ZERO)

func overclock_pulse(pos,r):
	glow(pos,364*(1-r),Color(RED,.32*(1-r)))
	for i in 3:
		var radius=165+169*r+i*14
		for j in 4:
			var start=j*PI*.5+i*.1+r*.55
			ring(pos,radius,Color(PAPER if i==1 else RED,.9*(1-r)),(6-i)*(1-r),start,1.19)
	for j in 20:
		var u=Vector2.from_angle(j*TAU/20)
		var point=pos+u*(172+139*r)
		draw_line(point,point+u*27*(1-r),Color(RED,1-r),5,true)

func glitch(f,pos,idx,t):
	var a=f.age
	if a<3 or a>=f.book.dash.start:return false
	var transit=a>=R.DASH_OUT and a<R.DASH_IN
	var amount=smoothstep(3,R.DASH_OUT,a) if a<R.DASH_IN else 1.0-smoothstep(R.DASH_IN,f.book.dash.start,a)
	var center=pos-Vector2(0,249)
	glow(center,365,Color("ff003857"))
	if transit or a>=R.DASH_IN:
		var direction=signf(f.dash_to-f.dash_from)
		for i in 31:
			var u=fposmod(.073*t+i*.617,1.0)
			var x=lerpf(f.dash_from,f.x,u)
			var y=pos.y-202-sin(i*36.83)*160
			var length=minf(absf(f.x-f.dash_from),20+(i%7)*28)
			slab(x,y,-direction*length,3+i%6,Color(PAPER if i%5==0 else RED,.82*u*amount))
		if transit:
			var landing=Vector2(f.dash_to,pos.y-10)
			draw_set_transform(landing,0,Vector2(1,.13))
			ring(Vector2.ZERO,154,RED,12)
			draw_set_transform(Vector2.ZERO)
	# Desmontar el dibujo en franjas de textura. El mismo reloj de combate las vuelve a unir.
	var tex=sprites[0][idx]
	var h=f.bio.height*P.H[0][idx]
	var w=tex.get_width()*h/tex.get_height()
	draw_set_transform(pos,0,Vector2(f.face,1))
	for j in 36:
		var noise=sin(j*91.13+t*.62)
		var slide=amount*noise*(158 if transit else 53)
		var y=-h+j*h/36
		var x=slide-w*P.ANCHOR[0][idx]
		if not transit or noise>.13:
			var src=Rect2(0,j*tex.get_height()/36.0,tex.get_width(),tex.get_height()/36.0)
			var dst=Rect2(x,y,w,h/36+.45)
			draw_texture_rect_region(tex,dst,src,Color.WHITE.lerp(Color(2.1,.16,.23,.65),amount))
		var col=RED if j%5 else PAPER
		slab(slide+sin(27*j)*123,y,amount*(17+j%6*14),5+j%5,col)
		slab(-slide*1.3+sin(11*j)*156,y-6,amount*13,12,Color(col,.84))
	draw_set_transform(Vector2.ZERO)
	return true

func elbow_trace(pos,face,a):
	draw_set_transform(pos+Vector2(face*12,-314),0,Vector2(face,1))
	for i in 3:
		ring(Vector2.ZERO,260-i*15,Color(PAPER if i==1 else RED,.85),8-i*2,-1.77+.04*a,1.53)
	draw_set_transform(Vector2.ZERO)
	glow(pos+Vector2(face*233,-410),89,Color("ff183bad"))
