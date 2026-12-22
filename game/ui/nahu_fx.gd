extends "res://ui/ari_fx.gd"

# Posiciones en las mismas unidades de escenario que las cajas de combate.
func rider_pos(f,t):
	var pos=Vector2(f.x,FLOOR_Y-f.y)
	if f.state=="arrival":
		var u=clampf(f.age/40.0,0,1)
		pos.x+=f.face*(-953*pow(1.0-u,1.54)+75*sin(PI*u))
	elif f.state=="idle":
		pos.y-=1.8*(1.0+cos(t*TAU/30.0))
	return pos

func tyre_marks(pos,dir,t,power):
	if power<=0:return
	# Goma, pequeñas chispas que quedan atrás y humo junto a la rueda trasera.
	for lane in [0,9]:
		draw_line(pos+Vector2(-dir*52,lane-3),pos+Vector2(-dir*425*power,lane+3),Color(INK,.66*power),6,true)
	for i in 18:
		var u=fposmod(t*.056+i*.37,1.0)
		var p=pos+Vector2(-dir*(u*218+18*sin(i*17)),-u*(45+i%5*15))
		draw_circle(p,8+u*31,Color(PAPER,power*.19*(1.0-u)),true,-1,true)
		if i%2==0:
			var src=p+Vector2(0,-9)
			draw_line(src,src-Vector2(dir*34*u,-14*u),Color(LIME if i%4 else GOLD,power*(1.0-u)),3,true)

func bike_light(pos,dir,idx,t,alpha,braking):
	var lamp=pos+Vector2(dir*213,-237)
	if idx==63:lamp=pos+Vector2(dir*194,-243)
	glow(lamp,127,Color(Color("d1fcff"),.55*alpha))
	glow(lamp,44,Color(PAPER,alpha))
	draw_line(lamp-Vector2(72,0),lamp+Vector2(125,0),Color(PAPER,alpha*.68),2,true)
	var tail=pos+Vector2(-dir*202,-300)
	if idx==63:tail=pos+Vector2(-dir*191,-253)
	glow(tail,95 if braking else 47,Color(RED,.84*alpha))
	if braking:
		tyre_marks(pos+Vector2(-dir*170,0),dir,t,alpha)
	else:
		for i in 8:
			var d=fposmod(29*t+87*i,263)
			var end=pos+Vector2(-dir*(126+d),-36-i*45)
			draw_line(end,end-Vector2(dir*(63+8*i),0),Color(LIME if i%3 else PAPER,alpha*.7*(1.0-d/264)),3+i%3,true)

func empty_bike(pos,dir,t,alpha,braking):
	if alpha<=0:return
	var tex=sprites[R.NAHU][60]
	var h=R.PEOPLE[R.NAHU].height*P.H[R.NAHU][60]
	var w=h*tex.get_width()/tex.get_height()
	draw_set_transform(pos,0,Vector2(dir,1))
	draw_texture_rect(tex,Rect2(-w*P.ANCHOR[R.NAHU][60],-h,w,h),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)
	bike_light(pos,dir,60,t,alpha,braking)

