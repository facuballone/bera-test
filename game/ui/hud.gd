extends "res://ui/ink.gd"
const FACES=[preload("res://art/face0.png"),preload("res://art/face1.png"),preload("res://art/face2.png"),preload("res://art/face3.png")]
const ROSTER=preload("res://core/roster.gd")
const LEVELS=["FÁCIL","NORMAL","DIFÍCIL"]
const LABELS=[["PUÑO EM","GLITCH DASH","OVERCLOCK"],["CAPTURA","TRAGO","PACIENCIA"],["RIFF","HEADBANGING","SALAMAZO"],["REBAJE","¿QUÉ PASÓ, PEDRO?","AL CORTE"]]
const WIDTHS=[[213,278,252],[240,201,251],[184,304,244],[202,319,216]]
const SHORT=[["Q","E","R"],["U","I","O"]]
var trail=[1.0,1.0]

func bars(g,mode):
	for i in 2:
		var f=g.p[i]
		var side=1-2*i
		var x=42+1836*i
		var c=ACCENT[f.kind]
		var tag="CPU" if mode==1-i else "J2" if i==1 and mode==2 else "J1"
		var ratio=float(f.hp)/f.bio.health
		trail[i]=maxf(ratio,trail[i]-0.005)
		slab(x-5*side,31,817*side,104,Color("0b101be9"),22*side)
		slab(x+148*side,43,55*side,36,c,6*side)
		txt(tag,x+178*side,71,24,INK,1)
		txt(f.bio.name,x+219*side,80,51,PAPER,i*2,TITLE)
		txt(f.bio.alias,x+387*side,76,24,SOFT,i*2)
		txt(str(f.hp),x+805*side,78,33,PAPER,(1-i)*2,TITLE)
		slab(x+144*side,91,659*side,34,Color("3a3341"),7*side)
		slab(x+144*side,91,659*side*trail[i],34,PAPER,7*side)
		slab(x+144*side,91,659*side*ratio,34,c,7*side)
		slab(x+150*side,91,659*side*ratio,7,Color("ffffff65"),1*side)
		for j in range(1,10):
			var px=x+(144+j*65.9)*side
			line(px,124,px+6*side,92,Color("02071155"),2)
		for j in 2:
			slab(x+(773-j*34)*side,146,26*side,15,GOLD if g.wins[i]>j else Color("617083"),4*side)
		slab(x+138*side,134,432*side,32,INK,6*side)
		slab(x+145*side,141,358*side,17,Color("273446"),3*side)
		slab(x+145*side,141,358*side*f.energy/100,17,CYAN,3*side)
		for j in range(1,4):
			slab(x+(144+j*89.5)*side,140,4*side,20,INK,4*side)
		txt(int(f.energy),x+536*side,159,24,CYAN,1)
		var pos=x if i==0 else x-134
		slab(pos-5,25,144,144,c)
		draw_set_transform(Vector2(pos,30))
		draw_texture_rect(FACES[f.kind],Rect2(0,0,134,134),false)
		draw_set_transform(Vector2.ZERO)
		if f.buff:
			var key="overclock" if f.kind==ROSTER.FACU else "drink"
			slab(x,180,334*side,43,INK,9*side)
			txt(("OVERCLOCK  " if f.kind==ROSTER.FACU else "RESISTENCIA  ")+"%.1f s"%(f.buff/60.0),x+18*side,212,31,c,i*2,TITLE)
			slab(x,224,334*side*f.buff/f.book[key].duration,5,c)
		if f.notice_time>0:
			txt(f.notice,x+24*side,967,26,PAPER,i*2)
		var hits=f.combo+f.echo_hits
		if hits>1 and g.p[1-i].state in ["down","hurt","held"]:
			slab(x,244,249*side,105,Color("0b101bdb"),11*side)
			slab(x,244,6*side,105,c)
			txt("%d GOLPES"%hits,x+12*side,302,62,PAPER,i*2,TITLE)
			txt("%d DE DAÑO"%f.total,x+12*side,336,30,c,i*2)
		var offset=0
		for j in LABELS[f.kind].size():
			var key=f.bio.moves[4+j]
			var m=f.book[key]
			var cool=f.cd.get(key,0)
			var available=cool==0 and f.energy>=m.cost
			var w=WIDTHS[f.kind][j]
			var left=x+offset if i==0 else x-offset-w
			var button=SHORT[i if mode==2 else 0][j] if tag!="CPU" else str(j+1)
			if key=="rebaje" and f.move==key and f.age<=ROSTER.REBAJE_LAST:
				slab(left,984,w,64,LIME,13)
				slab(left,1048,w*(1.0-f.age/float(ROSTER.REBAJE_LAST)),5,PAPER)
				badge(button,left+15,1026,38,PAPER)
				txt("VOLVÉ",left+71,1027,31,INK,0,TITLE)
				offset+=w+12
				continue
			slab(left,984,w,64,Color("0b101bf5"),13)
			slab(left,1048,w*(1.0-cool/float(m.cool)),4,c if available else SOFT)
			badge(button,left+15,1026,38,c if available else SOFT)
			txt(LABELS[f.kind][j],left+69,1026,28,PAPER if available else SOFT)
			txt("%.1f"%(cool/60.0) if cool else str(m.cost),left+w-9,1026,24,SOFT if cool else CYAN,2)
			offset+=w+12
	slab(877,22,166,129,INK,0)
	slab(884,29,152,5,PAPER)
	txt("%02d"%ceili(g.clock/60.0),957,117,99,RED if g.clock<=600 else PAPER,1,TITLE)
	txt("RONDA  %d"%g.round_no,960,144,24,SOFT,1)
	txt("ESC   PAUSA    /    F1   AYUDA",973,1027,23,SOFT,1)

