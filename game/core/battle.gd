extends RefCounted
const R=preload("res://core/roster.gd")
const LEFT=1
const RIGHT=2
const UP=4
const DOWN=8
const GUARD=16
const ATTACK=32
const MIN_X=165.0
const MAX_X=1755.0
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
var break_error=true

func _init():
	reset()

func reset(intro=true):
	phase="intro" if intro else "fight"
	clock=LIMIT
	wait=82 if intro else 0
	tick=0
	stop=0
	winner=-1
	p.clear()
	shots.clear()
	cage={}
	events.clear()
	for i in 2:
		var bio=R.PEOPLE[i]
		p.append({"id":i,"bio":bio,"book":R.catalog(i),"hp":bio.health,"energy":60.0,
			"x":560.0+800*i,"y":0.0,"dx":0.0,"dy":0.0,"face":1-2*i,"state":"idle","age":0,
			"move":"","cd":{},"buff":0,"immune":0,"lock":0,"hit":false,"combo":0,"total":0,
			"keys":0,"queue":"","ttl":0,"flash":0,"guard":false,"notice":"","notice_time":0,"air_used":false,"fall":"","low_guard":false})

func set_state(f,s):
	if f.state!=s:
		f.state=s
		f.age=0

func event(s,x,y,id):
	events.append({"kind":s,"x":x,"y":y,"id":id})

func step(keys):
	events.clear()
	if phase!="fight":
		if phase=="match":
			return
		wait-=1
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
		for k in range(f.bio.moves.size()-1,-1,-1):
			if fresh & (ATTACK<<k):
				f.queue=f.bio.moves[k]
				if f.keys&DOWN and f.y==0 and f.dy==0:
					f.queue=R.LOW_INPUT.get(f.queue,f.queue)
				f.ttl=INPUT_WINDOW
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
		if f.move=="patience":continue
		if m.speed>0:
			shots.append({"id":f.id,"move":f.move,"x":f.x+f.face*150,"y":m.high,"face":f.face,"dist":150.0})
			f.hit=true
			event(f.move,f.x+f.face*225,450,f.id)
		elif m.reach==0:
			f.buff=m.duration
			f.hit=true
			event("power",f.x,300,f.id)
		elif attack_box(f).intersects(hurt_box(other)) and can_hit(other,f.move):
			contacts.append([f.id,f.move,f.face])
			f.hit=true
	for s in shots.duplicate():
		var m=p[s.id].book[s.move]
		var travel=minf(m.speed,m.reach-s.dist)
		s.x+=s.face*travel
		s.dist+=travel
		s.y=lerpf(450.0,m.high,smoothstep(225,425,s.dist))
		var other=p[1-s.id]
		if shot_box(s).intersects(hurt_box(other)) and can_hit(other,s.move):
			contacts.append([s.id,s.move,s.face])
			shots.erase(s)
		elif s.dist>=m.reach or s.x<0 or s.x>1920:
			shots.erase(s)
	for c in contacts:
		if c[1]!="ball":
			resolve(p[c[0]],p[1-c[0]],c[1],c[2])
	for c in contacts:
		if c[1]=="ball" and p[c[0]].lock==0 and p[c[0]].hp>0:
			resolve(p[c[0]],p[1-c[0]],"ball",c[2])
	if not cage.is_empty():
		capture_tick()
	if clock<=0 or p[0].hp<=0 or p[1].hp<=0:
		finish()

func process_fighter(f,other):
	f.age+=1
	f.flash=maxi(0,f.flash-1)
	f.notice_time=maxi(0,f.notice_time-1)
	f.buff=maxi(0,f.buff-1)
	f.immune=maxi(0,f.immune-1)
	f.energy=minf(100,f.energy+0.065)
	for key in f.cd:
		f.cd[key]=maxi(0,f.cd[key]-1)
	if f.ttl<=0:
		f.queue=""
	f.ttl-=1
	if f.state in ["caught","capture"]:
		return
	if f.y>0 or f.dy!=0:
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
		var m=f.book[f.move]
		var cancel=f.hit and f.age>=m.start+1 and f.age<=m.start+m.active+6 and f.queue in R.CHAINS.get(f.move,[])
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
		f.x=clampf(f.x+axis*f.bio.speed*(1.0 if axis==f.face else 0.76),MIN_X,MAX_X)
	else:
		set_state(f,"idle")

