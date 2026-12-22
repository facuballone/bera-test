extends RefCounted
const R=preload("res://core/roster.gd")
const Rider=preload("res://ui/nahu_poses.gd")

# Altura relativa a guardia, ancla horizontal en el recorte.
const H=[
	[1,.965,1,.99,.97,.65,.97,.98,.91,.97,.97,.96,.88,.68,.92,.77,.23,.67,.91,.99,.99,1,.99,.87,1,.96,.99,1,.98,.73,.96,.91,.95,.96,.98,1.11,.97,.62,.92,.69,.42,.50,.66,.61,.57,.72,.88,1.13,.955,.935,.96,.78,.93,.955],
	[1,.96,1,.98,.98,.72,.96,.98,.91,.97,.95,.95,.89,.71,.93,.80,.27,.74,.99,.99,.94,1,1,.99,1,.95,.99,.99,.98,.77,.98,.92,.96,.97,.97,1.12,.98,.65,.91,.66,.45,.52,.67,.62,.60,.74,.89,1.14,.99,.90,.94,.83,.77,.92],
	[.96,.9,.93,.96,.96,.67, .89,.95,1,.99,.99,.99, .69,.98,.62,.95,.54,1.07, .96,.8,.61,.235,.54,.66, .6,.67,.56,.8,.94,1.10, 1,.98,.93,.91,.98,.81, 1.055,.98,.94,.95,1.12,.98,1],
	Rider.HEIGHTS
]
const ANCHOR=[
	[.5,.5,.51,.50,.5,.49,.51,.39,.35,.37,.20,.26,.46,.34,.58,.48,.5,.5,.49,.39,.5,.5,.48,.36,.5,.5,.52,.5,.5,.5,.42,.45,.35,.22,.32,.5,.50,.50,.52,.5,.50,.5,.46,.34,.29,.43,.35,.31,.48,.386,.47,.48,.455,.47],
	[.5,.5,.5,.5,.5,.48,.5,.38,.34,.39,.24,.27,.44,.33,.55,.46,.5,.5,.50,.50,.40,.5,.5,.5,.5,.5,.5,.5,.5,.5,.43,.46,.33,.25,.34,.5,.50,.50,.52,.5,.50,.5,.44,.34,.29,.44,.34,.31,.50,.49,.49,.43,.31,.45],
	[.43,.46,.51,.48,.48,.53, .48,.43,.46,.35,.33,.26, .46,.46,.5,.46,.35,.5, .55,.52,.5,.5,.47,.5, .5,.34,.29,.46,.44,.42, .47,.44,.36,.36,.52,.445, .45,.5,.52,.3,.37,.45,.50],
	Rider.ANCHORS
]
static func index(f,t):
	var a=f.age
	if f.kind==R.NAHU:return Rider.current(f,t)
	if f.state=="held":
		return 14 if f.flash in [1,2] else 15
	if f.kind==R.ARI:return ari_index(f,t)
	match f.state:
		"idle":
			var seq=[0,24,25,1,25,24] if f.kind==0 else [0,0,24,25,1,25,24,0]
			return seq[int((t+f.kind*16)/(7+f.kind*3))%seq.size()]
		"walk","back":
			var k=int(a/(4+f.kind))%8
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
				"magnet":
					if r<.25:return 50
					if r<1:return 48
					if after<7:return 49
					return 50 if after<17 else 1
				"dash":
					if a<3:return 53
					if a<R.DASH_IN:return 51
					if r<1:return 48
					return 52 if after<5 else 53
				"overclock":return 20 if r<.83 else 21
				"ball":return 18 if r<0.5 else 19 if r<0.96 else 20 if after<14 else 31
				"drink":return 21 if r<0.4 else 22 if r<1 else 23
	return 0

static func ari_index(f,t):
	var a=f.age
	match f.state:
		"idle":return [0,0,6,1,6,0][int(t/6)%6]
		"walk":
			if a<7:return 0 if a<3 else 6
			return [3,2,0,2][int((a-7)/4)%4]
		"back":return [1,6,0,6][int(a/5)%4]
		"guard","block":return 5 if f.low_guard else 4
		"low":return 5
		"land":return 12 if f.lock<=4 else 6
		"recoil":return 18 if a<5 else 19
		"jump":
			if a<2:return 12
			if f.dy>15:return 13
			return 14 if f.dy>-18 else 15
		"hurt":return 18 if a<6 else 19
		"down":
			if a<4:return 18
			if f.y>0:return 20
			return 21 if f.lock>12 else 22 if f.lock>6 else 23
		"ko":return 21
		"win":return 17
		"clinch":
			for beat in R.HEAD_BEATS:
				if a<beat-6:return 33
				if a<beat-2:return 34
				if a<beat+3:return 35
			return 35
		"attack":
			var m=f.book[f.move]
			var r=float(a)/m.start
			var after=a-m.start-m.active
			if after>=m.end*.85 and f.move!="air":return 0
			match f.move:
				"jab":return 6 if r<1 else 7 if after<3 else 1
				"cross":
					if r<.55:return 6
					if after<1:return 8
					return 7 if after<8 else 6
				"snap":return 3 if r<.7 else 9 if after<3 else 10
				"kick":return 6 if r<.3 else 10 if r<1 else 11 if after<5 else 10
				"air":return 14 if r<1 else 16 if after<3 else 15
				"sweep","reap":
					if r<.6:return 24
					if after<3:return 26 if f.move=="reap" and r>=1 else 25
					return 24 if after<12 else 5
				"upper":return 27 if r<.65 else 28 if a<m.start+2 else 29 if after<6 else 28 if after<13 else 6
				"riff":return 30 if r<.4 else 31 if r<1 else 32 if after<7 else 31
				"headbang":return 6 if r<.5 else 33 if after<5 else 12 if after<17 else 6
				"salame":
					if r<.28:return 36
					if r<.60:return 37
					if r<1:return 38
					if a<m.start+4:return 39
					return 40 if after<10 else 41
	return 0
