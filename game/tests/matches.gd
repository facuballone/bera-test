extends SceneTree
const CPU=preload("res://core/cpu.gd")
func _init():
	call_deferred("run")
func translate(m,slot,bits,prev):
	for index in m.input.KEYS[slot].size():
		if (bits^prev)&(1<<index):
			var e=InputEventKey.new()
			e.keycode=m.input.KEYS[slot][index]
			e.physical_keycode=e.keycode
			e.pressed=bool(bits&(1<<index))
			Input.parse_input_event(e)
	Input.flush_buffered_events()
func run():
	var m=load("res://main.tscn").instantiate()
	root.add_child(m)
	var pairs=[]
	for left in m.B.R.PEOPLE.size():
		for right in m.B.R.PEOPLE.size():
			if left!=right:pairs.append([left,right])
	for n in pairs.size()*6:
		var index=n%6
		m.pair=pairs[n/6].duplicate()
		var mode=index%3
		m.select_stage(index/3)
		m.mode=mode
		m.command(KEY_ENTER)
		m.cpu.rng.seed=50+mode
		var controls=[CPU.new(710),CPU.new(107)]
		var prior=[0,0]
		for i in 26000:
			for slot in (2 if mode==2 else 1):
				var bits=controls[slot].read(m.game,1 if mode==1 else slot,2)
				translate(m,slot,bits,prior[slot])
				prior[slot]=bits
			m.advance()
			if m.game.phase=="match":break
		for slot in 2:translate(m,slot,0,prior[slot])
		print("pair=",m.pair," stage=",m.stage_index," mode=",mode," phase=",m.game.phase," wins=",m.game.wins," rounds=",m.game.round_no)
		if m.game.phase!="match" or m.game.wins.max()!=2:
			quit(1)
			return
		m.command(KEY_ENTER)
		if m.game.lineup!=pairs[n/6] or m.stage_index!=index/3 or m.game.phase!="intro" or m.game.wins!=[0,0] or m.game.round_no!=1:
			quit(1)
			return
		print("rematch OK")
		m.screen="menu"
	quit()
