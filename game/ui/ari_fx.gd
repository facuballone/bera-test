extends "res://ui/tech.gd"

# La onda viaja centrada sobre la caja de Riff. El ritmo lo marca el simulador.
func wave(pos,face,t):
	glow(pos,191,Color("a02cffbd"))
	draw_set_transform(pos,0,Vector2(face,1))
	for i in 26:
		var x=-i*8
		var amp=(1.0-i/26.0)*(.16+.84*abs(sin(i*.54+t*.35)))*87
		slab(x,-amp,5,amp*2,Color(VIOLET if i%3 else PAPER,1.0-i/26.0))
	for k in 3:
		var points=PackedVector2Array()
		for i in 25:
			var u=(i-12)/12.0
			points.append(Vector2(36-k*23-u*u*50,u*(117-k*15)))
		draw_polyline(points,Color("6d06b9"),16-k*3,true)
		draw_polyline(points,VIOLET,11-k*3,true)
		draw_polyline(points,Color(PAPER,1-k*.28),5-k,true)
	draw_set_transform(Vector2.ZERO)

func ari_fx(f,pos,idx,t):
	if f.state=="walk" and f.age>=7:
		for i in 7:
			var y=sin(i*31)*121-225
			var x=-f.face*(118+fposmod(t*16+41*i,144))
			slab(pos.x+x,pos.y+y,-f.face*64,3,Color(VIOLET,.53),8)
	if idx in [31,32]:
		var pt=pos+Vector2(f.face*61,-265)
		glow(pt,280,Color("9526fe87"))
		for j in 3:
			ring(pt,155+fposmod(8*t+j*51,143),Color(VIOLET,.73-j*.1),5,t*.11+j*2,1.24)
	if f.state=="clinch":
		for beat in R.HEAD_BEATS:
			if abs(f.age-beat)<=2:
				var pt=pos+Vector2(f.face*139,-400)
				glow(pt,140,Color("cb62ff8c"))
				for i in 6:
					var v=Vector2(f.face,-.57+i*.13)
					draw_line(pt-v*201,pt-v*72,Color(VIOLET,.85),5,true)
	if idx in [39,40]:
		var pivot=pos+Vector2(-f.face*40,-239)
		draw_set_transform(pivot,0,Vector2(f.face,1))
		for j in 4:
			var radius=465-j*19
			var start=-.29 if idx==39 else -1.02
			ring(Vector2.ZERO,radius,Color(PAPER if j==1 else VIOLET,.82-j*.12),10-j*2,start,.66)
		draw_set_transform(Vector2.ZERO)
	if idx in [7,8,9,11,16,25,26,28,29] and f.state=="attack":
		var move=f.book[f.move]
		if f.age>=move.start and f.age<move.start+move.active:
			var tip=pos+Vector2(f.face*move.reach,-move.high)
			for j in 3:
				var offset=Vector2(0,j*13)
				draw_line(tip+offset,tip+offset-Vector2(f.face*(88+18*j),-35 if idx in [9,28,29] else 17),Color(VIOLET,.8),6-j,true)
