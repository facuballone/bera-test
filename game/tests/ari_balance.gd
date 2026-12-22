extends SceneTree
const B=preload("res://core/battle.gd")
const CPU=preload("res://core/cpu.gd")

func _init():
	var args=OS.get_cmdline_user_args()
	var games=60 if "--long" in args else 20 if "--medium" in args else 6
	var focus=B.R.NAHU if "--nahu" in OS.get_cmdline_user_args() else B.R.ARI
	var label=B.R.PEOPLE[focus].name
	for rival in focus:
		var wins=0
		for level in 3:
			var result=[0,0]
			var starts={"headbang":0,"riff":0,"salame":0}
			if focus==B.R.NAHU:starts={"rebaje":0,"retorno":0,"pedro":0,"pedro_alto":0,"corte":0}
			var landed=starts.duplicate()
			for i in games:
				for slot in 2:
					var g=B.new([focus,rival] if slot==0 else [rival,focus])
					var controllers=[CPU.new(151+i),CPU.new(712+i)]
					if slot:controllers.reverse()
					for k in 30000:
						g.step([controllers[0].read(g,0,level),controllers[1].read(g,1,level)])
						var hero=g.p[slot]
						if hero.state=="attack" and hero.age==(B.R.PEDRO_HOLD if hero.move=="pedro_alto" else 0) and not g.stop and hero.move in starts:
							starts[hero.move]+=1
						for e in g.events:
							if e.id==slot:
								if e.kind in landed:landed[e.kind]+=1
								if e.kind=="wave_hit":landed.riff+=1
						for f in g.p:
							if f.hp<0 or f.energy<0 or f.energy>100 or f.x<B.MIN_X or f.x>B.MAX_X or f.lock>120 or f.y>456:
								print("Invalid ",rival," ",level," ",slot," ",i," ",f.state," ",f.x," ",f.y)
								quit(1)
								return
						if g.phase=="match":break
					if g.phase!="match" or g.wins.max()!=2:
						print("FAIL match ",i," ",g.phase)
						quit(1)
						return
					result[slot]+=int(g.winner==slot)
			wins+=result[0]+result[1]
			print(label," vs ",B.R.PEOPLE[rival].name," level=",level," wins by slot ",result," of ",games," each. Attempts ",starts," hits ",landed)
		print(label," wins vs ",B.R.PEOPLE[rival].name," ",wins,"/",games*6)
	quit()
