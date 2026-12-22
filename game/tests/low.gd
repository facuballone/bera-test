extends SceneTree
const B=preload("res://core/battle.gd")
const P=preload("res://ui/poses.gd")
var g
var fails=0
var checked=0
func check(test,name):
	checked+=1
	if not test:
		print("FAIL ",name)
		fails+=1
func setup(d=254,side=1):
	g=B.new()
	g.reset(false)
	for f in g.p:
		f.x=960+(f.id*2-1)*side*d*.5
		f.face=(1-2*f.id)*side
func play(n,a=0,b=0):
	for i in n:g.step([a,b])
func _init():
	for side in [1,-1]:
		for id in 2:
			for bits in [136,264,72]:
				var key={136:"sweep",264:"reap",72:"upper"}[bits]
				var buttons=[0,0]
				buttons[id]=bits
				for block in [0,16,24]:
					setup(255,side)
					var a=g.p[id]
					var b=g.p[1-id]
					var m=a.book[key]
					buttons[1-id]=block
					g.step(buttons)
					check(a.move==key,key+" selected")
					check(g.low_profile(a),key+" crouched startup")
					play(m.start,block if id==1 else 8,block if id==0 else 8)
					var guard=block==24 or (block==16 and bits==72)
					check(b.state==("block" if guard else "down"),key+" block/down")
					check(b.hp==b.bio.health-(0 if guard else m.damage),key+" damage")
					var hp=b.hp
					var top=0.0
					for i in 98:
						g.step([0,0])
						top=maxf(top,b.y)
					check(hp==b.hp and b.state=="idle" and b.y==0,key+" recovery")
					if not guard:check(top>300 if bits==72 else top<30,key+" launch")
				setup(600,side)
				buttons[1-id]=0
				g.step(buttons)
				play(85)
				check(g.p[1-id].hp==g.p[1-id].bio.health,key+" miss")
				setup(256,side)
				var edge=g.p[1-id]
				edge.x=B.MIN_X if edge.x<960 else B.MAX_X
				g.p[id].x=edge.x+edge.face*256
				g.step(buttons)
				play(94)
				check(edge.x>=B.MIN_X and edge.x<=B.MAX_X and edge.y==0 and edge.state=="idle",key+" corner")
				setup(251,side)
				buttons[1-id]=4
				g.step(buttons)
				play(23)
				check((g.p[1-id].state=="down")==(key=="upper"),key+" jumping target")
			setup(250,side)
			play(1,64 if id==0 else 0,64 if id==1 else 0)
			check(g.p[id].move=="cross","standing unchanged")
			setup(250,side)
			play(1,4,4)
			play(6)
			play(1,72,72)
			check(g.p[id].move=="air","air unchanged")
		for hit in [32,64,128,256,72]:
			setup(238,side)
			play(70,hit,2048)
			check(g.p[0].hp==880 and g.p[1].hp==1110,"counter hit "+str(hit))
			check(g.p[1].cd.patience>0 and g.p[1].energy<31,"counter cost")
		setup(220,side)
		play(3,32)
		play(5,0,2048)
		check(g.p[1].hp==1067,"counter too late")
		setup(255,side)
		play(1,4)
		play(6)
		play(10,128,2048)
		check(g.p[1].move=="shoulder","counter aerial")
		play(80)
		check(g.p[0].hp==880 and g.p[0].state=="idle","counter aerial reset")
		setup(313,side)
		play(1,4)
		play(27)
		play(1,64)
		play(2)
		play(19,0,72)
		check(g.p[1].state=="hurt" and g.p[1].hp==1035 and g.p[0].hp==1000,"late upper loses to active flying kick")
		setup(313,side)
		play(1,4)
		play(16)
		play(1,0,72)
		play(10)
		play(1,64)
		play(8)
		check(g.p[0].state=="down" and g.p[1].hp==1110,"early anti-air intercept")
		setup(244,side)
		play(1,64)
		play(1,0,2048)
		play(54)
		check(g.p[1].hp==1110 and g.p[0].hp==880,"counter started during cross")
		for hit in [136,264,512,1024]:
			setup(256,side)
			play(34,hit,2048)
			check(g.p[1].hp<1110 and g.p[0].hp==1000,"counter bypass "+str(hit))
		setup(248,side)
		play(1,0,2048)
		check(not g.counter_ready(g.p[1]),"counter startup")
		play(4)
		check(g.counter_ready(g.p[1]),"counter opens")
		play(19)
		check(g.counter_ready(g.p[1]),"last counter tick")
		play(1)
		check(not g.counter_ready(g.p[1]),"counter expires")
		play(10,32)
		check(g.p[1].hp==1067,"counter punish")
		play(42)
		play(1,0,2048)
		check(g.p[1].move=="","counter cooldown")
		setup()
		g.p[1].energy=0
		play(1,0,2048)
		check(g.p[1].move=="","counter energy")
		setup()
		play(8,0,2048)
		g.clock=1
		play(1)
		check(g.phase=="over" and not g.counter_ready(g.p[1]) and g.p[1].cd.is_empty(),"end clears counter")
	for id in 2:
		check(P.H[id].size()==P.ANCHOR[id].size(),"anchor count")
		for i in P.H[id].size():
			check(ResourceLoader.exists("res://art/%d_%d.png"%[id,i]),"sprite %d %d"%[id,i])
	print("New attack checks=",checked," failures=",fails)
	quit(1 if fails else 0)
