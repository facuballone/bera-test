extends RefCounted
const R=preload("res://core/roster.gd")
const Nahu=preload("res://core/nahu.gd")
const LEFT=1
const RIGHT=2
const UP=4
const DOWN=8
const GUARD=16
const ATTACK=32
const SECOND_SPECIAL=1024
const TAUNT=4096
const MIN_X=165.0
const MAX_X=1755.0
const BODY_GAP=208.0
const LIMIT=99*60
const INPUT_WINDOW=8
var p=[]
var wins=[0,0]
var round_no=1
var phase="intro"
var clock=LIMIT
var wait=0
var winner=-1
var stop=0
var tick=0
var shots=[]
var cage={}
var events=[]
var echo={}
var clinch={}
var lineup=[]

func _init(pair=[R.FACU,R.JOACO]):
	lineup=pair.duplicate()
	reset()

func reset(intro=true):
	phase="intro" if intro else "fight"
	clock=LIMIT
	wait=82 if intro else 0
	var arrival=intro and round_no==1 and R.NAHU in lineup
	if arrival:wait+=R.ARRIVAL
	tick=0
	stop=0
	winner=-1
	p.clear()
	shots.clear()
	cage={}
	echo={}
	clinch={}
	events.clear()
	for i in 2:
		var kind=lineup[i]
		var bio=R.PEOPLE[kind]
		p.append({"id":i,"kind":kind,"bio":bio,"book":R.catalog(kind),"hp":bio.health,"energy":60.0,
			"x":560.0+800*i,"y":0.0,"dx":0.0,"dy":0.0,"face":1-2*i,"state":"idle","age":0,
			"move":"","cd":{},"buff":0,"lock":0,"hit":false,"combo":0,"echo_hits":0,"total":0,
			"dash_from":0.0,"dash_to":0.0,
			"retreated":0.0,"holding_kick":false,"ride_length":0.0,"bike_x":0.0,
			"keys":0,"queue":"","ttl":0,"flash":0,"guard":false,"notice":"","notice_time":0,"air_used":false,"fall":"","low_guard":false})
		if arrival and kind==R.NAHU:set_state(p[i],"arrival")

func skip_arrival():
	if phase!="intro" or wait<=82:return
	wait=82
	for f in p:
		if f.state=="arrival":set_state(f,"idle")

func set_state(f,s):
	if f.state!=s:
		f.state=s
		f.age=0

func event(s,x,y,id):
	events.append({"kind":s,"x":x,"y":y,"id":id,"fighter":p[id].kind})

