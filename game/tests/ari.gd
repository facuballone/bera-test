extends SceneTree

const B=preload("res://core/battle.gd")
const R=preload("res://core/roster.gd")
const P=preload("res://ui/poses.gd")
const RIFF=512
const GRAB=1024
const SALAME=2048
var checks=0
var fails=0
var g
var a
var b
var pair
var slot
var side

func check(ok,msg):
	checks+=1
	if not ok:
		fails+=1
		print("FAIL ",msg," ",pair," dir ",side," tick ",g.tick," ",a.state," ",b.state)

func setup(d=265):
	g=B.new(pair)
	g.reset(false)
	a=g.p[slot]
	b=g.p[1-slot]
	a.x=960-side*d*.5
	b.x=960+side*d*.5
	a.face=side
	b.face=-side
	a.energy=100.0
	b.energy=100.0

func play(n,x=0,y=0):
	for i in n:
		g.step([x,y] if not slot else [y,x])

func basic():
	setup()
	check(a.kind==2 and b.kind==pair[1-slot] and a.bio.height==576,"roster")
	var forward=B.RIGHT if side>0 else B.LEFT
	setup(880)
	var origin=a.x
	play(20,forward)
	check((a.x-origin)*side>a.bio.speed*20 and a.state=="walk","run")
	setup(880)
	origin=a.x
	play(20,3-forward)
	check((origin-a.x)*side<a.bio.speed*20 and a.state=="back","retreat")
	for bits in [32,64,128,256,72,136,264]:
		setup()
		var start=a.x
		play(1,bits)
		var key=a.move
		var m=a.book[key]
		play(m.start)
		check(b.hp==b.bio.health-m.damage and a.hit,"hit "+key)
		if key in R.ARI_STEP:
			check((a.x-start)*side>0 and (b.x-a.x)*side>=B.BODY_GAP,"step "+key)
		play(95)
		check(a.state=="idle" and b.state=="idle","exit "+key)
	setup(260)
	play(1,B.UP)
	play(4)
	play(10,64)
	check(a.move=="air" and b.hp<b.bio.health and P.index(a,g.tick)==16,"dropkick")
	for bits in [RIFF,GRAB,SALAME]:
		setup()
		var key=a.bio.moves[[RIFF,GRAB,SALAME].find(bits)+4]
		var m=a.book[key]
		a.energy=m.cost-1.0
		play(1,bits)
		check(a.move=="" and a.cd.is_empty() and a.notice_time>0,"energy "+key)
		setup()
		play(1,bits)
		check(a.energy==100-m.cost and a.cd[key]==m.cool and a.move==key,"cost "+key)
		play(128)
		play(1,bits)
		check(a.cd[key]>0 and a.move=="","cooldown "+key)
		setup(225)
		play(1,bits,32)
		play(80)
		check(a.hp<a.bio.health and b.hp==b.bio.health and a.cd[key]>0,"interrupt "+key)

func riff():
	for guard in [0,16,24]:
		setup(752)
		var m=a.book.riff
		play(m.start,RIFF,guard)
		check(g.shots.is_empty() and P.index(a,g.tick)==31,"prepare riff")
		play(1,0,guard)
		check(g.shots.size()==1 and g.shots[0].face==side and P.index(a,g.tick)==32,"release riff")
		play(76,0,guard)
		check(b.hp==b.bio.health-(0 if guard else m.damage) and g.shots.is_empty(),"wave hit/block")
	setup(808)
	play(16,RIFF)
	play(72,0,B.UP)
	check(b.hp==b.bio.health,"jump wave")
	setup(1412)
	play(98,RIFF)
	check(b.hp==b.bio.health and g.shots.is_empty(),"wave range")
	setup(994)
	play(25,RIFF)
	g.clock=1
	play(1)
	check(g.shots.is_empty(),"timeout wave")