func banner(g):
	if g.phase=="intro" and g.wait>82:
		var x=1400 if g.lineup[0]==ROSTER.NAHU else 520
		slab(x-278,226,534,112,Color("080d19ec"),22)
		slab(x-278,338,534,6,LIME)
		txt("NAHU",x,288,67,PAPER,1,TITLE)
		txt("¿QUÉ PASÓ, PEDRO?",x,327,33,LIME,1,TITLE)
		txt("ENTER   /   SALTAR ENTRADA",960,234,23,PAPER,1)
		return
	if g.phase=="intro" or (g.phase=="fight" and g.tick<24):
		var s="RONDA  %d"%g.round_no if g.phase=="intro" and g.wait>17 else "¡PELEÁ!"
		slab(646,404,610,132,Color("09101ce8"),34)
		txt(s,956,505,103,PAPER,1,TITLE)
	elif g.phase=="over" or g.phase=="match":
		if g.winner>=0 and g.p[g.winner].kind==ROSTER.NAHU:
			# Dejar libre la cara y las dos manos durante el festejo.
			var x=1425 if g.p[g.winner].x<=960 else 495
			slab(x-391,346,758,274,Color("080d19f5"),30)
			slab(x-391,620,758,8,LIME,2)
			txt("FINAL" if g.phase=="match" else "TIEMPO" if g.clock==0 else "K.O.",x,406,42,LIME,1,TITLE)
			txt("GANA NAHU",x,512,112,PAPER,1,TITLE)
			txt("¿QUÉ PASÓ, PEDRO?",x,559,37,LIME,1,TITLE)
			txt("%d     /     %d"%g.wins,x,601,35,SOFT,1)
			if g.phase=="match":
				slab(x-345,653,678,68,INK,12)
				txt("ENTER    REVANCHA          ESC    CAMBIAR MODO",x,699,33,PAPER,1)
			return
		slab(0,0,1920,1080,Color("090c165a"))
		var title="EMPATE" if g.winner<0 else "GANA "+g.p[g.winner].bio.name
		var c=PAPER if g.winner<0 else ACCENT[g.p[g.winner].kind]
		slab(510,374,900,240,Color("080d19f5"),42)
		slab(510,614,900,9,c,2)
		txt("FINAL" if g.phase=="match" else "TIEMPO" if g.clock==0 else "K.O.",960,425,39,c,1,TITLE)
		txt(title,954,534,124,PAPER,1,TITLE)
		txt("%d     /     %d"%g.wins,960,589,44,SOFT,1)
		if g.phase=="match":
			slab(620,653,680,68,INK,12)
			txt("ENTER    REVANCHA          ESC    CAMBIAR MODO",960,699,33,PAPER,1)

