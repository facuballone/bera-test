extends SceneTree
var m
var g
var slot=0

func _init():
	call_deferred("run")

func setup(pair,d,stage=0):
	m.select_stage(stage)
	m.pair=pair
	m.mode=2
	m.start_match()
	g=m.game
	slot=pair.find(2)
	g.reset(false)
	g.tick=60
	for f in g.p:
		f.x=960+(f.id*2-1)*d*.5
		f.energy=100.0

func play(n,bits=0):
	for i in n:
		g.step([bits,0] if slot==0 else [0,bits])
		m.arena_view.update_fx(g)

func snap(label):
	m.repaint()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	var err=img.save_png(ProjectSettings.globalize_path("res://../capturas/")+label+".png")
	print(label," ",img.get_size()," ",err)
	if err!=OK:quit(1)

func run():
	root.borderless=true
	root.size=Vector2i(1920,1080)
	m=load("res://main.tscn").instantiate()
	m.autopilot=true
	root.add_child(m)
	m.command(KEY_D)
	await snap("55-selector-ari")
	m.command(KEY_F1)
	await snap("56-ayuda-ari")
	m.command(KEY_ESCAPE)
	setup([2,1],1010)
	play(28,512)
	await snap("57-riff")
	setup([0,2],281,1)
	play(18,1024)
	await snap("58-agarre")
	play(5)
	await snap("59-cabezazo")
	play(20)
	await snap("60-headbanging")
	play(20)
	await snap("61-tercero")
	setup([2,0],518)
	play(10,2048)
	await snap("62-carga-salamazo")
	play(13)
	await snap("63-salamazo")
	play(19)
	await snap("64-vuelo")
	setup([2,1],373,1)
	play(10,128)
	await snap("65-rodillazo")
	setup([1,2],565)
	play(19,5)
	play(12,64)
	await snap("66-voladora")
	setup([2,1],850)
	play(10,2)
	await snap("67-carrera")
	setup([2,0],380,1)
	play(18,264)
	await snap("68-barrida-ari")
	setup([1,2],492,1)
	play(21,2048)
	await snap("69-salamazo-inverso")
	setup([2,1],710)
	play(58)
	await snap("70-guardia")
	quit()