func start(f,key):
	var m=f.book[key]
	if f.cd.get(key,0)>0 or f.energy<m.cost or (key in ["boost","drink"] and f.buff>0):
		f.notice="RECARGANDO" if f.cd.get(key,0)>0 else "FALTA ENERGÍA"
		f.notice_time=36
		return false
	f.queue=""
	f.move=key
	f.hit=false
	f.guard=false
	f.energy-=m.cost
	f.cd[key]=m.cool
	set_state(f,"attack")
	f.age=0
	return true

func separate():
	if not cage.is_empty() or absf(p[0].y-p[1].y)>288:
		return
	var a=p[0] if p[0].x<p[1].x else p[1]
	var b=p[1-a.id]
	var diff=208-(b.x-a.x)
	if diff>0:
		a.x=clampf(a.x-diff/2,MIN_X,MAX_X-208)
		b.x=minf(MAX_X,a.x+208)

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
	if f.state in ["caught","down","ko"]:
		return Rect2()
	var w=82+f.id*20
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
	if f.move=="upper":
		var rise=clampf((f.age-m.start)/float(m.active-1),0,1)
		return Rect2(x,-f.y-m.high-80-135*rise,m.reach,251)
	return Rect2(x,-f.y-m.high-55,m.reach,110)

func shot_box(s):
	return Rect2(s.x-39,-s.y-39,78,78)

func can_hit(f,key):
	return f.state not in ["caught","down","ko"] and not (key=="error" and f.immune>0)

func resolve(a,b,key,dir,released=false):
	var m=a.book[key]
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
	if not released and b.state in ["guard","block"] and b.face==-dir and (key not in R.SWEEPS or b.low_guard):
		b.lock=9 if m.damage<80 else 14
		b.dx=dir*6
		set_state(b,"block")
		b.energy=minf(100,b.energy+5)
		event("block",b.x-dir*110,m.high,a.id)
		stop=maxi(stop,4)
		return
	if key=="ball" and not released:
		cage={"age":0,"face":dir,"origin":b.x,"x":b.x,"y":265.0,"from":b.y}
		for f in p:
			f.move=""
			f.queue=""
			f.lock=0
			f.dy=0.0
			f.dx=0.0
			f.y=0.0
		set_state(a,"capture")
		set_state(b,"caught")
		event("catch",b.x,265,1)
		return
	var continuing=b.state in ["hurt","error"] and b.lock>0
	a.combo=a.combo+1 if continuing else 1
	if not continuing:
		a.total=0
	var scale=maxf(0.55,1-0.12*(a.combo-1))
	var damage=roundi(m.damage*scale*(R.POWER if a.id==0 and a.buff else 1.0)*(R.ARMOR[b.id] if b.buff else 1.0))
	b.hp=maxi(0,b.hp-damage)
	a.total+=damage
	a.energy=minf(100,a.energy+(8 if m.cost==0 and key!="shoulder" else 0))
	b.energy=minf(100,b.energy+damage*0.085)
	b.move=""
	b.queue=""
	b.guard=false
	b.dx=dir*m.push
	b.flash=5
	if key=="error":
		set_state(b,"error")
		b.immune=m.duration+240
		b.lock=m.duration
		b.y=0.0
		b.dy=0.0
	elif break_error or b.state!="error":
		set_state(b,"hurt")
		b.lock=m.stun
		if key in R.SWEEPS or key in ["upper","shoulder","kick","ball"] or b.y>0:
			set_state(b,"down")
			b.fall=key
			b.dy=14.0
			b.lock=44
			if key in R.SWEEPS:
				b.dy=6.5
				b.lock=m.stun
			elif key=="upper":
				# El gancho lanza al rival sin sacarlo por el borde superior.
				b.dy=sqrt(2.24*maxf(0,318-b.y))
				b.lock=ceili(b.dy/1.12)+38
			elif b.y>290:
				b.dy=3.0
	b.age=0
	event(key if key in ["error","ball","upper","shoulder","sweep","reap"] else "heavy" if m.damage>=85 else "hit",b.x-dir*70,clampf(a.y+m.high,b.y+65,b.y+470),a.id)
	stop=8 if m.damage>=85 else 5

func capture_tick():
	var c=cage
	c.age+=1
	var a=p[1]
	var b=p[0]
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
			event("heavy",target,249,1)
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
	cancel_capture()
	var gap=p[0].hp*p[1].bio.health-p[1].hp*p[0].bio.health
	winner=-1 if gap==0 else 0 if gap>0 else 1
	if winner>=0:
		wins[winner]+=1
	phase="over"
	wait=130
	shots.clear()
	stop=0
	for f in p:
		f.buff=0
		f.cd.clear()
		f.lock=0
		f.immune=0
		f.move=""
		f.flash=0
		f.notice_time=0
		f.combo=0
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
