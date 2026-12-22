extends RefCounted

# Sólo movimiento y decisiones de los especiales. El contacto, el costo y la
# interrupción usan el mismo simulador que los demás luchadores.
const R=preload("res://core/roster.gd")

static func approach(arena,f,other,distance):
	# No seguir al rival si ya cruzó ni empujarlo con la moto.
	var gap=maxf(0.0,(other.x-f.x)*f.face-arena.BODY_GAP)
	f.x=clampf(f.x+f.face*minf(distance,gap),arena.MIN_X,arena.MAX_X)

static func stride(t,frames,length):
	return length*(smoothstep(0,frames,t)-smoothstep(0,frames,t-1))

static func ride_progress(age):
	var speed_up=smoothstep(R.BIKE_MOUNT,R.BIKE_JUMP-3,age)
	var jump=smoothstep(R.BIKE_JUMP-2,52,age)
	return .62*speed_up+.38*jump

static func attack_step(arena,f,other):
	var t=f.age
	match f.move:
		"rebaje":
			var previous=f.x
			f.x=clampf(f.x-f.face*stride(t,R.REBAJE_TURN,R.REBAJE_BACK),arena.MIN_X,arena.MAX_X)
			f.retreated+=absf(previous-f.x)
			if t==4:arena.event("dust",f.x,0,f.id)
			if t>=R.REBAJE_TURN and t<=R.REBAJE_LAST and f.queue=="rebaje":
				# Sólo una segunda pulsación. Mantener Q no dispara la vuelta.
				return arena.start(f,"retorno")
		"retorno":
			# Desde la pared no se puede ganar una zancada completa gratis.
			var distance=R.REBAJE_FORWARD-R.REBAJE_BACK+f.retreated
			approach(arena,f,other,stride(t,f.book.retorno.start,distance))
		"pedro":
			if (f.keys&arena.SECOND_SPECIAL)==0:f.holding_kick=false
			if t==R.PEDRO_HOLD and f.holding_kick:
				# Es la misma patada. Conserva preparación, costo y recarga.
				f.move="pedro_alto"
		"corte":
			if t==R.BIKE_MOUNT:
				f.ride_length=clampf((other.x-f.x)*f.face-251,0.0,R.BIKE_TRAVEL)
			if t>=R.BIKE_MOUNT and t<=52:
				approach(arena,f,other,(ride_progress(t)-ride_progress(t-1))*f.ride_length)
			if t==R.BIKE_JUMP:f.bike_x=f.x
			if t>=R.BIKE_JUMP and t<=R.BIKE_LAND:
				# Trayectoria compartida por la ilustración y su caja vulnerable.
				var u=float(t-R.BIKE_JUMP)/(R.BIKE_LAND-R.BIKE_JUMP)
				f.y=4.0*241*u*(1.0-u)
				if t==R.BIKE_LAND:arena.event("dust",f.x,0,f.id)
	return false

static func boot_height(f):
	# El talón desciende hasta alcanzar a quien se cubre abajo.
	var m=f.book[f.move]
	var u=clampf(float(f.age-m.start)/(m.active-1),0.0,1.0)
	return lerpf(454,300,u) if f.move=="pedro_alto" else lerpf(234,108,u)
