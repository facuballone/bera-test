extends SceneTree
func _init():call_deferred("run")

func run():
	root.borderless=true
	root.size=Vector2i(1280,720) if "--720" in OS.get_cmdline_user_args() else Vector2i(1920,1080)
	var m=load("res://main.tscn").instantiate()
	root.add_child(m)
	m.autopilot=true
	if "--practice" in OS.get_cmdline_user_args():m.select_stage(1)
	m.start_match()
	var a=m.Brain.new(157)
	var b=m.Brain.new(887)
	var duration=[]
	var stamp=Time.get_ticks_usec()
	for i in 740:
		var g=m.game
		g.step([a.read(g,0,2),b.read(g,1,2)])
		m.arena_view.update_fx(g)
		m.repaint()
		await process_frame
		var now=Time.get_ticks_usec()
		if i>=140:duration.append((now-stamp)/1000.0)
		stamp=now
	duration.sort()
	print("Stage ",m.stage_index," Size ",root.size," frames ",duration.size()," fps ",600000.0/duration.reduce(func(x,y):return x+y)," median ms ",duration[300]," p95 ms ",duration[570]," p99 ms ",duration[594]," max ms ",duration[-1])
	quit()