func step(keys):
	events.clear()
	if phase!="fight":
		if phase=="match":
			return
		wait-=1
		for f in p:
			if f.state=="arrival":
				f.age+=1
				if wait<=82:set_state(f,"idle")
			elif f.state=="win" and f.kind==R.NAHU:
				f.age+=1
		if wait<=0:
			if phase=="intro":
				phase="fight"
			elif winner>=0 and wins[winner]>=2:
				phase="match"
			else:
				round_no+=1
				reset()
		return
	for f in p:
		var fresh=keys[f.id] & ~f.keys
		f.keys=keys[f.id]
		if f.kind==R.NAHU and fresh&TAUNT:
			f.queue="rev"
			f.ttl=INPUT_WINDOW
		for k in range(f.bio.moves.size()-1,-1,-1):
			if fresh & (ATTACK<<k):
				f.queue=f.bio.moves[k]
				if f.keys&DOWN and f.y==0 and f.dy==0:
					f.queue=R.LOW_INPUT.get(f.queue,f.queue)
				f.ttl=INPUT_WINDOW
				if f.move=="rebaje" and f.queue=="rebaje":
					f.ttl=maxi(f.ttl,R.REBAJE_TURN-f.age)
				break
		if fresh & UP:
			f.queue="jump"
			f.ttl=INPUT_WINDOW
	if stop>0:
		stop-=1
		return
	tick+=1
	clock-=1
	for f in p:
		process_fighter(f,p[1-f.id])
	separate()
	# Reunir impactos antes de resolverlos permite intercambios simultáneos.
	var contacts=[]
	for f in p:
		var other=p[1-f.id]
		if f.state!="attack" or f.hit:
			continue
		var m=f.book[f.move]
		if f.age<m.start or f.age>=m.start+m.active:
			continue
		if f.move in ["patience","rebaje"]:continue
		if m.speed>0:
			var offset=205.0 if f.move=="riff" else 150.0
			shots.append({"id":f.id,"move":f.move,"x":f.x+f.face*offset,"y":m.high,"face":f.face,"dist":offset})
			f.hit=true
			event(f.move,f.x+f.face*offset,m.high if f.move=="riff" else 450,f.id)
		elif m.reach==0:
			f.buff=m.duration
			f.hit=true
			event(f.move,f.x,300,f.id)
		elif f.move=="headbang" and (other.y>0 or other.dy!=0 or low_profile(other)):
			continue
		elif overlaps_fighter(attack_box(f),other):
			# Un intercambio puede cambiar el estado del atacante antes de resolver su contacto.
			var height=Nahu.boot_height(f) if f.move in R.OVERHEADS else m.high
			contacts.append([f.id,f.move,f.face,height])
			f.hit=true
	for s in shots.duplicate():
		var m=p[s.id].book[s.move]
		var travel=minf(m.speed,m.reach-s.dist)
		s.x+=s.face*travel
		s.dist+=travel
		if s.move=="ball":s.y=lerpf(450.0,m.high,smoothstep(225,425,s.dist))
		var other=p[1-s.id]
		if overlaps_fighter(shot_box(s),other):
			contacts.append([s.id,s.move,s.face,m.high])
			shots.erase(s)
		elif s.dist>=m.reach or s.x<0 or s.x>1920:
			shots.erase(s)
	for c in contacts:
		if c[1] not in ["ball","headbang"]:
			resolve(p[c[0]],p[1-c[0]],c[1],c[2],false,c[3])
	# Primero los impactos, luego el agarre. Un ataque activo puede cortar la entrada.
	for c in contacts:
		if c[1] in ["ball","headbang"] and p[c[0]].lock==0 and p[c[0]].hp>0 and cage.is_empty() and clinch.is_empty():
			resolve(p[c[0]],p[1-c[0]],c[1],c[2])
	if not cage.is_empty():
		capture_tick()
	if not clinch.is_empty():
		headbang_tick()
	if not echo.is_empty() and tick==echo.due:
		resolve_echo()
	if clock<=0 or p[0].hp<=0 or p[1].hp<=0:
		finish()

