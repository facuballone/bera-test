extends Node2D
const TITLE=preload("res://fonts/BarlowCondensed-BlackItalic.ttf")
const FONT=preload("res://fonts/BarlowCondensed-Bold.ttf")
const PAPER=Color("fff5df")
const GOLD=Color("ffbf45")
const RED=Color("ff3949")
const CYAN=Color("45ede5")
const INK=Color("0e121e")
const SOFT=Color("b5cad7")
const FLOOR_Y=877
const VIOLET=Color("c181ff")
const LIME=Color("c5f73d")
const ACCENT=[RED,GOLD,VIOLET,LIME]

func txt(s,x,y,size,c=PAPER,align=0,font=FONT):
	var w=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font,Vector2(round(x-w*align*0.5),y),str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func slab(x,y,w,h,c,tilt=0):
	if w==0 or h==0:return
	draw_colored_polygon(PackedVector2Array([Vector2(x+tilt,y),Vector2(x+w+tilt,y),Vector2(x+w,y+h),Vector2(x,y+h)]),c)

func line(x,y,u,v,c,width=2):
	draw_line(Vector2(x,y),Vector2(u,v),c,width,true)

func badge(label,x,y,w=48,c=PAPER):
	slab(x,y-29,w,36,c,6)
	txt(label,x+w/2+3,y,26,INK,1)

func ring(pos,r,c,width=2,start=0.0,arc=TAU):
	draw_arc(pos,r,start,start+arc,56,c,width,true)
