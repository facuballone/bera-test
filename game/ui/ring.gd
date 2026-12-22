extends "res://ui/nahu_fx.gd"
var fx=[]
var shake=0
var focus=-1
var chosen=0
var zoom=1.0

func count_poses():
	return P.H[focus].size()

func show_echo(g,show_fight):
	var snapshot=g.echo
	var opacity=1.0
	if snapshot.is_empty():
		for e in fx:
			if e.kind=="echo" and e.age<6:
				snapshot=e.pose
				opacity=1.0-e.age/6.0
	update_replica(g,show_fight and focus<0,snapshot,opacity)

func _ready():
	setup_replica()
	for i in R.PEOPLE.size():
		sprites.append([])
		for j in P.H[i].size():
			sprites[i].append(load("res://art/%d_%d.png"%[i,j]))
	glow_tex=GradientTexture2D.new()
	glow_tex.width=256
	glow_tex.height=256
	glow_tex.fill=GradientTexture2D.FILL_RADIAL
	glow_tex.fill_from=Vector2(.5,.5)
	glow_tex.fill_to=Vector2(1,.5)
	glow_tex.gradient=Gradient.new()
	glow_tex.gradient.offsets=PackedFloat32Array([0,.25,.6,1])
	glow_tex.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.56),Color(1,1,1,.14),Color(1,1,1,0)])

func update_fx(g):
	shake=maxi(0,shake-1)
	for e in fx.duplicate():
		e.age+=1
		if e.age>17:fx.erase(e)
	for e in g.events:
		e.age=0
		fx.append(e)
		if e.kind in ["heavy","magnet","upper","shoulder","salame","corte","pedro_alto"]:shake=8
		if e.kind in ["hit","dash","headbang","wave_hit","retorno","pedro"]:shake=4

func orb(pos,r,t,opening=0.0):
	glow(pos,r*2.4,Color("ffc330aa"))
	var split=opening*r*.84
	if opening>0:
		glow(pos,168,CYAN)
	for half in [1,-1]:
		draw_set_transform(pos+Vector2(0,split*half),0,Vector2(1,half))
		for layer in 4:
			var size=r*[1.065,1.0,.93,.85][layer]
			var points=PackedVector2Array()
			for j in 33:
				points.append(Vector2.from_angle(PI*j/32)*size+Vector2(0,-layer*2))
			draw_colored_polygon(points,[INK,Color("9d4817"),Color("db7614"),GOLD if half<0 else Color("f1931f")][layer])
		ring(Vector2.ZERO,r*.9,Color("ffeb97"),4,.46,1.11)
		ring(Vector2.ZERO,r*.76,Color("a54b11"),2,.14,2.86)
		slab(-r,-3,2*r,r*.25,INK)
		slab(-r,0,2*r,r*.16,CYAN)
		for i in [-1,1]:
			draw_circle(Vector2(i*.66*r,.36*r),r*.064,INK)
			draw_circle(Vector2(i*.66*r,.36*r),r*.037,PAPER)
	draw_set_transform(pos,sin(t*.1)*.25)
	draw_circle(Vector2.ZERO,r*.51,INK)
	draw_circle(Vector2.ZERO,r*.44,GOLD)
	draw_circle(Vector2.ZERO,r*.38,INK)
	draw_circle(Vector2.ZERO,r*.32,CYAN)
	draw_colored_polygon(PackedVector2Array([Vector2(-.05,-.3),Vector2(.21,-.3),Vector2(0,-.02),Vector2(.18,-.02),Vector2(-.15,.31),Vector2(-.03,.05),Vector2(-.2,.05)])*Transform2D(0,Vector2.ZERO).scaled(Vector2.ONE*r),INK)
	draw_set_transform(Vector2.ZERO)
	for i in 3:
		ring(pos,r+13+i*5,Color("ffdf77d0"),3,t*.12+i*2,1.25)
	if opening>0:
		ring(pos,r*(opening+.4),PAPER,6)
		glow(pos,185*opening,CYAN)

