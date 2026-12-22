extends "res://ui/hud.gd"
const B=preload("res://core/battle.gd")
const Brain=preload("res://core/cpu.gd")
const Controls=preload("res://core/controls.gd")
const STAGES=[preload("res://stages/ranelagh.gd"),preload("res://stages/training.gd")]
const Ring=preload("res://ui/ring.gd")
var stage_index=0
var old_stage=0
var stages=[]
var stage
var arena_view=Ring.new()
var score=preload("res://ui/hud.gd").new()
var input=Controls.new()
var cpu=Brain.new()
var game=B.new()
var pair=[B.R.FACU,B.R.JOACO]
var old_pair=[]
var screen="menu"
var mode=0
var level=1
var debug=false
var frozen=false
var help=false
var preview=false
var speed_index=2
var pulse=0
var autopilot=false

func _ready():
	for scene in STAGES:
		var background=scene.new()
		stages.append(background)
		add_child(background)
	select_stage(0)
	# Los saltos pasan delante de las barras sin mover la cámara.
	score.z_index=-2
	add_child(score)
	score.draw.connect(draw_score)
	arena_view.z_index=-1
	add_child(arena_view)
	repaint()

func select_stage(index):
	stage_index=posmod(index,STAGES.size())
	stage=stages[stage_index]
	for background in stages:
		background.visible=background==stage

func pause_match():
	old_pair=pair.duplicate()
	old_stage=stage_index
	old_mode=mode
	old_level=level
	screen="pause"

func cycle_fighter(slot,direction):
	var size=B.R.PEOPLE.size()
	var choice=posmod(pair[slot]+direction,size)
	if choice==pair[1-slot]:
		choice=posmod(choice+direction,size)
	pair[slot]=choice
	repaint()

func draw_score():
	if screen=="play" and arena_view.focus<0 and not help:
		score.bars(game,mode)

func repaint():
	stage.frame(game.tick)
	arena_view.show_echo(game,screen=="play")
	score.queue_redraw()
	arena_view.position=Vector2(sin(game.tick*4+arena_view.shake),cos(arena_view.shake*3))*arena_view.shake
	arena_view.queue_redraw()
	queue_redraw()

func start_match():
	screen="play"
	game=B.new(pair)
	cpu=Brain.new()
	score.trail=[1.0,1.0]
	frozen=false
	arena_view.fx.clear()
	arena_view.shake=0
	input.taps=[0,0]
	repaint()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and screen=="play" and not autopilot and game.phase=="fight":
		pause_match()
		repaint()

func _input(e):
	if autopilot:return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var pt=to_local(e.position)
		if help:command(KEY_F1)
		elif arena_view.focus<0 and screen!="play":
			if Rect2(62,886,556,146).has_point(pt):cycle_fighter(0,-1 if pt.x<340 else 1)
			elif Rect2(1302,886,556,146).has_point(pt):cycle_fighter(1,-1 if pt.x<1580 else 1)
			elif Rect2(690,432,540,77).has_point(pt):command(KEY_LEFT if pt.x<960 else KEY_RIGHT)
			elif Rect2(690,515,540,55).has_point(pt):command(KEY_UP)
			elif Rect2(690,614,540,83).has_point(pt):
				select_stage(0 if pt.x<960 else 1)
				repaint()
			elif Rect2(690,727,540,80).has_point(pt):command(KEY_ENTER)
			elif Rect2(690,817,540,58).has_point(pt):command(KEY_F1 if pt.x<934 else KEY_F11)
		elif game.phase=="match":command(KEY_ENTER if pt.x<960 else KEY_ESCAPE)
		return
	input.latch(e)
	var k=0
	if e is InputEventKey and e.pressed and not e.echo:
		k=e.keycode
	elif e is InputEventJoypadButton and e.pressed:
		if screen!="play" and not help and arena_view.focus<0 and e.button_index in [JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER]:
			cycle_fighter(0 if e.button_index==JOY_BUTTON_LEFT_SHOULDER else 1,1)
			return
		k={JOY_BUTTON_X:KEY_TAB,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_F1,JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}.get(e.button_index,0)
		if screen=="play" and game.phase!="match" and not help and e.button_index==JOY_BUTTON_B:return
	if k: command(k)

