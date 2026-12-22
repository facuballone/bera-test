extends RefCounted

const R=preload("res://core/roster.gd")
# Cada fila es una hoja de seis poses. Mantener pies de apoyo y ejes de rueda
# en el mismo punto al pasar de un recorte al siguiente.
const HEIGHTS=[
	.98,.935,.928,.968,.977,.682,
	.95,.95,.95,.96,.99,.918,
	.65,.97,.62,.69,.96,.65,
	.99,.84,.64,.21,.56,.59,
	.68,.65,.64,.84,.94,1.04,
	.97,.902,.897,.98,.98,.975,
	.98,.945,.98,1.04,.948,.962,
	.91,.656,.864,.725,.857,.623,
	.986,.978,.925,1,1,1,
	1,1,1.15,1.014,.964,.783,
	.657,.924,.745,.847,1.012,1.014
]
const ANCHORS=[
	.475,.475,.48,.49,.5,.50,
	.471,.42,.40,.388,.405,.218,
	.5,.418,.51,.399,.482,.503,
	.5,.45,.5,.5,.5,.5,
	.478,.357,.311,.46,.457,.44,
	.414,.385,.47,.348,.198,.335,
	.295,.286,.297,.356,.285,.347,
	.446,.482,.405,.36,.331,.476,
	.44,.445,.463,.475,.483,.50,
	.53,.469,.474,.476,.478,.44,
	.45,.45,.45,.47,.45,.45
]

static func intro_pose(age):
	if age<24:return 62
	if age<40:return 63
	if age<48:return 61
	if age<56:return 65
	if age<62:return 58
	if age<69:return 57
	if age<75:return 56
	if age<80:return 55
	if age<88:return 54
	if age<94:return 48
	if age<103:return 51
	return 48

static func current(f,t):
	var a=f.age
	match f.state:
		"arrival":return intro_pose(a)
		"idle":return [0,0,1,1,0,0][int(t/5)%6]
		"walk":return [0,2,2,1,0,3][int(a/4)%6]
		"back":return [3,3,0,1,2,0][int(a/4)%6]
		"guard","block":return 5 if f.low_guard else 4
		"low":return 24
		"jump":
			if a<2:return 12
			return 13 if f.dy>16 else 14 if f.dy>-17 else 16
		"land":return 17 if a<4 else 12
		"recoil","hurt":return 18 if a<6 else 19
		"held":return 18 if f.flash in [1,2] else 19
		"down":
			if a<5:return 18
			if f.y>0:return 20
			return 21 if f.lock>14 else 22 if f.lock>7 else 23
		"ko":return 21
		"win":return 48 if a<12 else 51 if a<33 else 52 if a<53 else 53
		"rev":
			if a<6 or a>47:return 48
			return 50 if a in range(12,20) or a in range(29,40) else 49
		"attack":return strike(f)
	return 0

static func strike(f):
	var a=f.age
	var m=f.book[f.move]
	var after=a-m.start-m.active
	var u=float(a)/m.start
	match f.move:
		"jab","cross":
			if u<.65:return 6 if f.move=="cross" else 1
			if u<1:return 7 if f.move=="cross" else 0
			if after<3:return 7 if f.move=="jab" else 8
			return 6 if after<10 else 1
		"snap","kick":
			if u<.31:return 1
			if u<1:return 35 if f.move=="snap" else 10
			if after<3:return 9 if f.move=="snap" else 11
			return 35 if after<10 else 1
		"air":return 14 if u<1 else 15 if after<3 else 16
		"sweep","reap":
			if u<.56:return 24
			if u<1:return 25
			if after<4:return 25 if f.move=="sweep" else 26
			return 24 if after<13 else 5
		"upper":
			if u<.68:return 27
			if a<m.start+2:return 28
			return 29 if after<6 else 28 if after<13 else 1
		"rebaje":
			if a<3:return 30
			if a<11:return 31
			return 32 if a<=R.REBAJE_LAST else 3
		"retorno":
			if a<3:return 32
			if u<1:return 33
			return 34 if after<4 else 35 if after<13 else 1
		"pedro","pedro_alto":
			if a<4:return 1
			if a<R.PEDRO_HOLD:return 36
			if f.move=="pedro":
				return 36 if u<1 else 37 if after<4 else 35 if after<12 else 1
			if a<20:return 38
			if a<26:return 39
			return 40 if after<4 else 41 if after<15 else 1
		"corte":
			if a<3:return 55
			if a<7:return 56
			if a<11:return 57
			if a<14:return 58
			if a<R.BIKE_MOUNT:return 59
			if a<21:return 61
			if a<29:return 62
			if a<34:return 63
			if a<R.BIKE_JUMP:return 64
			if a<41:return 42
			if a<46:return 43
			if a<53:return 44
			if a<56:return 45
			if a<R.BIKE_LAND:return 46
			if a<71:return 47
			if a<76:return 58
			if a<80:return 57
			if a<84:return 56
			return 55 if a<88 else 54
	return 0
