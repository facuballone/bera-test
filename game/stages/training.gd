extends "res://ui/ink.gd"
var light=false
func _ready():
	var panel=ColorRect.new()
	panel.size=Vector2(2560,1440)
	panel.position=Vector2(-320,-180)
	panel.show_behind_parent=true
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var material_bg=ShaderMaterial.new()
	material_bg.shader=preload("res://stages/mat.gdshader")
	panel.material=material_bg
	add_child(panel)
	z_index=-3

func change():
	light=not light
	get_child(0).material.set_shader_parameter("bright",light)
	queue_redraw()

func _draw():
	var c=Color("d1eeff24")
	var dark=Color("03142448")
	for i in range(-12,13):
		var x=960+110*i
		line(x,-180,x,722,dark,3)
		line(x+2,-180,x+2,722,c,1)
		line(x,722,960+i*202,1080,Color("adcaef33"),2)
	for j in range(-158,723,110):
		line(-320,j,2240,j,dark,3)
		line(-320,j+2,2240,j+2,c,1)
	for y in [745,776,818,877,961,1075]:
		line(-320,y,2240,y,c,2)
	slab(-320,700,2560,23,Color("122336"))
	slab(-320,703,2560,4,Color("89a6b6"))
	for i in [-1,1]:
		var x=960+i*770
		slab(x-8,-180,16,880,Color("0c1e3155"))
		for j in range(-184,700,46):
			slab(x-7,j,14,24,Color("ffc95b80"),-7*i)
		var point=Vector2(960+795*i,FLOOR_Y)
		line(x,723,point.x,point.y,Color("ffc65caa"),5)
		for j in 6:
			slab(960+i*(809+18*j),861,11,31,GOLD,12)
		for j in 8:
			var h=14 if j%2 else 28
			var px=960+i*j*100
			line(px,888,px,888+h,Color("d7e3eaab"),3)
			if j%2==0 and j!=0:txt("%02d"%j,px,945,23,Color("aac5d9b0"),1)
	line(165,879,1755,879,Color("d7e3ea80"),4)
	line(960,722,960,969,Color("e3efff90"),5)
	for i in [-1,1]:
		line(960+i*27,900,960+i*54,926,PAPER,6)
		line(960+i*54,926,960+i*27,950,PAPER,6)
	var mark=Color("d9eeff35")
	ring(Vector2(960,452),162,mark,6)
	ring(Vector2(960,452),176,mark,3,0.2,2.75)
	ring(Vector2(960,452),176,mark,3,PI+0.2,2.75)
	txt("01",953,511,194,mark,1,TITLE)
	txt("ENTRENAMIENTO",960,557,29,mark,1)
	for y in [282,612]:
		for x in range(300,1700,220):
			line(x-6,y,x+6,y,c,3)
			line(x,y-6,x,y+6,c,3)

func frame(z,_tick,_x1,_x2):
	scale=Vector2.ONE*z
	position=Vector2(960,FLOOR_Y)*(1-z)
