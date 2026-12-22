extends RefCounted
const KEYS=[
	[KEY_A,KEY_D,KEY_W,KEY_S,KEY_SPACE,KEY_F,KEY_G,KEY_V,KEY_B,KEY_Q,KEY_E,KEY_R,KEY_T],
	[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SHIFT,KEY_J,KEY_K,KEY_N,KEY_M,KEY_U,KEY_I,KEY_O,KEY_P]
]
const PAD=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_RIGHT_SHOULDER]
var taps=[0,0]
func latch(e):
	if e is InputEventKey and e.pressed and not e.echo:
		for slot in 2:
			var i=KEYS[slot].find(e.physical_keycode)
			if i>=0:
				taps[slot]|=1<<i

func read(slot,pads=Input.get_connected_joypads()):
	var bits=taps[slot]
	taps[slot]=0
	for i in KEYS[slot].size():
		if Input.is_physical_key_pressed(KEYS[slot][i]):
			bits|=1<<i

	if slot<pads.size():
		var pad=pads[slot]
		for i in PAD.size():
			if Input.is_joy_button_pressed(pad,PAD[i]):
				bits|=1<<i
		var x=Input.get_joy_axis(pad,JOY_AXIS_LEFT_X)
		var y=Input.get_joy_axis(pad,JOY_AXIS_LEFT_Y)
		if x<-0.42: bits|=1
		if x>0.42: bits|=2
		if y<-0.60: bits|=4
		if y>0.60: bits|=8
		if Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_LEFT)>0.4: bits|=1024
		if Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_RIGHT)>0.4: bits|=2048
		if Input.is_joy_button_pressed(pad,JOY_BUTTON_RIGHT_STICK): bits|=4096
	return bits