func headbang():
	for guard in [0,16,24,B.DOWN,B.UP]:
		setup(272)
		var m=a.book.headbang
		play(m.start+1,GRAB,guard)
		if guard in [24,B.DOWN,B.UP]:
			play(81,0,guard)
			check(g.clinch.is_empty() and b.hp==b.bio.health,"duck or jump")
			continue
		check(a.state=="clinch" and b.state=="held" and b.hp==b.bio.health,"grab beats high guard")
		var hits=[]
		for i in 64:
			var before=b.hp
			play(1,0,32)
			if b.hp<before:hits.append(before-b.hp)
		check(hits==[36,36,72] and a.combo==3 and a.total==m.damage and a.hp==a.bio.health,"three beats")
		play(64)
		check(g.clinch.is_empty() and a.state=="idle" and b.state=="idle","release")
	setup(431)
	play(58,GRAB)
	check(b.hp==b.bio.health and g.clinch.is_empty(),"whiff")
	setup(240)
	play(18,GRAB)
	g.clock=1
	play(1)
	check(g.phase=="over" and g.clinch.is_empty() and b.state!="held","timeout clinch")
	setup(240)
	play(18,GRAB)
	g.reset(false)
	check(g.clinch.is_empty() and g.p[slot].kind==2 and g.p[1-slot].state=="idle","restart")
	setup(240)
	b.hp=40
	play(66,GRAB)
	check(g.phase=="over" and g.winner==slot and g.clinch.is_empty() and b.hp==0,"KO second beat")
	setup(217)
	b.x=B.MAX_X if side>0 else B.MIN_X
	a.x=b.x-side*217
	play(120,GRAB)
	check(b.x>=B.MIN_X and b.x<=B.MAX_X and a.state=="idle" and b.state=="idle" and b.hp==b.bio.health-144,"corner")

func salamazo():
	for guard in [0,16,24]:
		setup(527)
		var m=a.book.salame
		var origin=b.x
		play(m.start,SALAME,guard)
		check(b.hp==b.bio.health and P.index(a,g.tick)==38,"windup")
		play(1,0,guard)
		check(P.index(a,g.tick)==39 and b.hp==b.bio.health-(0 if guard else m.damage),"swing")
		var height=0.0
		for i in 90:
			play(1)
			height=maxf(height,b.y)
		check((height==0 if guard else height>242 and (b.x-origin)*side>255) and b.state=="idle","salame launch or block")
	setup(677)
	play(88,SALAME)
	check(b.hp==b.bio.health,"whiff salame")

func route(buttons):
	setup(267)
	for key in buttons:
		play(1,key)
		for k in 60:
			if a.state=="clinch" or (a.state=="attack" and a.hit and not g.stop):break
			play(1)
		check(a.hit,"connect chain "+str(key))
	play(80)
	var expected=buttons.size()+2 if buttons.back()==GRAB else buttons.size()
	check(a.combo==expected and a.total==b.bio.health-b.hp,"combo "+str(buttons))

func crossover():
	setup(240)
	if b.kind==R.FACU:
		play(50,0,2048)
		play(26,0,32)
		check(b.echo_hits==1 and a.hp==a.bio.health-56,"Facu echo")
		setup(533)
		play(32,0,1024)
		check(b.face==side and a.hp==a.bio.health-b.book.dash.damage,"Facu dash")
	else:
		play(84,32,2048)
		check(b.hp==b.bio.health and a.hp==a.bio.health-120,"Joaco patience")
		setup()
		play(59,0,1024)
		play(30,SALAME)
		check(b.hp==b.bio.health-roundi(a.book.salame.damage*.6),"Joaco drink")
		setup(600)
		play(166,0,512)
		check(g.cage.is_empty() and a.hp==a.bio.health-160,"Joaco ball")

func _init():
	for opponent in [R.FACU,R.JOACO]:
		for s in 2:
			slot=s
			pair=[R.ARI,opponent] if not slot else [opponent,R.ARI]
			for dir in [-1,1]:
				side=dir
				basic()
				riff()
				headbang()
				salamazo()
				route([32,128,GRAB])
				route([32,128,64,SALAME])
				crossover()
	for i in R.PEOPLE.size():
		check(P.H[i].size()==P.ANCHOR[i].size(),"anchor count")
		for j in P.H[i].size():
			check(ResourceLoader.exists("res://art/%d_%d.png"%[i,j]),"pose")
	print("Ari checks=",checks," failures=",fails)
	quit(1 if fails else 0)