func process_fighter(f,other):
	f.age+=1
	f.flash=maxi(0,f.flash-1)
	f.notice_time=maxi(0,f.notice_time-1)
	f.buff=maxi(0,f.buff-1)
	f.energy=minf(100,f.energy+0.065)
	for key in f.cd:
		f.cd[key]=maxi(0,f.cd[key]-1)
	if f.ttl<=0:
		f.queue=""
	f.ttl-=1
	if f.state in ["caught","capture","clinch","held"]:
		return
	if f.state=="rev":
		if f.age<R.REV_TICKS:return
		set_state(f,"idle")
	if (f.y>0 or f.dy!=0) and f.move!="corte":
		f.y=maxf(0,f.y+f.dy)
		f.dy-=1.12
		if f.y==0:
			f.dy=0.0
			f.air_used=false
			if f.lock==0:
				set_state(f,"land")
				f.lock=4
				f.move=""
				f.dx=0.0
	f.x=clampf(f.x+f.dx,MIN_X,MAX_X)
	if f.y==0 or f.lock>0:
		f.dx*=0.84
	if f.lock>0:
		f.lock-=1
		if f.lock>0 or f.y>0:
			return
		set_state(f,"idle")
	if f.state=="attack":
		if f.kind==R.NAHU and Nahu.attack_step(self,f,other):return
		var m=f.book[f.move]
		if f.move=="dash" and f.age>=R.DASH_OUT and f.age<=R.DASH_IN:
			glitch_step(f,other)
		var routes=R.CHAINS
		if f.kind==R.NAHU:routes=R.NAHU_CHAINS
		if f.kind==R.ARI:
			routes=R.ARI_CHAINS
			# Ari se planta al golpear. No puede cruzar al rival con la zancada.
			if f.age<=m.start and f.move in R.ARI_STEP:
				var stride=R.ARI_STEP[f.move]*(smoothstep(0,m.start,f.age)-smoothstep(0,m.start,f.age-1))
				var room=maxf(0,(other.x-f.x)*f.face-BODY_GAP)
				f.x=clampf(f.x+f.face*minf(stride,room),MIN_X,MAX_X)
		var cancel=f.hit and f.age>=m.start+1 and f.age<=m.start+m.active+6 and f.queue in routes.get(f.move,[])
		if f.move=="dash" and other.state!="hurt":
			cancel=false
		if cancel and start(f,f.queue):
			return
		if f.age<m.start+m.active+m.end:
			return
		f.move=""
		set_state(f,"idle")
	if f.y==0:
		f.face=1 if other.x>f.x else -1
	var axis=int(bool(f.keys&RIGHT))-int(bool(f.keys&LEFT))
	f.guard=bool(f.keys&GUARD) and f.y==0
	f.low_guard=f.guard and bool(f.keys&DOWN)
	if f.guard:
		set_state(f,"guard")
		return
	if f.queue=="jump" and f.y==0:
		f.dy=f.bio.jump
		f.dx=axis*f.bio.speed*1.06
		f.queue=""
		set_state(f,"jump")
		event("dust",f.x,0,f.id)
		return
	if f.queue!="" and f.queue!="jump":
		if f.queue=="rev" and f.y==0:
			f.queue=""
			set_state(f,"rev")
			return
		if f.y>0 and not f.air_used and f.queue in ["jab","cross","kick","snap"]:
			f.air_used=true
			start(f,"air")
			return
		if f.y==0 and start(f,f.queue):
			return
	if f.y>0:
		set_state(f,"jump")
	elif f.keys&DOWN:
		set_state(f,"low")
	elif axis:
		set_state(f,"walk" if axis==f.face else "back")
		var speed=f.bio.speed*(1.0 if axis==f.face else 0.76)
		if f.kind==R.ARI and f.state=="walk":
			speed=lerpf(speed,13.6,smoothstep(3,9,f.age))
			if f.age==7:event("dust",f.x,0,f.id)
		f.x=clampf(f.x+axis*speed,MIN_X,MAX_X)
	else:
		set_state(f,"idle")

func start(f,key):
	var m=f.book[key]
	if f.cd.get(key,0)>0 or f.energy<m.cost or (key in ["overclock","drink"] and f.buff>0):
		f.notice="RECARGANDO" if f.cd.get(key,0)>0 else "FALTA ENERGÍA"
		f.notice_time=36
		return false
	f.queue=""
	f.move=key
	if key=="rebaje":
		f.retreated=0.0
		f.dx=0
	if key=="pedro":f.holding_kick=bool(f.keys&SECOND_SPECIAL)
	if key=="corte":
		f.ride_length=0.0
		f.dx=0
	f.hit=false
	f.guard=false
	f.energy-=m.cost
	f.cd[key]=m.cool
	set_state(f,"attack")
	f.age=0
	return true

func phasing(f):
	return f.state=="attack" and f.move=="dash" and f.age>=R.DASH_OUT and f.age<R.DASH_IN

