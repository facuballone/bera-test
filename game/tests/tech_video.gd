extends SceneTree

# Captura determinista en Godot. Solo los rótulos y la repetición lenta son del video.
var m
var g
var folder
var frame_no=0
var title=""
var subtitle=""
var repeat_frames=1

func _init():
	call_deferred("record")

func legend():
	m.slab(591,176,738,100,m.INK,14)
	m.slab(591,176,9,100,m.RED,14)
	m.txt(title,960,221,44,m.PAPER,1,m.TITLE)
	m.txt(subtitle,960,258,29,m.CYAN,1)

func setup(distance,name,description,stage=0):
	title=name
	subtitle=description
	repeat_frames=1
	m.select_stage(stage)
	m.start_match()
	g=m.game
	g.reset(false)
	g.tick=48
	g.p[0].energy=100.0
	g.p[0].x=960-distance*.5
	g.p[1].x=960+distance*.5

func step(bits=0):
	g.step([bits,0])
	m.arena_view.update_fx(g)
	m.repaint()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	for j in repeat_frames:
		var err=img.save_jpg(folder.path_join("%04d.jpg"%frame_no),.96)
		if err!=OK:
			push_error("No se pudo escribir el cuadro %d"%frame_no)
			quit(1)
			return
		frame_no+=1

func play(n,bits=0):
	for i in n:await step(bits if i==0 else 0)

func record():
	root.borderless=true
	root.size=Vector2i(1280,720)
	folder=OS.get_temp_dir().path_join("aml-video-v4/frames")
	DirAccess.make_dir_recursive_absolute(folder)
	m=load("res://main.tscn").instantiate()
	root.add_child(m)
	m.autopilot=true
	m.draw.connect(legend)
	setup(596,"Q    /    PUÑO ELECTROMAGNÉTICO","25 de energía    ·    Golpe a media distancia")
	await play(31)
	await play(64,512)
	setup(596,title,"Repetición a media velocidad")
	repeat_frames=2
	await play(45,512)
	setup(680,"E    /    GLITCH DASH","32 de energía    ·    Cruce y codazo",1)
	await play(28)
	await play(63,1024)
	setup(680,title,"Repetición a media velocidad",1)
	repeat_frames=2
	await play(43,1024)
	setup(333,"R    /    OVERCLOCK","40 de energía    ·    Réplicas durante 5 segundos")
	await play(27)
	await play(64,2048)
	repeat_frames=2
	await play(45,64)
	setup(700,"R    /    E   →   F   →   V   →   G   →   Q","Los tres poderes en una cadena    ·    Velocidad normal")
	await play(24)
	await play(54,2048)
	for bits in [1024,32,128,64,512]:
		await step(bits)
		for k in 48:
			if g.p[0].hit and g.p[0].state=="attack" and not g.stop:break
			await step()
	await play(20)
	print("Contactos ",g.p[0].combo+g.p[0].echo_hits,", daño ",g.p[0].total)
	if g.p[0].combo+g.p[0].echo_hits!=10:
		quit(1)
		return
	await play(41)
	print("Cuadros ",frame_no)
	quit()
