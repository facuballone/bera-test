extends SceneTree

const B=preload("res://core/battle.gd")
const R=preload("res://core/roster.gd")
const P=preload("res://ui/poses.gd")
const Q=512
const E=1024
const OVER=2048
var fails=0
var checks=0
var g
var a
var b

func check(ok,label):
	checks+=1
	if not ok:
		fails+=1
		print("FAIL ",label," tick=",g.tick," state=",a.state," / ",b.state)

func setup(d,side):
	g=B.new()
	g.reset(false)
	a=g.p[0]
	b=g.p[1]
	a.energy=100.0
	a.x=960-d*side*.5
	b.x=960+d*side*.5
	a.face=side
	b.face=-side

func play(n,left=0,right=0):
	for i in n:g.step([left,right])

func basics(side):
	for bits in [Q,E,OVER]:
		var key={Q:"magnet",E:"dash",OVER:"overclock"}[bits]
		setup(430,side)
		var m=a.book[key]
		a.energy=m.cost-1.0
		play(1,bits)
		check(a.move=="" and a.cd.is_empty() and a.notice_time>0,key+" sin energía")
		setup(430,side)
		play(1,bits)
		check(a.move==key and a.energy==100.0-m.cost and a.cd[key]==m.cool,key+" costo y recarga")
		play(85)
		play(1,bits)
		check(a.move=="" and a.notice=="RECARGANDO",key+" espera")
		setup(240,side)
		play(2,0,32)
		play(1,bits)
		play(53)
		check(a.hp==946 and b.hp==1110 and not a.buff and a.cd[key]>0,key+" preparación interrumpida")
		setup(400,side)
		play(1,bits)
		g.clock=1
		play(1)
		check(g.phase=="over" and a.cd.is_empty() and a.move=="" and not a.buff,key+" fin de ronda")

func magnet(side):
	setup(636,side)
	var m=a.book.magnet
	var x=b.x
	play(m.start,Q)
	check(not g.attack_box(a).has_area() and P.index(a,g.tick)==48,"carga del puño")
	play(1)
	check(P.index(a,g.tick)==49 and g.attack_box(a).size.x==m.reach and g.shots.is_empty(),"extensión sin proyectil")
	check(b.state=="down" and b.hp==1110-m.damage and b.dx==side*m.push,"contacto y expulsión")
	play(75)
	check((b.x-x)*side>300 and b.state=="idle" and b.hp==1110-m.damage,"derribo sin repetir daño")
	setup(638,side)
	play(65,Q)
	check(b.hp==1110 and not a.hit,"límite del guante")
	setup(500,side)
	play(9,0,B.UP)
	play(55,Q)
	check(b.hp==1110,"salto sobre el guante")
	setup(305,side)
	play(11,64)
	play(9)
	play(1,Q)
	check(a.move=="magnet","cancelar cruzado con puño")
	play(17)
	check(a.combo==2 and b.state=="down","remate que conecta")

func glitch(side):
	for d in [210,500,R.DASH_RANGE]:
		setup(d,side)
		var x=b.x
		play(R.DASH_OUT,E)
		check(g.hurt_box(a).has_area(),"vulnerable antes del cruce")
		for i in range(R.DASH_OUT,R.DASH_IN):
			play(1)
			check(g.phasing(a) and not g.hurt_box(a).has_area() and not g.attack_box(a).has_area() and b.x==x,"tránsito sin colisiones")
		play(1)
		check(g.hurt_box(a).has_area() and not g.attack_box(a).has_area() and a.face==-side and b.face==side,"reaparición y orientación")
		check(is_equal_approx(a.x-b.x,side*R.DASH_GAP),"distancia del codazo")
		play(a.book.dash.start-R.DASH_IN)
		check(b.hp==1110-a.book.dash.damage and signf(b.dx)==-side and P.index(a,g.tick)==52,"codazo")
		play(1,32)
		play(12)
		check(a.combo==2 and a.move=="jab","codazo enlaza directo")
	setup(545,side)
	b.x=B.MAX_X if side>0 else B.MIN_X
	a.x=b.x-side*545
	play(21,E)
	check(a.face==side and (b.x-a.x)*side>=B.BODY_GAP and b.hp<1110,"esquina sin espacio")
	setup(1250,side)
	var origin=a.x
	play(54,E)
	check(a.face==side and is_equal_approx(a.x-origin,R.DASH_SHORT*side) and b.hp==1110,"avance corto fuera de alcance")
	setup(600,side)
	play(20,E,B.GUARD)
	check(b.state=="block" and b.hp==1110,"guardia gira durante el cruce")
	play(12,32,B.GUARD)
	check(a.move=="dash","sin cancelar contra bloqueo")
	setup(700,side)
	play(5,0,B.UP)
	play(53,E)
	check(b.hp==1110,"salto evita el codazo")
	setup(225,side)
	play(24,E,64)
	check(a.hp==1000 and b.hp<1110,"cruzado atraviesa la estela")
	setup(550,side)
	play(25,0,512)
	play(30,E)
	check(g.cage.is_empty() and b.hp<1110 and a.hp==1000,"esfera durante el cruce")
	setup(550,side)
	play(R.DASH_OUT+2,E)
	g.clock=1
	play(1)
	check(not g.phasing(a) and g.phase=="over","tiempo agotado durante el cruce")