func glitch_step(f,other):
	# Fijar el destino al desaparecer. Un salto o un cambio de dirección puede esquivarlo.
	if f.age==R.DASH_OUT:
		f.dx=0.0
		f.dash_from=f.x
		var dir=1 if other.x>f.x else -1
		if absf(other.x-f.x)>R.DASH_RANGE:
			f.dash_to=f.x+dir*R.DASH_SHORT
		else:
			var behind=other.x+dir*BODY_GAP
			var side=dir if behind>=MIN_X and behind<=MAX_X else -dir
			f.dash_to=clampf(other.x+side*R.DASH_GAP,MIN_X,MAX_X)
	var progress=float(f.age-R.DASH_OUT)/(R.DASH_IN-R.DASH_OUT)
	f.x=lerpf(f.dash_from,f.dash_to,smoothstep(0,1,progress))
	if f.age==R.DASH_IN:
		f.face=1 if other.x>f.x else -1

func separate():
	if not cage.is_empty() or not clinch.is_empty() or phasing(p[0]) or phasing(p[1]) or absf(p[0].y-p[1].y)>288:
		return
	var a=p[0] if p[0].x<p[1].x else p[1]
	var b=p[1-a.id]
	var diff=BODY_GAP-(b.x-a.x)
	if diff>0:
		a.x=clampf(a.x-diff/2,MIN_X,MAX_X-BODY_GAP)
		b.x=minf(MAX_X,a.x+BODY_GAP)

func counter_ready(f):
	if f.move!="patience" or f.state!="attack":return false
	var m=f.book.patience
	return f.age>=m.start and f.age<m.start+m.active

func low_profile(f):
	if f.state in ["low","land"]:return true
	if f.state in ["block","guard"]:return f.low_guard
	if f.state!="attack":return false
	return f.move in R.SWEEPS or (f.move=="upper" and f.age<f.book.upper.start-3)

func hurt_box(f):
	if f.state in ["caught","down","ko","held","clinch"] or phasing(f):
		return Rect2()
	var w=R.WIDTH[f.kind]
	var high=f.bio.height*(0.59 if low_profile(f) else 0.96)
	if f.y>0: high*=0.68 if f.y>300 else 0.85
	return Rect2(f.x-w,-f.y-high,w*2,high)

func attack_box(f):
	if f.state!="attack":
		return Rect2()
	var m=f.book[f.move]
	if f.age<m.start or f.age>=m.start+m.active or m.speed or not m.reach:
		return Rect2()
	var x=f.x if f.face==1 else f.x-m.reach
	if f.move in R.OVERHEADS:
		return Rect2(x,-f.y-Nahu.boot_height(f)-65,m.reach,130)
	if f.move=="upper":
		var rise=clampf((f.age-m.start)/float(m.active-1),0,1)
		return Rect2(x,-f.y-m.high-80-135*rise,m.reach,251)
	return Rect2(x,-f.y-m.high-55,m.reach,110)

func shot_box(s):
	if s.move=="riff":return Rect2(s.x-38,-s.y-116,76,232)
	return Rect2(s.x-39,-s.y-39,78,78)

func overlaps_fighter(area,f):
	var hurt=hurt_box(f)
	return hurt.has_area() and area.intersects(hurt)

