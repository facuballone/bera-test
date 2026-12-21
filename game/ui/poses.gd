extends RefCounted

# Altura relativa a guardia, ancla horizontal en el recorte.
const H=[
	[1,.965,1,.99,.97,.65,.97,.98,.91,.97,.97,.96,.88,.68,.92,.77,.23,.67,.91,.99,.99,1,.99,.87,1,.96,.99,1,.98,.73,.96,.91,.95,.96,.98,1.11,.97,.62,.92,.69,.42,.50,.66,.61,.57,.72,.88,1.13],
	[1,.96,1,.98,.98,.72,.96,.98,.91,.97,.95,.95,.89,.71,.93,.80,.27,.74,.99,.99,.94,1,1,.99,1,.95,.99,.99,.98,.77,.98,.92,.96,.97,.97,1.12,.98,.65,.91,.66,.45,.52,.67,.62,.60,.74,.89,1.14,.99,.90,.94,.83,.77,.92]
]
const ANCHOR=[
	[.5,.5,.51,.50,.5,.49,.51,.39,.35,.37,.20,.26,.46,.34,.58,.48,.5,.5,.49,.39,.5,.5,.48,.36,.5,.5,.52,.5,.5,.5,.42,.45,.35,.22,.32,.5,.50,.50,.52,.5,.50,.5,.46,.34,.29,.43,.35,.31],
	[.5,.5,.5,.5,.5,.48,.5,.38,.34,.39,.24,.27,.44,.33,.55,.46,.5,.5,.50,.50,.40,.5,.5,.5,.5,.5,.5,.5,.5,.5,.43,.46,.33,.25,.34,.5,.50,.50,.52,.5,.50,.5,.44,.34,.29,.44,.34,.31,.50,.49,.49,.43,.31,.45]
]
static func index(f,t):
	var a=f.age
	match f.state:
		"idle":
			var seq=[0,24,25,1,25,24] if f.id==0 else [0,0,24,25,1,25,24,0]
			return seq[int((t+f.id*16)/(7+f.id*3))%seq.size()]
		"walk","back":
			var k=int(a/(4+f.id))%8
			return [0,26,2,27,28,3,1,25][k if f.state=="walk" else 7-k]
		"low":return 5
		"guard","block":return 5 if f.low_guard else 4
		"recoil":return 30 if f.y==0 else 37
		"jump":
			if a<2:return 29
			if f.dy>24:return 36
			if f.dy>18:return 12
			if f.dy>-19:return 37
			return 38
		"land":return 29
		"hurt":return 14 if a<7 else 15
		"error":return 15
		"ko":return 16
		"down":
			if f.fall in ["sweep","reap"]:
				if a<4:return 15
				if a<11:return 39
				if a<16:return 40
				if f.lock>11:return 16
				return 41 if f.lock>6 else 17
			if f.fall=="upper" and f.y>0:return 14 if a<4 and f.y<190 else 39
			if a<6:return 14
			if f.y>0:return 39
			if f.lock>14:return 40
			if f.lock>9:return 16
			return 41 if f.lock>5 else 17
		"win":return 35
		"capture":
			if a<15:return 20
			if a<32:return 1
			if a<42:return 32
			if a<50:return 9
			if a<54:return 33
			if a<66:return 10
			if a<73:return 34
			return 1
		"attack":
			var m=f.book[f.move]
			var r=float(a)/m.start
			var after=a-m.start-m.active
			if f.move in ["sweep","reap"]:
				if r<.53:return 42
				if r<1:return 43
				if after<4:return 43 if f.move=="sweep" else 44
				if after<m.end*.53:return 43
				return 42 if after<m.end*.83 else 5
			if f.move=="upper":
				if r<.65:return 45
				if after<0 and f.age<m.start+2:return 46
				if after<6:return 47
				if after<m.end*.5:return 46
				return 31 if after<m.end*.73 else 1
			if f.move=="patience":
				if r<1:return 48
				if after<0:return 49
				return 53 if after<16 else 1
			if f.move=="shoulder":
				if r<.5:return 50
				if r<1:return 51
				if after<5:return 52
				return 53 if after<m.end*.8 else 1
			if after>m.end*0.8 and f.move!="air":return 25
			match f.move:
				"jab","cross":
					if r<0.6:return 6 if f.move=="cross" else 1
					if r<1:return 30
					if after<3:return 7 if f.move=="jab" else 8
					return 31 if f.move=="cross" else 30
				"snap","kick":
					if r<0.28:return 1
					if r<0.55:return 32
					if r<0.79:return 9
					if r<1:return 33
					if after<4:return 10 if f.move=="snap" else 11
					return 34 if after>m.end*0.45 else 33
				"air":return 13 if r>=1 and after<4 else 37 if f.y>242 else 12
				"ray":return 18 if r<0.93 else 19 if after<15 else 24
				"error":return 22 if r<0.8 else 18 if r<1 else 23 if after<15 else 31
				"boost":return 20 if r<0.75 else 21
				"ball":return 18 if r<0.5 else 19 if r<0.96 else 20 if after<14 else 31
				"drink":return 21 if r<0.4 else 22 if r<1 else 23
	return 0