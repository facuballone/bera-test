extends "res://ui/ink.gd"

const VIEW=preload("res://stages/ranelagh.png")
const LEAVES=[Color("f2962a"),Color("c65318"),Color("ffc653"),Color("bf6c24")]
var light=false
var tick=0
var illustration:Sprite2D

func _ready():
	z_index=-3
	illustration=Sprite2D.new()
	illustration.texture=VIEW
	illustration.centered=false
	illustration.show_behind_parent=true
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://stages/sunset.gdshader")
	illustration.material=paint
	add_child(illustration)

func change():
	light=not light
	illustration.material.set_shader_parameter("lift",light)

func frame(z,t,x1,x2):
	# La calle queda anclada al suelo y el puente se mueve menos que los luchadores.
	tick=t
	var width=1980.0+660.0*(z-.85)
	var factor=width/VIEW.get_width()
	var drift=clampf((960.0-(x1+x2)*.5)*.033,-24.0,24.0)
	illustration.scale=Vector2.ONE*factor
	illustration.position=Vector2((1920-width)*.5+drift,1080-VIEW.get_height()*factor)
	queue_redraw()

func _draw():
	var seconds=tick/60.0
	for i in 25:
		var speed=32.0+(i*19)%54
		var y=fposmod(i*151.0+seconds*speed,1000.0)-80
		var x=fposmod(i*337.0-seconds*speed*.63+sin(seconds*1.7+i)*39,2170)-110
		if y>850 or (x>725 and x<1195 and y>292 and y<460):continue
		var a=sin(seconds*2.2+i)*.92-.3
		var v=Vector2.from_angle(a)*(5+i%5)
		var h=v.orthogonal()*(.12+.28*absf(sin(i+seconds*3)))
		var p=Vector2(x,y)
		var color=LEAVES[i%4]
		color.a=.83*(1.0-smoothstep(777,850,y))
		draw_colored_polygon(PackedVector2Array([p-v,p+h,p+v,p-h]),color)
		draw_line(p-v,p+v,Color(.36,.13,.04,color.a),1,true)
	for i in 33:
		var y=fposmod(i*73.0-seconds*11,810)
		var x=fposmod(i*317.0-seconds*14+sin(seconds+i)*12,1920)
		draw_circle(Vector2(x,y),1.2+i%2,Color(1,.88,.52,.32+.25*sin(seconds*2+i)))