func resolve(a,b,key,dir,released=false,contact_height=-1):
	var m=a.book[key]
	var h=contact_height if contact_height>=0 else m.high
	if key=="headbang":
		begin_headbang(a,b,dir)
		return
	if not released and b.state=="capture":
		cancel_capture()
	if counter_ready(b) and key in R.COUNTERABLE and b.face==-dir:
		# Se frena el golpe recibido y el hombrazo debe conectar con su propia caja.
		a.move=""
		a.queue=""
		a.dx=0.0
		a.dy=0.0
		a.lock=b.book.shoulder.start+3
		set_state(a,"recoil")
		start(b,"shoulder")
		b.notice="¡BASTA!"
		b.notice_time=35
		stop=7
		event("counter",b.x-dir*105,370,b.id)
		return
	var guards_height=(key not in R.LOW_HITS or b.low_guard) and (key not in R.OVERHEADS or not b.low_guard)
	if not released and b.state in ["guard","block"] and b.face==-dir and guards_height:
		b.lock=9 if m.damage<80 else 14
		b.dx=dir*6
		set_state(b,"block")
		b.energy=minf(100,b.energy+5)
		event("block",b.x-dir*110,a.y+h if key in R.OVERHEADS else h,a.id)
		stop=maxi(stop,4)
		return
	if key=="ball" and not released:
		cage={"id":a.id,"age":0,"face":dir,"origin":b.x,"x":b.x,"y":265.0,"from":b.y}
		shots.clear()
		for f in p:
			f.move=""
			f.queue=""
			f.lock=0
			f.dy=0.0
			f.dx=0.0
			f.y=0.0
		set_state(a,"capture")
		set_state(b,"caught")
		event("catch",b.x,265,a.id)
		return
	var continuing=b.state=="hurt" and b.lock>0
	a.combo=a.combo+1 if continuing else 1
	if not continuing:
		a.total=0
		a.echo_hits=0
	var scale=maxf(0.55,1-0.12*(a.combo-1))
	var damage=roundi(m.damage*scale*(R.DRINK_ARMOR if b.kind==R.JOACO and b.buff else 1.0))
	if a.kind==R.FACU and a.buff>0:
		# El intervalo mínimo entre golpes supera ECHO_DELAY, incluso al cancelar.
		echo={"id":a.id,"due":tick+R.ECHO_DELAY,"damage":roundi(damage*R.ECHO_SCALE),
			"move":key,"age":a.age,"x":a.x,"y":a.y,"face":dir,"high":m.high}
	b.hp=maxi(0,b.hp-damage)
	a.total+=damage
	a.energy=minf(100,a.energy+(8 if m.cost==0 and key not in ["shoulder","retorno","pedro_alto"] else 0))
	b.energy=minf(100,b.energy+damage*0.085)
	b.move=""
	b.queue=""
	b.guard=false
	b.dx=dir*m.push
	b.flash=5
	set_state(b,"hurt")
	b.lock=m.stun
	if key in R.SWEEPS or key in ["upper","shoulder","kick","ball","magnet","salame","corte","retorno","pedro_alto"] or b.y>0:
		set_state(b,"down")
		b.fall=key
		b.dy=14.0
		b.lock=44
		if key in R.SWEEPS:
			b.dy=6.5
			b.lock=m.stun
		elif key=="corte":
			b.dy=sqrt(2.24*maxf(0,166-b.y))
			b.lock=m.stun
		elif key in ["retorno","pedro_alto"]:
			b.dy=4.0 if b.y>280 else 11.5
			b.lock=38
		elif key=="salame":
			b.dy=sqrt(2.24*maxf(0,262-b.y))
			b.lock=m.stun
		elif key=="upper":
			# El gancho lanza al rival sin sacarlo por el borde superior.
			b.dy=sqrt(2.24*maxf(0,318-b.y))
			b.lock=ceili(b.dy/1.12)+38
		elif b.y>290:
			b.dy=3.0
	b.age=0
	var effect="heavy" if m.damage>=85 else "hit"
	if key in ["magnet","dash","ball","upper","shoulder","sweep","reap","salame"]:effect=key
	if key=="riff":effect="wave_hit"
	if key in ["retorno","pedro","pedro_alto","corte"]:effect=key
	event(effect,b.x-dir*70,clampf((0 if key=="riff" else a.y)+h,b.y+65,b.y+470),a.id)
	stop=8 if m.damage>=85 else 5

func begin_headbang(a,b,dir):
	# La guardia alta deja los hombros al alcance. El agachado y el salto eluden el agarre.
	var continuing=b.state=="hurt" and b.lock>0
	if not continuing:
		a.combo=0
		a.total=0
	var scale=maxf(.55,1-.12*a.combo)
	clinch={"id":a.id,"age":0,"face":dir,"scale":scale}
	shots.clear()
	for f in p:
		f.move=""
		f.queue=""
		f.lock=0
		f.dx=0.0
		f.guard=false
		f.low_guard=false
	b.face=-dir
	a.x=clampf(a.x,MIN_X+(BODY_GAP if dir<0 else 0.0),MAX_X-(BODY_GAP if dir>0 else 0.0))
	b.x=a.x+dir*BODY_GAP
	set_state(a,"clinch")
	set_state(b,"held")
	event("grab",a.x+dir*126,385,a.id)