func sprite(f,idx,pos,factor=1.0,tint=Color.WHITE):
	var tex=sprites[f.kind][idx]
	var h=f.bio.height*P.H[f.kind][idx]*factor
	var w=tex.get_width()*h/tex.get_height()
	var x=-w*P.ANCHOR[f.kind][idx]
	var grounded=idx in [20,21,22,23] if f.kind in [R.ARI,R.NAHU] else idx in [16,39,40,41]
	if grounded:pos.x=clampf(pos.x,w/2,1920-w/2)
	draw_set_transform(pos,0,Vector2(f.face,1))
	draw_texture_rect(tex,Rect2(x,-h,w,h),false,tint)
	draw_set_transform(Vector2.ZERO)

func fighter(f,t):
	var idx=P.index(f,t)
	var pos=Vector2(f.x,FLOOR_Y-f.y)
	if f.state=="caught":return
	if f.kind==R.NAHU:
		pos=rider_pos(f,t)
		rider_background(f,pos,idx,t)
		sprite(f,idx,pos,1,Color(1.95,1.85,1.75) if f.flash>2 else Color.WHITE)
		rider_detail(f,pos,idx,t)
		return
	if f.kind==R.ARI:
		ari_fx(f,pos,idx,t)
	if f.move=="dash":
		if glitch(f,pos,idx,t):return
		if idx==52:elbow_trace(pos,f.face,f.age-f.book.dash.start)
	if f.kind==1 and idx==49:
		var origin=pos+Vector2(0,-292)
		glow(origin,385,Color("ffae2475"))
		for j in 3:
			ring(origin,253+j*12,Color("ffc552c5"),4,t*.06+j*TAU/3,1.36)
	if f.kind==1 and idx in [50,51,52]:
		glow(pos-Vector2(0,275),427,Color("ffb528c0"))
		for j in 9:
			var pt=pos+Vector2(-f.face*(54+j*14),-130-j*39)
			draw_line(pt,pt-Vector2(f.face*(76+77*sin(j*14+t)),15),GOLD,5,true)
	if idx in [43,44]:
		var foot=pos+Vector2(f.face*(38 if idx==43 else 83),-61)
		draw_set_transform(foot,0,Vector2(f.face,.23))
		for k in 3:
			ring(Vector2.ZERO,(253 if idx==43 else 291)-k*21,Color(ACCENT[f.kind],.69-k*.13),7-k,-.38,1.82)
		draw_set_transform(Vector2.ZERO)
	if idx in [46,47] and f.age<=f.book.upper.start+10:
		draw_set_transform(pos+Vector2(-f.face*89,-439),0,Vector2(f.face,1))
		for k in 3:
			ring(Vector2.ZERO,289-k*17,Color(ACCENT[f.kind],.83-k*.20),9-k*2,-.69 if idx==47 else .11,1.3)
		draw_set_transform(Vector2.ZERO)
	if f.state=="attack" and f.move in ["ball","overclock","drink"]:
		var r=float(f.age)/f.book[f.move].start
		if r<=1.1:
			var origin=pos+Vector2(0,-300)
			glow(origin,395,Color(ACCENT[f.kind],r*.7))
			for i in 9:
				var u=Vector2.from_angle(t*.025+i*TAU/9)
				var point=origin+u*(355-r*150)
				draw_line(point,point-u*40,Color(ACCENT[f.kind],r),4)
	if f.buff:
		glow(pos-Vector2(0,257),380,Color(ACCENT[f.kind],.43))
		for i in 11:
			var y=fposmod(i*73+4*t,560)
			var x=sin(i*27+t*.04)*(173+f.kind*35)
			slab(pos.x+x,pos.y-y,5,14,ACCENT[f.kind],4)
	if f.kind!=R.ARI and idx in [8,10,11,13] and f.age<25:
		var tip=pos+Vector2(f.face*300,-350 if idx in [8,11] else -210)
		for i in 4:
			var a=tip-Vector2(f.face*20,15*i)
			draw_line(a,a+Vector2(-f.face*(110+i*28),30+i*3),Color(ACCENT[f.kind],.8),5-i,true)
	sprite(f,idx,pos,1,Color(1.95,1.85,1.75) if f.flash>2 else Color.WHITE)
	if f.kind==1 and idx==49:
		var x=clampf(f.x,145,1775)
		slab(x-133,222,260,47,INK,10)
		txt("PACIENCIA",x,258,35,GOLD,1,TITLE)
		slab(x-133,270,260*(1.0-(f.age-f.book.patience.start)/float(f.book.patience.active)),6,GOLD)
	if f.kind==1 and idx==52:
		glow(pos+Vector2(f.face*211,-315),128,Color("ffb935bf"))
	if f.kind==0:
		if f.buff:circuits(pos,idx,f.face,t)
		if f.move=="overclock" and not f.buff:watch_charge(pos,f,t)
		if f.move=="magnet":gauntlet(pos,f,t,idx)
	if f.kind==1 and idx in [0,1,24,25,18,19,22]:
		var pt=pos+Vector2(f.face*(110 if idx!=19 else -73),-435)
		for i in 4:
			var v=Vector2.from_angle(t*.045+i*1.57)
			draw_line(pt+v*41,pt+v*(45+12*abs(sin(t*.09))),GOLD,3,true)

