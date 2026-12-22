extends RefCounted
const B=preload("res://core/battle.gd")
var rng=RandomNumberGenerator.new()
var next=0
var hold=0
var last=-1
const R=preload("res://core/roster.gd")

func _init(value=0):
	if value:
		rng.seed=value
	else:
		rng.randomize()

func ready_for(f,key):
	return f.energy>=f.book[key].cost and not f.cd.get(key,0)

func choose_kick(rival):
	hold=1024 if rng.randf() < (.78 if rival.low_guard else .24 if rival.guard else .49) else 0
	return 1024

func rider(f,rival,level,d,forward,roll):
	var ranged=(rival.kind==R.JOACO and ready_for(rival,"ball")) or (rival.kind==R.ARI and ready_for(rival,"riff"))
	if d>520 and d<1150 and ready_for(f,"corte") and rival.state!="attack":
		# Es una entrada lenta. Buscar el aterrizaje del rival o la recarga de su proyectil.
		var attempt=.16 if rival.state=="down" else .11 if not ranged else .023
		if roll<attempt:return 2048
	if d>450:
		hold=forward
		if d<715 and roll<(.39 if ranged else .18):return forward|B.UP
		return hold
	if d<410 and ready_for(f,"pedro") and (rival.guard or roll<.12):
		return choose_kick(rival)
	if rival.kind==R.JOACO and d<359 and ready_for(rival,"patience") and roll<[.12,.22,.49][level]:
		return B.DOWN|128
	if d>367:
		if d<379 and roll<.44:return 128
		if roll<.68:return 256
		return B.DOWN|256
	if d<320 and ready_for(f,"rebaje") and roll>.91:return 512
	if d<316 and rival.guard and not rival.low_guard:return B.DOWN|128
	if level>0 and d<346 and roll<.08:
		hold=3-forward
		return hold
	if d>330:return 128 if roll<.60 else 64
	return [32,32,32,32,128,128,64,B.DOWN|128][rng.randi_range(0,7)]