func overclock(side):
	setup(300,side)
	var m=a.book.overclock
	play(m.start,OVER)
	check(not a.buff and a.move=="overclock","reloj en preparación")
	play(1)
	check(a.buff==300 and a.hp==1000,"activación exacta")
	play(299)
	check(a.buff==1,"último paso de Overclock")
	play(1)
	check(a.buff==0,"fin de Overclock")
	setup(260,side)
	play(50,OVER)
	play(11,0,32)
	check(a.hp==946,"Overclock no reduce el daño recibido")
	for bits in [32,64,128,256,136,264,72,Q,E]:
		setup(240,side)
		play(50,OVER)
		play(1,bits)
		var move=a.book[a.move]
		play(move.start)
		check(b.hp==1110-move.damage and not g.echo.is_empty(),"contacto base "+move.title)
		var lock=b.lock
		var energy=a.energy
		var ticks=g.tick
		play(g.stop)
		check(g.tick==ticks and b.lock==lock and g.echo.due==ticks+R.ECHO_DELAY,"pausa de impacto "+move.title)
		play(R.ECHO_DELAY-1)
		check(b.hp==1110-move.damage and not a.echo_hits,"réplica pendiente "+move.title)
		play(1)
		var total=move.damage+roundi(move.damage*R.ECHO_SCALE)
		check(b.hp==1110-total and a.total==total and a.combo==1 and a.echo_hits==1,"daño replicado "+move.title)
		check(b.lock==lock-R.ECHO_DELAY and g.echo.is_empty() and a.energy<energy+1,"sin nuevo aturdimiento ni energía extra")
		play(65)
		check(b.hp==1110-total and b.state=="idle","sin recursión "+move.title)
	setup(270,side)
	play(50,OVER)
	play(1,B.UP)
	play(6)
	play(26,128)
	check(a.echo_hits==1 and a.total==75+roundi(75*R.ECHO_SCALE),"réplica aérea")
	setup(270,side)
	play(50,OVER)
	play(50,32,B.GUARD)
	check(not a.echo_hits and b.hp==1110 and g.echo.is_empty(),"sin réplica al bloquear")
	setup(260,side)
	play(50,OVER)
	play(50,32,2048)
	check(not a.echo_hits and b.hp==1110 and a.hp==880,"Paciencia frena el golpe básico potenciado")
	setup(820,side)
	play(50,OVER)
	play(60,Q)
	check(not a.echo_hits and b.hp==1110,"sin réplica al fallar")
	setup(300,side)
	play(65,OVER,1024)
	play(33,64)
	check(a.total==53+roundi(53*R.ECHO_SCALE),"Trago se aplica una vez")
	setup(240,side)
	play(50,OVER)
	a.buff=7
	play(17,32)
	check(a.buff==0 and a.echo_hits==1,"confirmación en el último instante del efecto")
	setup(240,side)
	play(50,OVER)
	b.hp=44
	play(17,32)
	check(g.winner==0 and b.hp==0 and g.echo.is_empty(),"la réplica puede ganar la ronda")
	setup(240,side)
	play(50,OVER)
	play(6,32)
	g.clock=1
	play(10)
	check(g.phase=="over" and g.echo.is_empty() and b.hp==1067,"fin de ronda limpia la réplica")
	setup(240,side)
	play(50,OVER)
	play(6,32)
	g.reset(false)
	play(10)
	check(g.echo.is_empty() and g.p[1].hp==1110 and not g.p[0].buff,"reinicio limpia la réplica")

func chain(side):
	setup(700,side)
	play(54,OVER)
	for bits in [E,32,128,64,Q]:
		play(1,bits)
		for k in 48:
			if a.hit and a.state=="attack" and not g.stop:break
			play(1)
		check(a.hit and a.state=="attack","cadena completa "+str(bits))
	play(R.ECHO_DELAY)
	print("Combo E F V G Q, lado ",side,", contactos ",a.combo+a.echo_hits,", daño ",a.total)
	check(a.combo==5 and a.echo_hits==5 and a.total==1110-b.hp,"diez impactos con los tres poderes")

func _init():
	for side in [1,-1]:
		basics(side)
		magnet(side)
		glitch(side)
		overclock(side)
		chain(side)
	print("Tech checks=",checks," failures=",fails)
	quit(1 if fails else 0)