func impact(e):
	var r=e.age/18.0
	var pos=Vector2(e.x,FLOOR_Y-e.y)
	var col=CYAN if e.kind in ["block","catch","ball"] else ACCENT[e.fighter]
	if e.kind=="riff":
		ring(pos,32+r*138,Color(VIOLET,1-r),6)
		return
	if e.kind=="grab":
		for i in [-1,1]:ring(pos,50-r*32,Color(PAPER,1-r),5,i*PI*.5-.75,1.5)
		return
	if e.kind=="echo":
		glow(pos,135*(1-r),Color("ff113fac"))
		for j in 24:
			var v=Vector2.from_angle(j*2.4)
			var pt=pos+v*(22+155*r)*(1.0-j%4*.12)
			var size=(8+j%5*3)*(1-r)
			slab(pt.x,pt.y,size,size,Color(RED if j%3 else PAPER,1-r))
		return
	if e.kind=="ball" and e.y==450:
		ring(pos,32+r*71,Color(col,1-r),4)
		return
	if e.kind=="dust":
		for j in 6:
			draw_circle(pos+Vector2((j-2.5)*63*r,-r*(j%3)*24),24*r,Color(PAPER,.4*(1-r)))
		return
	var size=228 if e.kind in ["heavy","drink","ball","magnet","upper","shoulder","counter","salame","wave_hit","corte","retorno"] else 133
	if e.kind=="pedro_alto":
		size=112
		for i in 3:ring(pos,32+78*r+i*16,Color(LIME,1-r),4)
	if e.kind=="corte":
		for j in 12:
			var pt=pos+Vector2.from_angle(j*TAU/12.0+e.x*.01)*(24+242*r)
			draw_line(pt,pt-Vector2(61,92)*(1-r),Color(LIME if j%3 else PAPER,1-r),6,true)
	if e.kind=="counter":
		col=GOLD
		var x=clampf(pos.x,155,1765)
		txt("¡BASTA!",x,pos.y-143,68,INK,1,TITLE)
		txt("¡BASTA!",x-4,pos.y-149,68,GOLD,1,TITLE)
	if e.kind=="headbang":
		size=105
		ring(pos,32+107*r,Color(VIOLET,1-r),5)
	if e.kind in ["sweep","reap"]:
		draw_set_transform(pos,0,Vector2(1,.35))
		ring(Vector2.ZERO,40+r*241,Color(PAPER,1-r),8*(1-r))
		draw_set_transform(Vector2.ZERO)
	glow(pos,size*(1-r),Color(col,1-r))
	ring(pos,size*(.2+r*.7),Color(col,1-r),8*(1-r))
	for i in 17:
		var v=Vector2.from_angle(i*2.4+e.x)
		var side=v.orthogonal()*size*.056*(1-r)
		var root=pos+v*r*size*.65
		var tip=root+v*size*(.18+.12*(i%5))*(1-r)
		draw_colored_polygon(PackedVector2Array([root+side,root-side,tip]),Color(PAPER if i%2 else col,1-r))
	if e.age<5:draw_circle(pos,23,PAPER)