func read(game,id,level):
	var f=game.p[id]
	var rival=game.p[1-id]
	if game.phase!="fight":
		next=0
		hold=0
		last=-1
		return 0
	if last==game.tick:
		return hold
	last=game.tick
	var d=absf(f.x-rival.x)
	var forward=B.RIGHT if f.x<rival.x else B.LEFT
	var back=3-forward
	if f.kind==R.NAHU and f.state=="attack":
		# Hay que soltar y volver a pulsar, o mantener el gatillo, igual que un jugador.
		if f.move=="rebaje":
			if f.age==[16,12,10][level] and d<635 and not rival.guard and rng.randf()<[.75,.90,.97][level]:
				return 512
			return 0
		if f.move=="pedro" and f.age<R.PEDRO_HOLD:return hold&1024
	if f.state=="attack" and f.hit and level>0 and f.age==f.book[f.move].start+1 and rng.randf()<[0,0.53,0.83][level]:
		if f.kind==R.NAHU and f.move=="snap" and ready_for(f,"pedro") and d<=393 and rng.randf()<.13:
			return choose_kick(rival)
		if f.kind==R.ARI:
			if f.move=="snap" and ready_for(f,"headbang") and d<281 and rng.randf()<.45:return 1024
			if f.move=="cross" and ready_for(f,"salame"):return 2048
		if f.move=="cross" and f.kind==R.FACU and ready_for(f,"magnet") and rng.randf()<.55:
			return 512
		return {"dash":32,"jab":128,"snap":64,"cross":256}.get(f.move,0)
	if game.tick<next:
		return hold
	next=game.tick+rng.randi_range(5,11)+[12,5,0][level]
	hold=0
	if f.lock or f.state in ["caught","capture","held","clinch","rev"]:
		return 0
	if f.y>0:
		return 128 if d<385 else 0
	if f.state=="attack":
		return 0
	# Saltar la onda o la esfera después de ver la postura de lanzamiento.
	if f.kind==R.NAHU and rival.move in ["ball","riff"] and rival.age>=4 and rival.age<rival.book[rival.move].start and d>400 and d<1010:
		if rng.randf()<[.44,.71,.88][level]:return forward|B.UP
	if f.kind==R.NAHU and rival.move=="patience" and d<380:
		return B.DOWN|128
	# Contra la guitarra, Joaco puede anticipar el acorde y saltar durante la carga.
	if f.kind==R.JOACO and rival.move=="riff" and rival.age>=5 and rival.age<rival.book.riff.start and d>495 and d<980:
		if rng.randf()<[.36,.55,.68][level]:
			return forward|B.UP
	var danger=460
	if rival.move=="magnet":danger=rival.book.magnet.reach+102
	if rival.move=="dash":danger=R.DASH_RANGE
	if rival.move=="salame":danger=rival.book.salame.reach+R.WIDTH[f.kind]+45
	if rival.move=="retorno":danger=605
	if rival.move=="corte":danger=850
	var threat=rival.state=="attack" and d<danger and rival.age<rival.book[rival.move].start and rival.move not in ["patience","overclock","drink","rebaje"]
	if f.kind==R.NAHU and threat and rival.move in R.COUNTERABLE and d<431 and ready_for(f,"rebaje") and rng.randf()<[.21,.45,.61][level]:
		return 512
	if f.kind==R.JOACO and threat and rival.move in R.COUNTERABLE and d<401 and f.energy>=f.book.patience.cost and not f.cd.get("patience",0):
		if rival.book[rival.move].start-rival.age>=4 and rng.randf()<[.13,.37,.62][level]:
			return 2048
	if rival.y>128 and rival.dy<0 and d<310 and rng.randf()<[.12,.45,.72][level]:
		return B.DOWN|64
	for s in game.shots:
		if s.id!=id and (f.x-s.x)*s.face>0 and absf(s.x-f.x)<555:
			threat=true
	if threat and rng.randf()<[0.27,0.58,0.86][level]:
		if d>360 and rng.randf()<0.48:
			return forward|B.UP
		hold=B.GUARD
		if (rival.move in R.LOW_HITS or rival.move=="headbang") and rng.randf()<[.36,.68,.93][level]:hold|=B.DOWN
		next+=8
		return hold
	var roll=rng.randf()
	if level==0 and roll<0.19:
		return 0
	if f.kind==R.NAHU:
		return rider(f,rival,level,d,forward,roll)
	if f.kind==R.ARI:
		if d>555 and d<1170 and ready_for(f,"riff") and rng.randf()<.42:return 512
		if d<292 and ready_for(f,"headbang") and not game.low_profile(rival) and rival.y==0:
			if rival.guard or roll<.23:return 1024
		if d>400 and d<558 and ready_for(f,"salame") and roll>.71:return 2048
		if d<335 and rival.guard and not rival.low_guard:return B.DOWN|128
		if d>386:
			hold=forward
			if d<565 and roll<.21:return forward|B.UP
			if d<440 and roll>.58:return 64
			return hold
		if d>306:return 128 if roll<.68 else 64
		return [32,32,128,64,128,256,B.DOWN|128,B.DOWN|64][rng.randi_range(0,7)]
	if f.kind==R.FACU:
		if d>510 and not threat and ready_for(f,"overclock") and rng.randf()<.18:
			return 2048
		if d>360 and d<=R.DASH_RANGE and ready_for(f,"dash") and rng.randf()<.22:
			return 1024
		if d>325 and d<f.book.magnet.reach+80 and ready_for(f,"magnet") and rng.randf()<.31:
			return 512
	else:
		if d>490 and ready_for(f,"drink") and rng.randf()<.18:
			return 1024
		if d>400 and d<1020 and ready_for(f,"ball") and rng.randf()<.31:
			return 512
	if d<439 and rival.state=="guard" and not rival.low_guard and roll<.68:
		return B.DOWN|256
	if d>330:
		hold=forward
		if d<630 and roll<0.19:
			return forward|B.UP
		if d<448 and roll>0.75:
			return 256
		return hold
	if roll<0.13:
		hold=back if roll<0.06 else B.GUARD
		return hold
	return [32,32,64,128,256,B.DOWN|64,B.DOWN|128,B.DOWN|256][rng.randi_range(0,7)]