func rider_background(f,pos,idx,t):
	var a=f.age
	var dir=f.face
	if f.state=="arrival" and a>=56:
		var u=smoothstep(56,90,a)
		empty_bike(pos-Vector2(dir*(36+168*u),0),dir,a,1-u,true)
	if f.move=="corte":
		if a<R.BIKE_MOUNT:
			var u=smoothstep(4,R.BIKE_MOUNT,a)
			var anchor=pos-Vector2(dir*(1.0-u)*960,0)
			if u>0:empty_bike(anchor,dir,t,u,false)
		elif a>=R.BIKE_JUMP and a<61:
			var u=smoothstep(R.BIKE_JUMP,61,a)
			empty_bike(Vector2(f.bike_x+dir*36*u,FLOOR_Y),dir,t,1-u,true)
	if f.move=="rebaje" and a<=R.REBAJE_TURN+4:
		for i in 6:
			var pt=pos+Vector2(dir*(142+i%3*47),-88-i*61)
			draw_line(pt,pt+Vector2(dir*(55+i*13),0),Color(LIME,.78-a*.04),5-i*.5,true)
	if f.move in ["retorno","kick","air","snap","reap","sweep","upper","pedro","cross"] and f.state=="attack":
		var m=f.book[f.move]
		var d=a-m.start
		if d>=-2 and d<m.active+5:
			var low=f.move in ["sweep","reap","pedro"]
			var origin=pos+Vector2(dir*(m.reach-64),-m.high)
			var fade=1.0-smoothstep(m.active,m.active+5,d)
			draw_set_transform(origin,0,Vector2(dir,1))
			for i in 5:
				var p=Vector2(-i*8,-21+i*12)
				draw_line(p,p+Vector2(-92-i*21,(-54 if low else 31)+i*3),Color(LIME if i%2 else PAPER,fade*.77),5-i*.64,true)
			draw_set_transform(Vector2.ZERO)
	if idx in [44,45,46]:
		draw_set_transform(pos+Vector2(-dir*40,-146),0,Vector2(dir,1))
		var angle=-.86 if idx==44 else -.10 if idx==45 else .39
		for i in 4:
			ring(Vector2.ZERO,395-i*15,Color(LIME if i!=1 else PAPER,.85-i*.102),10-i*2,angle-1.4,1.4)
		draw_set_transform(Vector2.ZERO)

# La curva se completa al bajar el talón. El punto sólo se enciende al conectar.
func question_arc(origin,dir,progress,alpha,scale_factor,dot):
	draw_set_transform(origin,0,Vector2(dir,1)*scale_factor)
	var curve=PackedVector2Array()
	for i in 39:
		var u=progress*i/38.0
		if u<.72:
			var theta=lerpf(-PI+.12,.99,u/.72)
			curve.append(Vector2(cos(theta)*89,sin(theta)*79))
		else:
			curve.append(Vector2(49,66).bezier_interpolate(Vector2(0,91),Vector2(0,98),Vector2(0,134),(u-.72)/.28))
	if progress>.01:
		draw_polyline(curve,Color(INK,alpha*.83),23,true)
		draw_polyline(curve,Color(LIME,alpha),16,true)
		draw_polyline(curve,Color(PAPER,alpha*.86),5,true)
		draw_circle(curve[-1],9,Color(PAPER,alpha),true,-1,true)
	if dot:
		draw_circle(Vector2(0,174),21,Color(INK,alpha))
		draw_circle(Vector2(0,174),16,Color(LIME,alpha))
		draw_circle(Vector2(0,174),8,Color(PAPER,alpha))
	draw_set_transform(Vector2.ZERO)

func rider_detail(f,pos,idx,t):
	var a=f.age
	var dir=f.face
	if idx>=61:
		bike_light(pos,dir,idx,a,1.0,idx in [63,64,65])
	if f.move=="pedro_alto":
		if a<21:
			var knee=pos+Vector2(dir*122,-359)
			glow(knee,92,Color(LIME,.66))
			ring(knee,19+(a-10)*2,LIME,4)
		elif a<=39:
			question_arc(pos+Vector2(dir*216,-517),dir,clampf((a-20)/7.0,0,1),1-smoothstep(31,39,a),.98,f.hit)
	if f.state=="rev" and idx in [49,50]:
		var hand=pos+Vector2(dir*(172 if idx==49 else 197),-418)
		draw_set_transform(hand,0,Vector2(dir,1))
		for i in 3:
			ring(Vector2.ZERO,(48 if idx==49 else 65)+i*20,Color(LIME,.98-i*.21),7-i*2,-2.5+(a%16)*.062,1.8)
		draw_set_transform(Vector2.ZERO)
	if idx in [51,52] or (f.state=="idle" and t%30<12):
		var u=fposmod(a if idx in [51,52] else t,15)/15.0
		var ear=pos+Vector2(-dir*20,-456)
		for j in 2:
			ring(ear,49+u*41+j*14,Color(LIME,.77*(1-u)),4,PI-.69 if dir==1 else -.69,1.38)
	if f.state=="win" and idx==53:
		for sign_x in [-1,1]:
			var hand=pos+Vector2(sign_x*85,-484)
			for i in 3:
				var v=Vector2.from_angle(-2.05+i*.52)
				draw_line(hand+v*32,hand+v*(46+6*sin(a*.19+i)),LIME,5,true)