func menu(mode,level,paused,stage_index,pair):
	slab(0,0,1920,1080,Color("060b1924"))
	slab(644,109,632,788,Color("0a101cf5"))
	slab(644,109,316,8,ACCENT[pair[0]])
	slab(960,109,316,8,ACCENT[pair[1]])
	txt("BERAZATEGUI    /    BUENOS AIRES",960,167,25,SOFT,1)
	txt("PAUSA" if paused else "A MANO",956,263,110,PAPER,1,TITLE)
	if not paused:
		txt("LIMPIA",946,355,126,GOLD,1,TITLE)
	else:
		txt("ESC    PARA VOLVER",960,329,35,CYAN,1)
	txt("MODO DE JUEGO",960,413,25,SOFT,1)
	slab(694,433,522,69,PAPER,12)
	txt("<",730,481,40,INK,1,TITLE)
	var modes=[ROSTER.PEOPLE[pair[0]].name+"   VS   CPU","CPU   VS   "+ROSTER.PEOPLE[pair[1]].name,"DOS JUGADORES"]
	txt(modes[mode],960,482,43,INK,1,TITLE)
	txt(">",1190,481,40,INK,1,TITLE)
	txt("↑   CPU   /   "+LEVELS[level]+"   ↓" if mode!=2 else "TECLADO COMPARTIDO O MANDOS",960,550,31,CYAN,1)
	txt("ESCENARIO     ·     TAB  /  X EN MANDO",960,601,25,SOFT,1)
	for i in 2:
		var x=694+i*271
		var active=i==stage_index
		slab(x,620,251,68,GOLD if active else Color("2b3749"),12)
		txt(["RANELAGH","PRÁCTICA"][i],x+131,667,39,INK if active else PAPER,1,TITLE)
	slab(694,729,522,76,RED,13)
	txt("ENTER    /    "+("REINICIAR" if paused else "PELEAR"),960,783,44,PAPER,1,TITLE)
	txt("F1   CONTROLES       F11   PANTALLA COMPLETA",960,855,26,SOFT,1)
	for i in 2:
		var x=340+i*1240
		var c=ACCENT[pair[i]]
		var bio=ROSTER.PEOPLE[pair[i]]
		var owner="CPU" if mode==1-i else "J2" if i==1 and mode==2 else "J1"
		slab(x-271,889,528,133,Color("090e1bf5"),17)
		slab(x-254,889,528,6,c)
		txt(owner+"    /    "+bio.name,x,955,56,c,1,TITLE)
		txt("<",x-224,962,49,PAPER,1,TITLE)
		txt(">",x+224,962,49,PAPER,1,TITLE)
		txt(("A   D    /    LB" if i==0 else "J   K    /    RB")+"     CAMBIAR",x,997,28,PAPER,1)
	slab(644,923,632,97,Color("080e1bf2"))
	txt("←  →    MODO          ↑  ↓    DIFICULTAD",960,963,28,PAPER,1)
	txt("TAB    ESCENARIO          ESC    "+("VOLVER" if paused else "SALIR"),960,999,27,SOFT,1)

func help_screen():
	slab(0,0,1920,1080,Color("070e1af7"))
	txt("CONTROLES",219,104,80,PAPER,0,TITLE)
	var rows=[
		["ACCIÓN","JUGADOR 1","JUGADOR 2","MANDO"],
		["Moverse / saltar / agacharse","A D  /  W  /  S","← →  /  ↑  /  ↓","Cruceta o stick izquierdo"],
		["Guardia","Espacio","Shift","LB"],
		["Puño ligero / fuerte","F  /  G","J  /  K","X  /  Y"],
		["Patada ligera / fuerte","V  /  B","N  /  M","A  /  B"],
		["Barrida corta / larga","S + V  /  S + B","↓ + N  /  ↓ + M","↓ + A  /  ↓ + B"],
		["Gancho ascendente","S + G","↓ + K","↓ + Y"],
		["Puño EM / Captura / Riff / Rebaje","Q","U","RB"],
		["Dash / Trago / Headbanging / Pedro","E","I","LT"],
		["Overclock / Paciencia / Salamazo / Al corte","R","O","RT"],
		["Nahu · Gesto de acelerar","T","P","Clic stick derecho"],
		["Confirmar / pausa","Enter  /  Esc","Enter  /  Esc","A  /  Start"]]
	for i in rows.size():
		var y=155+i*49
		if i%2==0: slab(215,y-36,1480,45,Color("202c3b"),9)
		for j in 4:
			txt(rows[i][j],[237,799,1078,1340][j],y,30,[PAPER,RED,GOLD,CYAN][j] if i==0 else PAPER)
	txt("Contra CPU usá J1. Mantené abajo + guardia para frenar barridas. En el aire, pulsá un básico para patear.",229,750,29,CYAN)
	txt("Facu   /   El puño expulsa, el dash cruza y Overclock añade réplicas durante 5 s.",229,788,29,RED)
	txt("Joaco   /   Paciencia responde a golpes de frente. Las barridas y los poderes la atraviesan.",229,826,29,GOLD)
	txt("Ari   /   Riff a distancia, tres cabezazos de cerca y Salamazo para rematar. Agachate o saltá para evitar el agarre.",229,864,29,VIOLET)
	txt("Nahu   /   Tocá Rebaje otra vez para volver con una patada. En Pedro, tocá para pegar abajo o mantené para pegar arriba.",229,902,29,LIME)
	txt("F2   Cajas      F3   Congelar      F4   Avanzar un tick      F5   Reiniciar      F6   Fondo      F7   Visor",229,960,29,SOFT)
	txt("F1  /  ESC     VOLVER",229,1018,40,GOLD,0,TITLE)