func headbang_tick():
	var a=p[clinch.id]
	var b=p[1-a.id]
	var dir=clinch.face
	var m=a.book.headbang
	if clinch.age==m.duration:
		# Conservar el último contacto durante la pausa antes de separar los cuerpos.
		clinch={}
		set_state(a,"land")
		a.lock=13
		b.dx=dir*m.push
		b.dy=10.0
		b.fall="headbang"
		b.lock=m.stun
		set_state(b,"down")
		return
	clinch.age+=1
	var beat=R.HEAD_BEATS.find(clinch.age)
	if beat<0:return
	var armor=R.DRINK_ARMOR if b.kind==R.JOACO and b.buff else 1.0
	var damage=roundi(m.damage*R.HEAD_WEIGHTS[beat]*clinch.scale*armor)
	a.combo+=1
	a.total+=damage
	b.hp=maxi(0,b.hp-damage)
	b.energy=minf(100,b.energy+damage*.085)
	b.flash=4
	b.age=0
	event("headbang",a.x+dir*139,397,a.id)
	stop=8 if clinch.age==m.duration else 5

func resolve_echo():
	# Segundo contacto confirmado. No vuelve a empujar, inmovilizar ni dar energía a Facu.
	var a=p[echo.id]
	var b=p[1-a.id]
	b.hp=maxi(0,b.hp-echo.damage)
	b.energy=minf(100,b.energy+echo.damage*0.085)
	b.flash=4
	a.total+=echo.damage
	a.echo_hits+=1
	event("echo",b.x-echo.face*56,clampf(echo.y+echo.high,b.y+65,b.y+470),a.id)
	events.back().pose=echo
	stop=maxi(stop,3)
	echo={}

func capture_tick():
	var c=cage
	c.age+=1
	var a=p[c.id]
	var b=p[1-a.id]
	var t=c.age
	var target=clampf(a.x+c.face*304,MIN_X,MAX_X)
	if t<=40:
		var r=smoothstep(12,40,t)
		c.x=lerpf(c.origin,target,r)
		c.y=lerpf(265,249,r)+sin(r*PI)*85
	elif t<=54:
		c.y=249+sin((t-40)*PI/14)*36
	else:
		var r=clampf((t-54)/float(a.book.ball.duration-54),0,1)
		c.x=lerpf(target,clampf(target+c.face*610,MIN_X,MAX_X),r)
		c.y=249+sin(PI*r)*220
		if t==55:
			event("heavy",target,249,a.id)
	b.x=c.x
	if t>=a.book.ball.duration:
		var dir=c.face
		cancel_capture()
		resolve(a,b,"ball",dir,true)
		b.y=120
		b.lock=48
		a.lock=12
		set_state(a,"land")

func cancel_capture():
	if cage.is_empty():
		return
	cage={}
	for f in p:
		set_state(f,"idle")
		f.queue=""
		f.keys=0
		f.air_used=false
		f.y=0.0
		f.dy=0.0
		f.dx=0.0
		f.lock=0
	separate()

func finish():
	clinch={}
	cancel_capture()
	var gap=p[0].hp*p[1].bio.health-p[1].hp*p[0].bio.health
	winner=-1 if gap==0 else 0 if gap>0 else 1
	if winner>=0:
		wins[winner]+=1
	phase="over"
	wait=130
	shots.clear()
	echo={}
	stop=0
	for f in p:
		f.buff=0
		f.cd.clear()
		f.lock=0
		f.move=""
		f.flash=0
		f.notice_time=0
		f.combo=0
		f.echo_hits=0
		f.total=0
		f.guard=false
		f.hit=false
		f.air_used=false
		f.fall=""
		f.low_guard=false
		f.keys=0
		f.ttl=0
		f.queue=""
		f.y=0.0
		f.dx=0.0
		f.dy=0.0
		set_state(f,"win" if f.id==winner else "ko" if winner>=0 else "idle")
