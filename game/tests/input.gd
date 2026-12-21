extends SceneTree
var m
var fails=0
func _init():call_deferred("run")
func check(ok,msg):
	print("OK " if ok else "FAIL ",msg)
	if not ok:fails+=1
func key(k,down=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func tap(k):
	key(k)
	key(k,false)
func run():
	m=load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	check(m.stage_index==0 and m.stage.visible,"Ranelagh por defecto")
	tap(KEY_TAB)
	check(m.stage_index==1 and not m.stages[0].visible,"Tab a práctica")
	var pad_x=InputEventJoypadButton.new()
	pad_x.button_index=JOY_BUTTON_X
	pad_x.pressed=true
	m._input(pad_x)
	check(m.stage_index==0,"X del mando cambia fondo")
	var click=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.pressed=true
	click.position=Vector2(1100,650)
	m._input(click)
	check(m.stage_index==1,"mouse práctica")
	click.position=Vector2(803,650)
	m._input(click)
	check(m.stage_index==0,"mouse Ranelagh")
	tap(KEY_RIGHT)
	tap(KEY_UP)
	tap(KEY_ENTER)
	check(m.mode==1 and m.level==2 and m.screen=="play","Joaco vs Facu CPU difícil")
	m.game.reset(false)
	tap(KEY_E)
	m.advance()
	check(m.game.p[1].move=="drink","J1 controls Joaco")
	tap(KEY_ESCAPE)
	tap(KEY_TAB)
	check(m.stage_index==1 and m.screen=="pause","pause preview")
	tap(KEY_ESCAPE)
	check(m.stage_index==0 and m.game.p[1].move=="drink","cancel pause preserves stage and fight")
	tap(KEY_ESCAPE)
	tap(KEY_TAB)
	tap(KEY_RIGHT)
	tap(KEY_ENTER)
	check(m.stage_index==1 and m.screen=="play","confirm practice")
	m.game.reset(false)
	tap(KEY_F)
	tap(KEY_K)
	m.advance()
	check(m.game.p[0].move=="jab" and m.game.p[1].move=="cross","two keyboard maps")
	tap(KEY_F2)
	tap(KEY_F3)
	var t=m.game.tick
	await physics_frame
	await physics_frame
	check(m.frozen and m.debug and t==m.game.tick,"debug pause")
	tap(KEY_F4)
	check(m.game.tick==t+1,"step")
	tap(KEY_F5)
	check(m.game.phase=="intro" and not m.frozen,"reset")
	tap(KEY_F1)
	check(m.help,"help")
	tap(KEY_ESCAPE)
	tap(KEY_F7)
	tap(KEY_RIGHT)
	tap(KEY_DOWN)
	check(m.arena_view.chosen==1 and m.arena_view.focus==1,"viewer")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	tap(KEY_RIGHT)
	tap(KEY_ENTER)
	check(m.screen=="play" and m.mode==0,"Facu vs Joaco CPU")
	m.game.reset(false)
	tap(KEY_Q)
	m.advance()
	check(m.game.p[0].move=="ray","ray via physical Q")
	print("Real pads ",Input.get_connected_joypads())
	if Input.get_connected_joypads().size()==0:
		for i in 2:
			
			var btn=InputEventJoypadButton.new()
			btn.device=i
			btn.button_index=JOY_BUTTON_LEFT_SHOULDER if i==0 else JOY_BUTTON_Y
			btn.pressed=true
			Input.parse_input_event(btn)
		Input.flush_buffered_events()
		check((m.input.read(0,[0,1])&16) and (m.input.read(1,[0,1])&64),"two virtual pads")
		
	quit(fails)