func scene(g,debug):
	var t=g.tick
	if get_parent().screen!="play" and focus<0:
		for i in 2:
			var point=Vector2(340+i*1240,FLOOR_Y)
			draw_set_transform(point,0,Vector2(1,.14))
			draw_circle(Vector2.ZERO,209,Color("050912a8"))
			draw_set_transform(Vector2.ZERO)
			var kind=get_parent().pair[i]
			var pose=[0,24,25,1,25,24][int(t/10)%6] if kind!=R.ARI else 42
			if kind==R.NAHU:pose=54
			sprite({"kind":kind,"face":1-2*i,"bio":R.PEOPLE[kind]},pose,point,1.13)
		return
	if focus>=0:
		sprite({"kind":focus,"face":1,"bio":R.PEOPLE[focus]},chosen,Vector2(960,914),zoom)
		return
	for f in g.p:
		var pos=Vector2(f.x,FLOOR_Y-3)
		if f.state=="arrival":pos.x=rider_pos(f,t).x
		draw_set_transform(pos,0,Vector2(1,.13))
		for k in 5:
			draw_circle(Vector2.ZERO,224-k*23,Color(0.015,.025,.062,.26*(1-f.y/600)))
		draw_set_transform(Vector2.ZERO)
	var first=1 if g.p[0].state in ["attack","capture","clinch"] else 0
	for e in fx:
		if e.kind=="overclock":
			overclock_pulse(Vector2(e.x,FLOOR_Y-e.y),e.age/18.0)
	fighter(g.p[first],t)
	fighter(g.p[1-first],t)
	for s in g.shots:
		var pt=Vector2(s.x,FLOOR_Y-s.y)
		if s.move=="riff":wave(pt,s.face,t)
		else:orb(pt,41,t)
	if not g.cage.is_empty():
		var c=g.cage
		var pt=Vector2(c.x,FLOOR_Y-c.y)
		var r=clampf(c.age/18.0,0,1)
		if c.age>54:
			draw_line(pt,pt-Vector2(c.face*179,18),Color("4af6e696"),23)
		orb(pt,55+20*r,t,clampf((c.age-78)/8.0,0,1))
		if c.age>=81:
			var exit_r=(c.age-80)*.16
			sprite(g.p[1-c.id],18 if g.p[1-c.id].kind in [R.ARI,R.NAHU] else 14,pt+Vector2(0,exit_r*126),exit_r,Color(1.3,1.7,1.7,exit_r))
		if c.age<22:
			sprite(g.p[1-c.id],18 if g.p[1-c.id].kind in [R.ARI,R.NAHU] else 14,pt+Vector2(0,(265-c.from)*(1-r)+44*r),1-.84*r,Color(1,1,1,1-smoothstep(18,22,c.age)))
	for e in fx:
		if e.kind!="overclock":impact(e)
	if debug:
		for f in g.p:
			box(g.hurt_box(f),CYAN)
			box(g.attack_box(f),RED)
		for s in g.shots:box(g.shot_box(s),RED)

func box(rect,c):
	if not rect.has_area():return
	rect.position.y+=FLOOR_Y
	draw_rect(rect,Color(c,.18))
	draw_rect(rect,c,false,3)
func _draw():
	scene(get_parent().game,get_parent().debug)
