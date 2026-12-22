extends SceneTree

const B=preload("res://core/battle.gd")
const R=preload("res://core/roster.gd")
const Q=512
const E=1024
const ULT=2048
var g
var a
var b
var slot
var side
var pair
var checks=0
var failures=0

func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",label," ",pair," facing ",side," tick ",g.tick," ",a.move," ",a.age," ",b.state," life ",b.hp," distance ",absf(a.x-b.x))

func setup(d=285):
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

func play(n,bits=0,opponent=0):
	for i in n:g.step([bits,opponent] if slot==0 else [opponent,bits])

func rebaje():
	setup(333)
	var start=a.x
	var m=a.book.rebaje
	play(12,Q)
	check(a.move=="rebaje" and is_equal_approx((start-a.x)*side,R.REBAJE_BACK),"escape")
	check(g.attack_box(a)==Rect2() and g.hurt_box(a).has_area(),"no attack or immunity")
	play(56,Q)
	check(a.state=="idle" and b.hp==b.bio.health and a.buff==0,"hold only backs away")
	for delay in [2,10,17,25,26]:
		setup(332)
		play(1,Q)
		play(delay-1)
		play(1,Q)
		play(49)
		var yes=delay<=R.REBAJE_LAST
		check(b.hp==b.bio.health-(a.book.retorno.damage if yes else 0),"return at "+str(delay))
		check(a.cd.rebaje>0 and absf(a.energy-(100-m.cost+.065*(g.tick-1)))<.01,"only one fee")
	setup(333)
	play(1,Q)
	play(11)
	play(40,Q,B.GUARD)
	check(b.hp==b.bio.health,"return guarded")
	setup(279)
	play(12,Q,32)
	check(b.hit==false and a.hp==a.bio.health,"slip jab")
	play(1)
	play(25,Q)
	check(b.hp<b.bio.health,"punish missed jab")
	setup(230)
	a.x=B.MIN_X if side==1 else B.MAX_X
	b.x=a.x+side*230
	play(21,Q,32)
	check(a.hp<a.bio.health and a.move!="rebaje","no immunity at wall")
	setup(970)
	play(3,Q)
	play(10)
	play(60,Q)
	check(b.hp==b.bio.health,"return has a limit")

func pedro():
	for high in [true,false]:
		for guard in [0,B.GUARD,B.GUARD|B.DOWN,B.DOWN]:
			setup()
			var m=a.book.pedro_alto if high else a.book.pedro
			play(1,E,guard)
			play(R.PEDRO_HOLD-1,E if high else 0,guard)
			check(a.move=="pedro" and b.hp==b.bio.health,"shared feint")
			play(1,E if high else 0,guard)
			check(a.move==("pedro_alto" if high else "pedro"),"branch")
			play(m.start-R.PEDRO_HOLD-1,0,guard)
			check(b.hp==b.bio.health and not a.hit,"no early contact")
			play(15,0,guard)
			var protected=guard==(B.GUARD if high else B.GUARD|B.DOWN)
			check(a.hit and b.hp==b.bio.health-(0 if protected else m.damage),"guard "+str(guard)+" high "+str(high))
			check(a.cd.pedro>0 and absf(a.energy-(100-a.book.pedro.cost+.065*(g.tick-1)))<.01,"same fee and cooldown")
			play(80)
			check(a.state=="idle" and b.state=="idle","exit")
	setup()
	play(5,E)
	play(1)
	play(6,E)
	check(a.move=="pedro","release locks low branch")
	setup()
	play(14,E,B.DOWN|B.GUARD)
	play(29,E,B.GUARD)
	check(b.hp==b.bio.health,"opponent switches guard on tell")
	setup(240)
	play(a.book.pedro_alto.start-b.book.jab.start,E)
	play(b.book.jab.start+1,E,32)
	check(b.hp==b.bio.health-a.book.pedro_alto.damage and a.hp==a.bio.health-b.book.jab.damage,"trade both contacts")
	var spark=false
	for e in g.events:
		if e.kind=="pedro_alto" and e.y==454:spark=true
	check(spark,"trade stores contact height")
	setup()
	play(86,E,32)
	check(a.hp<a.bio.health and b.hp==b.bio.health,"can interrupt high")