func command(k):
	if k==KEY_F11:
		get_window().mode=Window.MODE_WINDOWED if get_window().mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	elif help:
		if k in [KEY_ESCAPE,KEY_F1,KEY_ENTER]:
			help=false
			input.taps=[0,0]
	elif k==KEY_F1:help=true
	elif k==KEY_F6:stage.change()
	elif k==KEY_F7 or (arena_view.focus>=0 and k==KEY_ESCAPE):
		arena_view.focus=0 if arena_view.focus<0 else -1
		preview=false
		input.taps=[0,0]
		arena_view.chosen=0
	elif arena_view.focus>=0:
		match k:
			KEY_UP,KEY_DOWN:
				arena_view.focus=posmod(arena_view.focus+(1 if k==KEY_DOWN else -1),B.R.PEOPLE.size())
				arena_view.chosen%=arena_view.count_poses()
			KEY_LEFT,KEY_RIGHT:
				preview=false
				arena_view.chosen=posmod(arena_view.chosen+(1 if k==KEY_RIGHT else -1),arena_view.count_poses())
			KEY_SPACE:preview=not preview
			KEY_MINUS,KEY_KP_SUBTRACT:arena_view.zoom=maxf(.5,arena_view.zoom-.1)
			KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:arena_view.zoom=minf(1.4,arena_view.zoom+.1)
			KEY_TAB:speed_index=(speed_index+1)%4
	elif screen!="play":
		match k:
			KEY_A,KEY_D:cycle_fighter(0,-1 if k==KEY_A else 1)
			KEY_J,KEY_K:cycle_fighter(1,-1 if k==KEY_J else 1)
			KEY_TAB:select_stage(stage_index+1)
			KEY_LEFT,KEY_RIGHT:mode=posmod(mode+(1 if k==KEY_RIGHT else -1),3)
			KEY_UP,KEY_DOWN:level=posmod(level+(1 if k==KEY_UP else -1),3)
			KEY_ENTER,KEY_KP_ENTER:start_match()
			KEY_ESCAPE:
				if screen=="pause":
					select_stage(old_stage)
					pair=old_pair.duplicate()
					mode=old_mode
					level=old_level
					screen="play"
					input.taps=[0,0]
				else:get_tree().quit()
	else:
		match k:
			KEY_ESCAPE:
				if game.phase=="match":screen="menu"
				else:pause_match()
			KEY_ENTER,KEY_KP_ENTER:
				if game.phase=="match":start_match()
				elif game.phase=="intro":game.skip_arrival()
			KEY_F2:debug=not debug
			KEY_F3:frozen=not frozen
			KEY_F4:
				frozen=true
				advance()
			KEY_F5:start_match()
	repaint()

var old_mode=0
var old_level=1
func advance():
	var a=input.read(0)
	var b=input.read(1)
	if mode==0:b=cpu.read(game,1,level)
	elif mode==1:
		b=a
		a=cpu.read(game,0,level)
	game.step([a,b])
	arena_view.update_fx(game)
	repaint()

func _physics_process(_delta):
	if help or autopilot:return
	if arena_view.focus>=0:
		pulse+=1
		if preview and pulse%[24,12,6,3][speed_index]==0:
			arena_view.chosen=(arena_view.chosen+1)%arena_view.count_poses()
			repaint()
		return
	if screen=="play" and not frozen and game.phase!="match":
		advance()
	elif screen=="menu":
		game.tick+=1
		repaint()

func _draw():
	if help:
		help_screen()
	elif arena_view.focus>=0:
		slab(0,0,1920,86,INK)
		txt("VISOR   /   "+B.R.PEOPLE[arena_view.focus].name+"   /   POSE %02d"%(arena_view.chosen+1)+" DE "+str(arena_view.count_poses()),45,58,44,PAPER,0,TITLE)
		txt("%.1f×    /    %.1f fps"%[arena_view.zoom,60.0/[24,12,6,3][speed_index]],1870,58,34,GOLD,2)
		slab(0,980,1920,100,INK)
		txt("↑ ↓  Luchador     ← →  Pose     Espacio  Reproducir     Tab  Velocidad     + / −  Zoom     F6  Fondo     Esc  Volver",960,1040,32,PAPER,1)
	elif screen!="play":
		menu(mode,level,screen=="pause",stage_index,pair)
	else:
		banner(game)
		if debug or frozen:
			slab(527,179,866,76,INK,10)
			txt(("PAUSA   " if frozen else "")+"TICK %d    /    F3  Pausa    F4  Paso    F2  Cajas    %d FPS"%[game.tick,Engine.get_frames_per_second()],960,209,28,CYAN,1)
			var desc=[]
			for f in game.p:desc.append("%s  %s  %d  •  bloqueo %d"%[f.bio.name,f.move if f.move else f.state,f.age,f.lock])
			txt("         ".join(desc),960,242,25,PAPER,1)
