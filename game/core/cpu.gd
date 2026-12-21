extends RefCounted
const B=preload("res://core/battle.gd")
var rng=RandomNumberGenerator.new()
var next=0
var hold=0
var last=-1
var plan=0

func _init(value=0):
	if value:
		rng.seed=value
	else:
		rng.randomize()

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
	if f.state=="attack" and f.hit and level>0 and f.age==f.book[f.move].start+1 and rng.randf()<[0,0.53,0.83][level]:
		return {"jab":128,"snap":64,"cross":256}.get(f.move,0)
	if game.tick<next:
		return hold
	next=game.tick+rng.randi_range(5,11)+[12,5,0][level]
	hold=0
	if f.lock or f.state in ["caught","capture"]:
		return 0
	if f.y>0:
		return 128 if d<385 else 0
	if f.state=="attack":
		return 0
	var threat=rival.state=="attack" and d<460 and rival.age<rival.book[rival.move].start
	for s in game.shots:
		if s.id!=id and (f.x-s.x)*s.face>0 and absf(s.x-f.x)<555:
			threat=true
	if threat and rng.randf()<[0.27,0.58,0.86][level]:
		if d>360 and rng.randf()<0.48:
			return forward|B.UP
		hold=B.GUARD
		next+=8
		return hold
	var roll=rng.randf()
	if level==0 and roll<0.19:
		return 0
	if d>490 and f.energy>=40 and not f.cd.get(f.bio.moves[5],0) and rng.randf()<0.18:
		return 1024
	if d>400 and d<1020 and f.energy>=f.book[f.bio.moves[4]].cost and not f.cd.get(f.bio.moves[4],0) and rng.randf()<0.31:
		return 512
	if d>330 and rival.state!="error":
		hold=forward
		if d<630 and roll<0.19:
			return forward|B.UP
		if d<448 and roll>0.75:
			return 256
		return hold
	if d>298 and rival.state=="error":
		hold=forward
		return hold
	if id==0 and f.energy>=55 and not f.cd.get("error",0) and roll<0.26:
		return 2048
	if roll<0.13 and rival.state!="error":
		hold=back if roll<0.06 else B.GUARD
		return hold
	return [32,32,64,128,256][rng.randi_range(0,4)]