func corte():
	for guard in [0,B.GUARD,B.GUARD|B.DOWN]:
		setup(985)
		var start=a.x
		var m=a.book.corte
		play(R.BIKE_MOUNT,ULT,guard)
		check(a.x==start and a.y==0,"helmet on before launch")
		play(R.BIKE_JUMP+1-R.BIKE_MOUNT,0,guard)
		check((a.x-start)*side>358 and a.y==0,"rider on ground")
		play(m.start-R.BIKE_JUMP-1,0,guard)
		check(b.hp==b.bio.health and not a.hit and a.y>205 and g.attack_box(a)==Rect2(),"bike harmless")
		play(12,0,guard)
		check(a.hit and b.hp==b.bio.health-(0 if guard==B.GUARD else m.damage),"heel and guard "+str(guard))
		play(110)
		check(a.state=="idle" and a.y==0 and b.state=="idle" and b.y==0,"both recover")
		check(g.shots.is_empty() and absf(a.x-b.x)>=B.BODY_GAP,"no stray bike")
	setup(1500)
	var start=a.x
	play(133,ULT)
	check(b.hp==b.bio.health and is_equal_approx((a.x-start)*side,R.BIKE_TRAVEL),"finite range")
	setup(250)
	play(89,ULT,32)
	check(a.hp<a.bio.health and b.hp==b.bio.health and a.y==0,"interrupt startup")
	setup(253)
	play(R.BIKE_JUMP+6,ULT)
	g.clock=1
	play(1)
	check(g.phase=="over" and a.move=="" and a.y==0 and a.cd.is_empty(),"round ends during flight")
	setup(405)
	play(30,ULT)
	play(91,0,B.UP)
	check(b.hp==b.bio.health-a.book.corte.damage,"vertical jump meets airborne heel")
	setup(405)
	play(30,ULT)
	play(91,0,B.UP|(B.RIGHT if side>0 else B.LEFT))
	check(b.hp==b.bio.health,"jump back out of reach")

func basics():
	setup()
	check(a.kind==R.NAHU and a.bio.height==576 and b.kind==pair[1-slot],"roster and height")
	for bits in [32,64,128,256,136,264,72]:
		setup(230)
		play(1,bits)
		var key=a.move
		var m=a.book[key]
		play(m.start)
		check(b.hp==b.bio.health-m.damage and a.hit,"connect "+key)
		play(120)
		check(a.state=="idle" and b.state=="idle","exit "+key)
	setup(255)
	play(1,B.UP)
	play(4)
	play(10,64)
	check(a.move=="air" and b.hp<b.bio.health,"heel kick")
	for i in 3:
		var button=[Q,E,ULT][i]
		setup()
		var key=a.bio.moves[4+i]
		var m=a.book[key]
		a.energy=m.cost-1
		play(1,button)
		check(a.move=="" and a.cd.is_empty() and a.notice_time>0,"low energy "+key)
		setup()
		play(1,button)
		check(a.move==key and a.energy==100-m.cost and a.cd[key]==m.cool,"start "+key)
		play(121)
		play(1,button)
		check(a.move=="" and a.cd[key]>0 and a.notice=="RECARGANDO","recharge "+key)
	setup()
	play(1,B.TAUNT)
	check(a.state=="rev" and a.energy==100,"taunt")
	play(R.REV_TICKS)
	check(a.state=="idle" and b.hp==b.bio.health,"taunt ends")
	play(14,B.TAUNT,32)
	check(a.hp<a.bio.health and a.state=="hurt","taunt risk")

func intro_and_win():
	setup()
	g.reset()
	a=g.p[slot]
	b=g.p[1-slot]
	check(g.wait==R.ARRIVAL+82 and a.state=="arrival","arrival")
	play(R.ARRIVAL,ULT)
	check(a.state=="idle" and g.wait==82 and g.clock==B.LIMIT,"intro clock")
	play(82)
	check(g.phase=="fight" and a.energy==60,"round start")
	g.clock=1
	b.hp=1
	play(1)
	play(90)
	check(a.state=="win" and a.age==90 and g.winner==slot,"victory")
	play(40)
	a=g.p[slot]
	check(a.state=="idle" and g.wait==82 and g.round_no==2,"no repeat introduction")
	g=B.new(pair)
	g.skip_arrival()
	check(g.wait==82 and g.p[slot].state=="idle","skip")

func route(buttons):
	setup(238)
	for button in buttons:
		play(1,button)
		for i in 48:
			if a.move!="" and a.hit and not g.stop:break
			play(1)
		check(a.hit,"route "+str(buttons))
	check(a.combo==buttons.size() and a.total==b.bio.health-b.hp,"route total "+str(buttons))

func _init():
	for rival in R.NAHU:
		for s in 2:
			slot=s
			pair=[R.NAHU,rival] if s==0 else [rival,R.NAHU]
			for face in [-1,1]:
				side=face
				basics()
				intro_and_win()
				rebaje()
				pedro()
				corte()
				route([32,128,64,256])
				route([32,128,E])
	print("Nahu checks=",checks," failures=",failures)
	quit(1 if failures else 0)
