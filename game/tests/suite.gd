extends SceneTree
const B=preload("res://core/battle.gd")
const CPU=preload("res://core/cpu.gd")
var fail=0
var checks=0
func check(ok,label):
	checks+=1
	if not ok:
		fail+=1
		print("FAIL ",label)
func arena(distance=240,side=1):
	var g=B.new()
	g.reset(false)
	g.p[0].x=960-distance*side/2.0
	g.p[1].x=960+distance*side/2.0
	for f in g.p:
		f.face=side*(1-2*f.id)
		f.energy=100.0
	return g
func run_for(g,n,l=0,r=0):
	for i in n:
		g.step([l,r])
func _init():
	for side in [1,-1]:
		for guard in [0,B.GUARD]:
			var g=arena(790,side)
			run_for(g,70,512,guard)
			check(g.p[1].hp==(1110 if guard else 1018),"ray hit / block")
			g=arena(790,side)
			run_for(g,16,512)
			run_for(g,54,0,B.UP)
			check(g.p[1].hp==1110,"jump ray")
			g=arena(620,side)
			run_for(g,160,guard,512)
			check(g.p[0].hp==(1000 if guard else 840),"capture once / block")
			check(g.cage.is_empty() and g.p[0].state!="caught","capture exit")
			g=arena(315,side)
			run_for(g,32,2048,guard)
			check((g.p[1].state=="error")==(!guard),"404 guard")
		var c=arena(245,side)
		c.p[0].x=165 if side>0 else 1755
		c.p[1].x=c.p[0].x+side*245
		run_for(c,60,0,512)
		check(c.p[0].hp==1000 and not c.cage.is_empty(),"corner trapped no damage")
		run_for(c,130)
		check(c.p[0].hp==840 and c.p[0].x>=165 and c.p[0].x<=1755 and c.p[0].state=="idle","corner free")
	var g=arena()
	run_for(g,25,2048)
	check(g.p[1].lock==120,"120 start")
	run_for(g,5)
	check(g.p[1].lock==120,"hitstop")
	run_for(g,119)
	check(g.p[1].lock==1,"119")
	run_for(g,1,0,16)
	check(g.p[1].state=="guard","120 ends")
	g.p[0].cd.clear()
	g.p[0].energy=100.0
	run_for(g,35,2048)
	check(g.p[1].hp==1080,"404 immunity")
	g=arena(1520)
	run_for(g,100,512,512)
	check(g.p[0].hp==1000 and g.p[1].hp==1110,"both miss")
	g=arena(650)
	run_for(g,23,0,512)
	run_for(g,125,4)
	check(g.p[0].hp==1000,"jump ball")
	g=arena()
	run_for(g,38,0,512)
	check(not g.cage.is_empty(),"capture")
	g.reset(false)
	check(g.cage.is_empty() and g.p[0].state=="idle","restart")
	g=arena()
	run_for(g,38,0,512)
	g.clock=1
	run_for(g,1)
	check(g.cage.is_empty() and g.phase=="over","timeout capture")
	g=arena()
	run_for(g,38,0,512)
	g.resolve(g.p[0],g.p[1],"ray",1)
	check(g.cage.is_empty() and g.p[0].hp==1000 and g.p[0].state=="idle","interrupt cage")
	for id in 2:
		g=arena()
		run_for(g,55,1024 if id==0 else 32,1024 if id==1 else 32)
		check(g.p[id].buff==0 and g.p[id].hp<g.p[id].bio.health,"interrupt buff")
		g=arena()
		run_for(g,64,1024 if id==0 else 0,1024 if id==1 else 0)
		var duration=g.p[id].buff
		check(duration>0,"buff active")
		run_for(g,2)
		run_for(g,10,1024,1024)
		check(g.p[id].buff==duration-12,"no refresh")
		run_for(g,310)
		check(not g.p[id].buff and g.p[id].cd.values().max()>0,"buff ends")
	g=arena()
	run_for(g,64,0,1024)
	run_for(g,15,32)
	check(g.p[1].hp==1084,"resistance")
	for boost in [false,true]:
		for breaks in [false,true]:
			g=arena(215)
			g.break_error=breaks
			if boost: run_for(g,50,1024)
			run_for(g,66,2048)
			for i in 115:
				run_for(g,1,32 if i%18==0 else 0,16)
			print("404 boost=",boost," break=",breaks," vs guard damage=",1110-g.p[1].hp)
	for buff in [false,true]:
		g=arena(210)
		if buff: run_for(g,50,1024)
		for bits in [32,128,64,256]:
			run_for(g,1,bits)
			for k in 40:
				if g.p[0].hit and g.p[0].state=="attack" and not g.stop: break
				run_for(g,1)
		print("chain boost=",buff," hits=",g.p[0].combo," dmg=",g.p[0].total)
		check(g.p[0].combo==4,"chain")
	var games=120 if "--long" in OS.get_cmdline_user_args() else 12
	for side in [-1,1]:
		g=arena(220,side)
		run_for(g,1,0,512)
		run_for(g,14,32)
		check(g.p[1].state=="hurt" and g.shots.is_empty() and g.cage.is_empty(),"interrupt ball startup")
		g=arena(240,side)
		run_for(g,1,4|(2 if side>0 else 1))
		run_for(g,62)
		check(g.p[0].face==-side and g.p[1].face==side,"jump switches facing")
		g=arena(320,side)
		g.p[0].energy=0
		run_for(g,16,2048)
		check(g.p[0].state=="idle" and g.p[0].energy<2,"energy gate")
		g=arena(600,side)
		run_for(g,45,512,16)
		run_for(g,14,0,16)
		run_for(g,1,512)
		check(g.p[0].state=="idle" and g.p[0].cd.ray>0,"ray cooldown")
		g=arena(1550,side)
		run_for(g,5,512)
		run_for(g,41)
		run_for(g,1,32)
		run_for(g,4)
		check(g.p[0].move=="jab","buffer late recovery")
		g=arena(1550,side)
		run_for(g,1,512)
		run_for(g,10,32)
		run_for(g,44)
		check(g.p[0].state=="idle","buffer expires")
	g=arena()
	run_for(g,1,1024,1024)
	run_for(g,55)
	g.clock=1
	g.p[0].hp=900
	run_for(g,1)
	check(g.winner==1 and g.wins==[0,1] and not g.p[0].buff and not g.p[1].buff and g.shots.is_empty(),"time result and cleanup")
	run_for(g,212)
	check(g.phase=="fight" and g.round_no==2 and g.p[0].hp==1000 and g.p[1].hp==1110,"next round")
	g.clock=1
	run_for(g,1)
	check(g.winner==-1 and g.wins==[0,1],"tie")
	for level in 3:
		var wins=0
		var longest=0
		var captures=0
		var uses={}
		for seed_id in games:
			g=B.new()
			if "--baseline" in OS.get_cmdline_user_args():
				g.p[1].bio=g.p[1].bio.duplicate()
				g.p[1].bio.health=1080
				g.p[1].hp=1080
			var a=CPU.new(151+seed_id)
			var b=CPU.new(712+seed_id)
			for k in 30000:
				if "--baseline" in OS.get_cmdline_user_args() and g.p[1].bio.health!=1080:
					g.p[1].bio=g.p[1].bio.duplicate()
					g.p[1].bio.health=1080
					g.p[1].hp=1080
				g.step([a.read(g,0,level),b.read(g,1,level)])
				for f in g.p:
					if f.state=="attack" and f.age==0 and !g.stop: uses[f.move]=uses.get(f.move,0)+1
					if f.x<165 or f.x>1755 or f.energy<0 or f.energy>100 or f.hp<0 or f.lock>120:
						check(false,"invalid state")
						quit(1)
						return
					longest=maxi(longest,f.combo)
				if not g.cage.is_empty() and g.cage.age==1: captures+=1
				if g.phase=="match": break
			check(g.phase=="match" and g.wins.max()==2,"CPU match")
			if g.winner==0: wins+=1
		print("difficulty=",level," Facu wins=",wins,"/",games," longest=",longest," captures=",captures," starts=",uses)
	print("Checks=",checks," failures=",fail)
	quit(1 if fail else 0)
