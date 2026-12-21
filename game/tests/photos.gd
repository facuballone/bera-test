extends SceneTree
var m
var g
func _init():
	call_deferred("run")
func scene_at(d):
	m.start_match()
	g=m.game
	g.reset(false)
	g.tick=48
	g.p[0].x=960-d*.5
	g.p[1].x=960+d*.5
	for f in g.p:f.energy=100.0
	m.debug=false
func advance(n,a=0,b=0):
	for i in n:
		g.step([a,b])
		m.arena_view.update_fx(g)
func snap(label):
	m.repaint()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	var error=img.save_png(ProjectSettings.globalize_path("res://../capturas/")+label+".png")
	print(label," ",img.get_size()," ",error)
func run():
	root.borderless=true
	root.size=Vector2i(1920,1080)
	m=load("res://main.tscn").instantiate()
	root.add_child(m)
	m.autopilot=true
	await snap("22-menu-ranelagh")
	m.command(KEY_ENTER)
	g=m.game
	advance(132)
	await snap("23-ranelagh")
	scene_at(980)
	advance(31,512)
	await snap("24-ranelagh-rayo")
	scene_at(780)
	advance(16,512)
	advance(21,0,4)
	await snap("25-ranelagh-salto")
	scene_at(400)
	advance(18,0,256)
	await snap("26-ranelagh-impacto")
	m.command(KEY_ESCAPE)
	m.command(KEY_TAB)
	await snap("27-pausa-practica")
	m.command(KEY_ESCAPE)
	assert(m.stage_index==0)
	m.screen="menu"
	m.game=m.B.new()
	m.command(KEY_TAB)
	await snap("01-inicio")
	m.command(KEY_F1)
	await snap("02-controles")
	m.command(KEY_ESCAPE)
	m.command(KEY_ENTER)
	g=m.game
	advance(132)
	await snap("03-guardias")
	scene_at(972)
	advance(29,512)
	await snap("04-rayo")
	scene_at(340)
	advance(29,2048)
	await snap("05-error")
	scene_at(860)
	advance(64,1024,1024)
	await snap("06-potenciadores")
	scene_at(808)
	advance(34,0,1024)
	await snap("07-trago")
	scene_at(860)
	advance(60,0,512)
	await snap("08-captura")
	advance(40)
	await snap("09-patada")
	advance(20)
	await snap("10-esfera")
	advance(12)
	await snap("21-apertura")
	advance(4)
	await snap("11-expulsion")
	scene_at(390)
	advance(16,256)
	await snap("12-impacto")
	m.command(KEY_F2)
	await snap("13-cajas")
	scene_at(300)
	g.wins[1]=1
	g.p[0].hp=34
	advance(160,0,64)
	await snap("14-final")
	m.command(KEY_ENTER)
	assert(m.game.wins==[0,0] and m.game.phase=="intro")
	m.command(KEY_F7)
	await snap("15-visor")
	m.command(KEY_ESCAPE)
	scene_at(780)
	advance(16,512)
	advance(21,0,4)
	await snap("16-salto")
	scene_at(355)
	advance(15,256,16)
	await snap("17-bloqueo")
	scene_at(320)
	advance(36,0,256)
	await snap("18-caida")
	scene_at(320)
	advance(61,0,256)
	await snap("19-recuperacion")
	scene_at(960)
	advance(26,0,512)
	await snap("20-lanzamiento")
	quit()