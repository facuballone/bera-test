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
	for pair in [[KEY_Q,"magnet"],[KEY_E,"dash"],[KEY_R,"overclock"]]:
		m.game.reset(false)
		tap(pair[0])
		m.advance()
		check(m.game.p[0].move==pair[1],"Facu keyboard "+pair[1])
	m.mode=2
	for stage in 2:
		m.select_stage(stage)
		m.game.reset(false)
		m.repaint()
		var stable=true
		var bg=m.stage.illustration if stage==0 else m.stage
		var initial=bg.global_transform
		tap(KEY_W)
		tap(KEY_UP)
		for step in 65:
			m.advance()
			stable=stable and m.arena_view.global_transform==Transform2D.IDENTITY and bg.global_transform==initial
		check(stable and m.game.p[0].y==0 and m.game.p[1].y==0,"fixed camera "+str(stage))
	for pair in [[KEY_G,KEY_K,"upper"],[KEY_B,KEY_M,"reap"],[KEY_V,KEY_N,"sweep"]]:
		m.game.reset(false)
		tap(KEY_S)
		tap(KEY_DOWN)
		tap(pair[0])
		tap(pair[1])
		m.advance()
		check(m.game.p[0].move==pair[2] and m.game.p[1].move==pair[2],"keyboard "+pair[2])
	m.game.reset(false)
	tap(KEY_O)
	m.advance()
	check(m.game.p[1].move=="patience","J2 O activates Paciencia")
	m.mode=1
	m.game.reset(false)
	tap(KEY_R)
	m.advance()
	check(m.game.p[1].move=="patience","Joaco vs CPU R activates Paciencia")
	tap(KEY_F7)
	tap(KEY_DOWN)
	tap(KEY_LEFT)
	check(m.arena_view.chosen==53,"Joaco 54 poses")
	tap(KEY_UP)
	check(m.arena_view.chosen==53 and m.arena_view.count_poses()==54,"Facu 54 poses")
	tap(KEY_UP)
	check(m.arena_view.focus==3 and m.arena_view.count_poses()==66,"Nahu 66 poses")
	tap(KEY_UP)
	check(m.arena_view.focus==2 and m.arena_view.count_poses()==43,"Ari 43 poses")
	tap(KEY_ESCAPE)
	tap(KEY_ESCAPE)
	tap(KEY_D)
	check(m.pair==[2,1],"Ari on left")
	tap(KEY_ESCAPE)
	check(m.pair==[0,1],"cancel selection on pause")
	tap(KEY_ESCAPE)
	tap(KEY_K)
	tap(KEY_ENTER)
	check(m.game.lineup==[0,2],"Ari on right")
	for entry in [[KEY_Q,"riff"],[KEY_E,"headbang"],[KEY_R,"salame"]]:
		m.game.reset(false)
		tap(entry[0])
		m.advance()
		check(m.game.p[1].move==entry[1],"Ari J1 "+entry[1])
	tap(KEY_ESCAPE)
	tap(KEY_K)
	tap(KEY_RIGHT)
	tap(KEY_ENTER)
	check(m.game.lineup==[0,3] and m.mode==2 and m.game.p[1].state=="arrival","Nahu on right")
	tap(KEY_ENTER)
	check(m.game.wait==82 and m.game.p[1].state=="idle","skip arrival")
	for entry in [[KEY_U,"rebaje"],[KEY_I,"pedro"],[KEY_O,"corte"]]:
		m.game.reset(false)
		tap(entry[0])
		m.advance()
		check(m.game.p[1].move==entry[1],"Nahu J2 "+entry[1])
	m.game.reset(false)
	tap(KEY_P)
	m.advance()
	check(m.game.p[1].state=="rev","J2 taunt")
	tap(KEY_ESCAPE)
	tap(KEY_J)
	tap(KEY_A)
	tap(KEY_ENTER)
	check(m.game.lineup==[3,2],"Nahu on left vs Ari")
	m.game.reset(false)
	tap(KEY_T)
	m.advance()
	check(m.game.p[0].state=="rev","J1 taunt")
	m.game.reset(false)
	tap(KEY_Q)
	m.advance()
	for i in 12:m.advance()
	tap(KEY_Q)
	m.advance()
	check(m.game.p[0].move=="retorno","Q twice")
	m.game.reset(false)
	key(KEY_E)
	for i in 12:m.advance()
	key(KEY_E,false)
	check(m.game.p[0].move=="pedro_alto","hold E")
	m.game.reset(false)
	tap(KEY_E)
	for i in 12:m.advance()
	check(m.game.p[0].move=="pedro","tap E")
	tap(KEY_ESCAPE)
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
		for index in [JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_Y]:
			var press=InputEventJoypadButton.new()
			press.device=0
			press.button_index=index
			press.pressed=true
			Input.parse_input_event(press)
		var trigger=InputEventJoypadMotion.new()
		trigger.device=1
		trigger.axis=JOY_AXIS_TRIGGER_RIGHT
		trigger.axis_value=.9
		Input.parse_input_event(trigger)
		Input.flush_buffered_events()
		check((m.input.read(0,[0,1])&72)==72 and (m.input.read(1,[0,1])&2048)!=0,"virtual pad down + Y and RT")
		var rb=InputEventJoypadButton.new()
		rb.device=0
		rb.button_index=JOY_BUTTON_RIGHT_SHOULDER
		rb.pressed=true
		Input.parse_input_event(rb)
		trigger=trigger.duplicate()
		trigger.device=0
		trigger.axis=JOY_AXIS_TRIGGER_LEFT
		Input.parse_input_event(trigger)
		Input.flush_buffered_events()
		check((m.input.read(0,[0,1])&1536)==1536,"virtual pad RB and LT")
		rb=rb.duplicate()
		rb.button_index=JOY_BUTTON_RIGHT_STICK
		Input.parse_input_event(rb)
		Input.flush_buffered_events()
		check(m.input.read(0,[0,1])&4096,"virtual pad R3")
	quit(fails)
